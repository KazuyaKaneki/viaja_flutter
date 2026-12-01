import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:viaja_app/core/network/api_client.dart';

void main() {
  test(
    'getAllPages loads all Laravel pages and omits null query values',
    () async {
      final requests = <http.Request>[];
      final client = ApiClient(
        baseUrl: 'http://api.test/',
        client: MockClient((request) async {
          requests.add(request);
          final page = int.parse(request.url.queryParameters['page']!);
          return http.Response(
            jsonEncode({
              'data': [
                {'id': page},
              ],
              'current_page': page,
              'last_page': 2,
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }),
      );

      final result = await client.getAllPages(
        '/api/categories',
        queryParameters: {'filter': 'public', 'ignored': null},
      );

      expect(result.map((item) => item['id']), [1, 2]);
      expect(requests, hasLength(2));
      for (final request in requests) {
        expect(request.url.path, '/api/categories');
        expect(request.url.queryParameters['per_page'], '10');
        expect(request.url.queryParameters['filter'], 'public');
        expect(request.url.queryParameters.containsKey('ignored'), isFalse);
      }
    },
  );

  test('a failed POST is not retried automatically', () async {
    var attempts = 0;
    final client = ApiClient(
      baseUrl: 'http://api.test',
      client: MockClient((_) async {
        attempts++;
        throw http.ClientException('Connection closed');
      }),
    );

    await expectLater(
      client.post('/api/posts', body: {'caption': 'hello'}),
      throwsA(isA<http.ClientException>()),
    );
    expect(attempts, 1);
  });
}
