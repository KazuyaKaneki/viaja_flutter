import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

Future<http.MultipartFile> multipartFileFromPathOrWeb(
  String field,
  String filePath, {
  String? filename,
}) async {
  if (kIsWeb ||
      filePath.startsWith('blob:') ||
      filePath.startsWith('data:')) {
    final bytes = await XFile(filePath).readAsBytes();
    return http.MultipartFile.fromBytes(
      field,
      bytes,
      filename: filename ?? '$field.jpg',
    );
  }
  return http.MultipartFile.fromPath(field, filePath, filename: filename);
}
