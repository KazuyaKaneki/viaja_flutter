/// Absolute URL for a file path sent by the server.
///
/// `/storage/avatars/a.jpg` gets [baseUrl] in front. A full URL that points
/// at a loopback host (the server's own `APP_URL`, e.g. `127.0.0.1:8000`)
/// is moved to [baseUrl], so it also loads on an emulator (`10.0.2.2`).
/// Any other value (assets, remote URLs) is returned unchanged.
String resolveServerUrl(String path, String baseUrl) {
  final value = path.trim();
  if (value.isEmpty) return value;
  final base = baseUrl.endsWith('/')
      ? baseUrl.substring(0, baseUrl.length - 1)
      : baseUrl;
  if (value.startsWith('/storage/')) return '$base$value';
  final uri = Uri.tryParse(value);
  if (uri == null || !uri.hasScheme || !uri.scheme.startsWith('http')) {
    return value;
  }
  const loopback = {'127.0.0.1', 'localhost', '10.0.2.2'};
  if (!loopback.contains(uri.host)) return value;
  final baseUri = Uri.tryParse(base);
  if (baseUri == null || baseUri.host.isEmpty) return value;
  return uri
      .replace(scheme: baseUri.scheme, host: baseUri.host, port: baseUri.port)
      .toString();
}
