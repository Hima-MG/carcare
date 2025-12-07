import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class CloudinaryConfig {
  // TODO: replace with your real values
  static const String cloudName = 'doesbjmnj';
  static const String uploadPreset = 'carcare';

  static String get uploadUrl =>
      'https://api.cloudinary.com/v1_1/$cloudName/image/upload';
}

class CloudinaryHelper {
  /// Uploads an image to Cloudinary and returns the secure URL, or null on error.
  static Future<String?> uploadImage(XFile image) async {
    try {
      final bytes = await image.readAsBytes();

      final request = http.MultipartRequest(
        'POST',
        Uri.parse(CloudinaryConfig.uploadUrl),
      );

      request.fields['upload_preset'] = CloudinaryConfig.uploadPreset;
      request.files.add(
        http.MultipartFile.fromBytes('file', bytes, filename: image.name),
      );

      final response = await request.send();
      final resBody = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        final data = jsonDecode(resBody) as Map<String, dynamic>;
        return data['secure_url'] as String?;
      } else {
        debugPrint('Cloudinary upload failed: ${response.statusCode} $resBody');
        return null;
      }
    } catch (e) {
      debugPrint('Cloudinary upload error: $e');
      return null;
    }
  }
}
