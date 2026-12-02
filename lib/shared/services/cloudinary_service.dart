
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../config.dart';

class CloudinaryService {
  Future<String> uploadImage(File file) async {
    if (CloudinaryConfig.cloudName.isEmpty) {
      throw Exception('Please configure your Cloudinary cloud name.');
    }

    if (CloudinaryConfig.uploadPreset.isEmpty) {
      throw Exception('Please configure your Cloudinary upload preset.');
    }

    final uri = Uri.parse(
      'https://api.cloudinary.com/v1_1/'
          '${CloudinaryConfig.cloudName}/image/upload',
    );

    final request = http.MultipartRequest('POST', uri)
      ..fields['upload_preset'] = CloudinaryConfig.uploadPreset
      ..fields['folder'] = 'wardly/reports'
      ..files.add(
        await http.MultipartFile.fromPath('file', file.path),
      );

    final response = await request.send().timeout(
      const Duration(seconds: 60),
    );

    final body = await response.stream.bytesToString();

    if (response.statusCode != 200) {
      throw Exception('Image upload failed: $body');
    }

    final data = jsonDecode(body) as Map<String, dynamic>;

    return data['secure_url'] as String;
  }
}
