import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class CloudinaryService {
  static const String cloudName = 'dbyrxmnjo';
  static const String uploadPreset = 'jalaram_products';

  static Future<String> uploadProductImage(XFile file) async {
    final uri = Uri.parse(
      'https://api.cloudinary.com/v1_1/$cloudName/image/upload',
    );
    final bytes = await file.readAsBytes();
    if (bytes.isEmpty) {
      throw Exception('Selected image is empty.');
    }
    var fileName = file.name.trim();
    if (fileName.isEmpty) {
      fileName = 'product_${DateTime.now().millisecondsSinceEpoch}.jpg';
    } else if (!fileName.contains('.')) {
      final ext = (file.mimeType ?? '').contains('png')
          ? 'png'
          : (file.mimeType ?? '').contains('webp')
              ? 'webp'
              : 'jpg';
      fileName = '$fileName.$ext';
    }
    final request = http.MultipartRequest('POST', uri)
      ..fields['upload_preset'] = uploadPreset
      ..files.add(
        http.MultipartFile.fromBytes(
          'file',
          bytes,
          filename: fileName,
        ),
      );

    final streamed = await request.send().timeout(const Duration(seconds: 30));
    final body = await streamed.stream.bytesToString();
    final data = jsonDecode(body) as Map<String, dynamic>;
    if (streamed.statusCode < 200 || streamed.statusCode >= 300) {
      final errMsg =
          (data['error'] as Map<String, dynamic>?)?['message'] as String? ??
              'Upload failed (${streamed.statusCode})';
      throw Exception(errMsg);
    }
    final secureUrl = (data['secure_url'] as String?) ?? '';
    if (secureUrl.isEmpty) {
      throw Exception('Cloudinary did not return an image URL.');
    }
    return secureUrl;
  }
}

