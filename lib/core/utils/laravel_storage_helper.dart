import 'package:flutter/widgets.dart';
import 'package:viaja_app/core/network/api_constants.dart';
import 'package:viaja_app/core/network/server_url.dart';

class LaravelStorageHelper {
  static const Map<String, String> _staticAssetToStorageMap = {};

  static String resolveUrl(String? path) {
    if (path == null) return '';
    final value = path.trim();
    if (value.isEmpty) return '';
    final mapped = _staticAssetToStorageMap[value] ?? value;
    if (mapped.startsWith('http://') || mapped.startsWith('https://')) {
      return resolveServerUrl(mapped, ApiConstants.baseUrl);
    }
    if (mapped.startsWith('/storage/')) {
      return resolveServerUrl(mapped, ApiConstants.baseUrl);
    }
    if (mapped.startsWith('storage/')) {
      return resolveServerUrl('/$mapped', ApiConstants.baseUrl);
    }
    if (mapped.startsWith('destinations/') ||
        mapped.startsWith('missions/') ||
        mapped.startsWith('avatars/') ||
        mapped.startsWith('posts/')) {
      return resolveServerUrl('/storage/$mapped', ApiConstants.baseUrl);
    }
    return mapped;
  }

  static bool isRemoteOrStorage(String? path) {
    if (path == null) return false;
    final value = path.trim();
    if (value.isEmpty) return false;
    return value.startsWith('http://') ||
        value.startsWith('https://') ||
        value.startsWith('/storage/') ||
        value.startsWith('storage/') ||
        value.startsWith('destinations/') ||
        value.startsWith('missions/') ||
        value.startsWith('avatars/') ||
        value.startsWith('posts/') ||
        _staticAssetToStorageMap.containsKey(value);
  }

  static ImageProvider getImageProvider(String? path) {
    final url = resolveUrl(path);
    if (url.startsWith('http://') || url.startsWith('https://')) {
      return NetworkImage(url, webHtmlElementStrategy: WebHtmlElementStrategy.prefer);
    }
    if (url.isNotEmpty && !url.startsWith('/storage/')) {
      return AssetImage(url);
    }
    return const NetworkImage('');
  }
}

