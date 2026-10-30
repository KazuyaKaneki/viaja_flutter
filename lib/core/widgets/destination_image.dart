import 'package:flutter/widgets.dart';
import 'package:viaja_app/core/network/api_constants.dart';
import 'package:viaja_app/core/network/server_url.dart';

/// Image for a destination picture: a bundled asset path, or a server or
/// remote URL (`/storage/...`, `https://...`) sent as `cover_image_url`.
ImageProvider destinationImageProvider(String path) {
  final value = path.trim();
  final isRemote =
      value.startsWith('http://') ||
      value.startsWith('https://') ||
      value.startsWith('/storage/');
  if (!isRemote) return AssetImage(value);
  return NetworkImage(
    resolveServerUrl(value, ApiConstants.baseUrl),
    webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
  );
}
