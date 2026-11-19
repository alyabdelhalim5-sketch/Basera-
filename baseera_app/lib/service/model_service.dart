import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';

import 'package:http/http.dart' as http;

class ModelService {
  static const String _url =
      'https://chop-daybed-footpad.ngrok-free.dev/analyze-image';
  Future<String> analyzeImage({required File live_photo}) async {
    try {
      final Uri apiUrl = Uri.parse(_url);
      var request = http.MultipartRequest('POST', apiUrl);
      request.files.add(
        await http.MultipartFile.fromPath('file', live_photo.path),
      );
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final description = data['description'];
        return description?.toString() ??
            'Success but the model returned empty response';
      } else {
        throw Exception(
          'Failed to analyze image ${response.statusCode}\n${response.body}',

        );
      }
    } catch (e) {
      debugPrint('ModelService error: $e');
      rethrow;
    }
  }
}
