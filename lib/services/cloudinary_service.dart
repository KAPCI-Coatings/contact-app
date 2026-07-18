import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../config/cloudinary_config.dart';

class CloudinaryService {
  /// Uploads [file] to Cloudinary using the unsigned upload preset and
  /// returns the resulting `secure_url`, or `null` if the upload failed
  /// (no connectivity, misconfigured preset, etc). Callers should treat a
  /// `null` result as "keep whatever image URL was there before" rather
  /// than as a fatal error -- this is what makes the offline case graceful.
  static Future<String?> uploadImage(File file) async {
    if (!CloudinaryConfig.isConfigured) {
      // Not set up yet -- fail soft so the rest of the app still works.
      return null;
    }
    try {
      final request = http.MultipartRequest('POST', CloudinaryConfig.uploadUrl)
        ..fields['upload_preset'] = CloudinaryConfig.uploadPreset
        ..files.add(await http.MultipartFile.fromPath('file', file.path));

      final streamedResponse = await request.send().timeout(const Duration(seconds: 20));
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode != 200) return null;

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return data['secure_url'] as String?;
    } catch (_) {
      // Offline, timeout, DNS failure, bad preset, etc. -- fail soft.
      return null;
    }
  }
}
