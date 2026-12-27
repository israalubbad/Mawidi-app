import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

/// Uploads images to Cloudinary with an unsigned upload preset.
/// Only the public cloud name and preset are used. Never put an API secret here:
/// this code runs in the browser, so anything in it is public.
class Cloudinary {
  Cloudinary._();

  // Empty when .env was not loaded, so upload() can report the problem.
  static String _setting(String key) =>
      dotenv.isInitialized ? (dotenv.env[key] ?? '') : '';

  static String get _cloud => _setting('CLOUDINARY_CLOUD_NAME');
  static String get _preset => _setting('CLOUDINARY_UPLOAD_PRESET');

  /// Uploads [bytes] and returns the public https URL to save in Firestore.
  static Future<String> upload(Uint8List bytes, String filename) async {
    if (_cloud.isEmpty || _preset.isEmpty) {
      throw StateError('Cloudinary settings are missing. Copy .env.example to .env.');
    }
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('https://api.cloudinary.com/v1_1/$_cloud/image/upload'),
    )
      ..fields['upload_preset'] = _preset
      ..files.add(
        http.MultipartFile.fromBytes('file', bytes, filename: filename),
      );

    final response = await http.Response.fromStream(await request.send());
    if (response.statusCode != 200) {
      // Cloudinary explains the failure in the body, for example a missing preset.
      throw Exception('Cloudinary ${response.statusCode}: ${response.body}');
    }
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    return body['secure_url'] as String;
  }
}
