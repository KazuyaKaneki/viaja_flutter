import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:viaja_app/core/network/api_constants.dart';
import 'package:viaja_app/core/network/network_status_provider.dart';

class ApiException implements Exception {
  final int statusCode;
  final String message;
  final dynamic errors;

  const ApiException({
    required this.statusCode,
    required this.message,
    this.errors,
  });

  @override
  String toString() => 'ApiException($statusCode): $message';
}

class ApiClient {
  static const Duration defaultRequestTimeout = Duration(seconds: 20);
  static const Duration defaultMultipartTimeout = Duration(seconds: 60);

  final http.Client _client;
  final Duration requestTimeout;
  final Duration multipartTimeout;
  String? authToken;
  String baseUrl;
  void Function()? onUnauthorized;
  void Function(bool isOnline)? onNetworkStatusChanged;
  Future<bool>? _pendingUnauthorizedCheck;

  ApiClient({
    http.Client? client,
    this.authToken,
    String? baseUrl,
    this.requestTimeout = defaultRequestTimeout,
    this.multipartTimeout = defaultMultipartTimeout,
    this.onNetworkStatusChanged,
  }) : _client = client ?? http.Client(),
       baseUrl = baseUrl ?? ApiConstants.baseUrl;

  void setAuthToken(String? token) {
    authToken = token;
  }

  Map<String, String> _buildHeaders([Map<String, String>? extraHeaders]) {
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };
    if (authToken != null && authToken!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $authToken';
    }
    if (extraHeaders != null) {
      headers.addAll(extraHeaders);
    }
    return headers;
  }

  Uri _buildUri(String path, [Map<String, dynamic>? queryParameters]) {
    final cleanPath = path.startsWith('/') ? path : '/$path';
    final cleanBaseUrl = baseUrl.replaceFirst(RegExp(r'/+$'), '');
    final fullUrl = '$cleanBaseUrl$cleanPath';
    final uri = Uri.parse(fullUrl);
    if (queryParameters == null || queryParameters.isEmpty) {
      return uri;
    }
    final stringParams = <String, String>{
      for (final entry in queryParameters.entries)
        if (entry.value != null) entry.key: entry.value.toString(),
    };
    if (stringParams.isEmpty) return uri;
    return uri.replace(queryParameters: stringParams);
  }

  bool _isLoginPath(String path) =>
      path == ApiConstants.authLogin ||
      path.endsWith('/auth/login') ||
      path == ApiConstants.authLogout ||
      path.endsWith('/auth/logout');

  bool _isProfilePath(String path) =>
      path == ApiConstants.meProfile || path.endsWith('/me/profile');

  Future<bool> _verifyUnauthorizedOnce() {
    final inFlight = _pendingUnauthorizedCheck;
    if (inFlight != null) {
      return inFlight;
    }
    final check = _probeProfileUnauthorized().whenComplete(() {
      _pendingUnauthorizedCheck = null;
    });
    _pendingUnauthorizedCheck = check;
    return check;
  }

  Future<bool> _probeProfileUnauthorized() async {
    final tokenAtStart = authToken;
    if (tokenAtStart == null || tokenAtStart.isEmpty) {
      return false;
    }
    try {
      final probeUri = _buildUri(ApiConstants.meProfile);
      final probeResponse = await _client
          .get(probeUri, headers: _buildHeaders())
          .timeout(requestTimeout);
      if (probeResponse.statusCode >= 200 && probeResponse.statusCode < 300) {
        onNetworkStatusChanged?.call(true);
      }
      return probeResponse.statusCode == 401 && authToken == tokenAtStart;
    } on TimeoutException {
      onNetworkStatusChanged?.call(false);
      return false;
    } on SocketException {
      onNetworkStatusChanged?.call(false);
      return false;
    } on http.ClientException {
      onNetworkStatusChanged?.call(false);
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<dynamic> _processResponse(
    http.Response response,
    Uri requestUri,
  ) async {
    final statusCode = response.statusCode;
    dynamic bodyData;
    if (response.body.isNotEmpty) {
      try {
        bodyData = jsonDecode(response.body);
      } catch (_) {
        bodyData = response.body;
      }
    }

    if (statusCode >= 200 && statusCode < 300) {
      onNetworkStatusChanged?.call(true);
      return bodyData;
    }

    if (statusCode == 401 &&
        (authToken?.isNotEmpty ?? false) &&
        onUnauthorized != null &&
        !_isLoginPath(requestUri.path)) {
      if (_isProfilePath(requestUri.path)) {
        onUnauthorized?.call();
      } else {
        final confirmedExpired = await _verifyUnauthorizedOnce();
        if (confirmedExpired && (authToken?.isNotEmpty ?? false)) {
          onUnauthorized?.call();
        }
      }
    }

    String message = 'Terjadi kesalahan pada server ($statusCode)';
    dynamic errors;
    if (bodyData is Map<String, dynamic>) {
      if (bodyData.containsKey('message') && bodyData['message'] is String) {
        message = bodyData['message'];
      } else if (bodyData.containsKey('error') && bodyData['error'] is String) {
        message = bodyData['error'];
      }
      if (bodyData.containsKey('errors')) {
        errors = bodyData['errors'];
      }
    }

    throw ApiException(
      statusCode: statusCode,
      message: message,
      errors: errors,
    );
  }

  Future<http.Response> _runWithTimeout(
    Future<http.Response> Function() execute, {
    Duration? timeout,
  }) async {
    final effectiveTimeout = timeout ?? requestTimeout;
    try {
      return await execute().timeout(effectiveTimeout);
    } on TimeoutException {
      onNetworkStatusChanged?.call(false);
      throw const ApiException(
        statusCode: 408,
        message: 'Server tidak merespons. Coba lagi.',
      );
    } on SocketException {
      onNetworkStatusChanged?.call(false);
      rethrow;
    } on http.ClientException {
      onNetworkStatusChanged?.call(false);
      rethrow;
    }
  }

  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) async {
    final uri = _buildUri(path, queryParameters);
    final response = await _runWithTimeout(
      () => _client.get(uri, headers: _buildHeaders(headers)),
    );
    return _processResponse(response, uri);
  }

  /// Fetches every page from Laravel's standard paginated `data` response.
  Future<List<Map<String, dynamic>>> getAllPages(
    String path, {
    Map<String, dynamic>? queryParameters,
    int perPage = 10,
  }) async {
    if (perPage < 1) {
      throw ArgumentError.value(perPage, 'perPage', 'Must be greater than 0');
    }

    final items = <Map<String, dynamic>>[];
    var page = 1;
    while (true) {
      final response = await get(
        path,
        queryParameters: {
          ...?queryParameters,
          'page': page,
          'per_page': perPage,
        },
      );
      if (response is! Map<String, dynamic>) {
        throw const FormatException('Respons paginasi server tidak dikenali');
      }
      final rawData = response['data'];
      final Map<String, dynamic> pageMap = rawData is Map<String, dynamic>
          ? rawData
          : response;
      final listData = pageMap['data'];
      if (listData is! List) {
        throw const FormatException('Respons paginasi server tidak dikenali');
      }

      items.addAll(
        listData.whereType<Map<String, dynamic>>(),
      );

      final meta = response['meta'];
      final rawLastPage =
          pageMap['last_page'] ??
          (meta is Map<String, dynamic> ? meta['last_page'] : null) ??
          response['last_page'];
      final lastPage = rawLastPage is num
          ? rawLastPage.toInt()
          : int.tryParse(rawLastPage?.toString() ?? '');
      if (rawLastPage != null && (lastPage == null || lastPage < 1)) {
        throw const FormatException('Metadata halaman server tidak valid');
      }
      if (lastPage == null || page >= lastPage) return items;
      page++;
    }
  }

  Future<dynamic> post(
    String path, {
    dynamic body,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) async {
    final uri = _buildUri(path, queryParameters);
    final encodedBody = body != null ? jsonEncode(body) : null;
    final response = await _runWithTimeout(
      () =>
          _client.post(uri, headers: _buildHeaders(headers), body: encodedBody),
    );
    return _processResponse(response, uri);
  }

  Future<dynamic> put(
    String path, {
    dynamic body,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) async {
    final uri = _buildUri(path, queryParameters);
    final encodedBody = body != null ? jsonEncode(body) : null;
    final response = await _runWithTimeout(
      () =>
          _client.put(uri, headers: _buildHeaders(headers), body: encodedBody),
    );
    return _processResponse(response, uri);
  }

  Future<dynamic> delete(
    String path, {
    dynamic body,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) async {
    final uri = _buildUri(path, queryParameters);
    final encodedBody = body != null ? jsonEncode(body) : null;
    final response = await _runWithTimeout(
      () => _client.delete(
        uri,
        headers: _buildHeaders(headers),
        body: encodedBody,
      ),
    );
    return _processResponse(response, uri);
  }

  Future<dynamic> postMultipart(
    String path, {
    required Map<String, String> fields,
    List<http.MultipartFile>? files,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) async {
    final uri = _buildUri(path, queryParameters);
    final request = http.MultipartRequest('POST', uri);
    final defaultHeaders = _buildHeaders(headers);
    defaultHeaders.remove('Content-Type');
    request.headers.addAll(defaultHeaders);
    request.fields.addAll(fields);
    if (files != null) {
      request.files.addAll(files);
    }
    final response = await _runWithTimeout(() async {
      final streamedResponse = await _client.send(request);
      return http.Response.fromStream(streamedResponse);
    }, timeout: multipartTimeout);
    return _processResponse(response, uri);
  }
}

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(
    onNetworkStatusChanged: (isOnline) {
      if (ref.mounted) {
        ref.read(networkStatusProvider.notifier).setOnline(isOnline);
      }
    },
  );
});
