import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class PredictionResult {
  final String disease;
  final double confidence;
  final bool isHealthy;
  final String severity;
  final String description;
  final String treatment;
  final String prevention;
  final List<String> symptoms;
  final List<String> causes;
  final Map<String, dynamic> allClassProbabilities;

  const PredictionResult({
    required this.disease,
    required this.confidence,
    required this.isHealthy,
    required this.severity,
    required this.description,
    required this.treatment,
    required this.prevention,
    required this.symptoms,
    required this.causes,
    required this.allClassProbabilities,
  });

  factory PredictionResult.fromJson(Map<String, dynamic> json) {
    return PredictionResult(
      disease: (json['disease'] ?? 'Unknown').toString(),
      confidence: _parseDouble(json['confidence']),
      isHealthy: json['is_healthy'] == true,
      severity: (json['severity'] ?? 'Unknown').toString(),
      description: (json['description'] ?? '').toString(),
      treatment: (json['treatment'] ?? '').toString(),
      prevention: (json['prevention'] ?? '').toString(),
      symptoms: _parseStringList(json['symptoms']),
      causes: _parseStringList(json['causes']),
      allClassProbabilities: json['all_class_probabilities'] is Map
          ? Map<String, dynamic>.from(
              json['all_class_probabilities'] as Map,
            )
          : <String, dynamic>{},
    );
  }

  static double _parseDouble(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(value?.toString() ?? '') ?? 0.0;
  }

  static List<String> _parseStringList(dynamic value) {
    if (value == null) {
      return [];
    }

    // When API returns a proper JSON list.
    if (value is List) {
      return value
          .map((item) => item.toString().trim())
          .where((item) => item.isNotEmpty)
          .toList();
    }

    // When API returns one long string.
    if (value is String) {
      final cleanedValue = value.trim();

      if (cleanedValue.isEmpty) {
        return [];
      }

      // Split using newline, semicolon or bullet characters.
      final separatedItems = cleanedValue
          .split(RegExp(r'\n|;|•'))
          .map((item) => item.trim())
          .where((item) => item.isNotEmpty)
          .toList();

      if (separatedItems.isNotEmpty) {
        return separatedItems;
      }

      return [cleanedValue];
    }

    // When API returns an object/map.
    if (value is Map) {
      return value.values
          .map((item) => item.toString().trim())
          .where((item) => item.isNotEmpty)
          .toList();
    }

    return [];
  }
}

class InvalidLeafException implements Exception {
  final String message;

  const InvalidLeafException(this.message);

  @override
  String toString() => message;
}

class ApiService {
  static const String _baseUrl =
      'https://maize-leaf-disease-backend.onrender.com';

  static Future<PredictionResult> predictDisease(
    File imageFile,
  ) async {
    if (!await imageFile.exists()) {
      throw Exception(
        'The selected image file no longer exists. Please select it again.',
      );
    }

    final uri = Uri.parse('$_baseUrl/predict');

    try {
      final request = http.MultipartRequest('POST', uri);

      request.files.add(
        await http.MultipartFile.fromPath(
          'image',
          imageFile.path,
        ),
      );

      final stopwatch = Stopwatch()..start();

      final streamedResponse = await request
          .send()
          .timeout(const Duration(seconds: 120));

      final response = await http.Response.fromStream(
        streamedResponse,
      );

      stopwatch.stop();

      debugPrint(
        'API prediction time: '
        '${stopwatch.elapsedMilliseconds} ms',
      );

      debugPrint('API status code: ${response.statusCode}');
      debugPrint('API response: ${response.body}');

      final responseJson = _decodeResponse(response.body);

      if (response.statusCode == 200) {
        if (responseJson.isEmpty) {
          throw const FormatException(
            'The server returned an empty response.',
          );
        }

        return PredictionResult.fromJson(responseJson);
      }

      final message = (
        responseJson['message'] ??
        responseJson['error'] ??
        'The server could not process the image.'
      ).toString();

      final errorType =
          (responseJson['error_type'] ?? '').toString();

      if (response.statusCode == 400 &&
          errorType == 'INVALID_LEAF_TYPE') {
        throw InvalidLeafException(message);
      }

      if (response.statusCode == 413) {
        throw Exception(
          responseJson['message'] ??
              'The selected image is too large.',
        );
      }

      throw Exception(
        '$message (Status code: ${response.statusCode})',
      );
    } on InvalidLeafException {
      rethrow;
    } on TimeoutException {
      throw Exception(
        'The prediction server is taking too long to respond. '
        'Please try again.',
      );
    } on SocketException {
      throw Exception(
        'No internet connection. Please check your network.',
      );
    } on http.ClientException {
      throw Exception(
        'Unable to connect to the prediction server.',
      );
    } on FormatException {
      throw Exception(
        'The server returned an invalid response.',
      );
    }
  }

  static Map<String, dynamic> _decodeResponse(
    String responseBody,
  ) {
    if (responseBody.trim().isEmpty) {
      return {};
    }

    try {
      final decoded = jsonDecode(responseBody);

      if (decoded is Map<String, dynamic>) {
        return decoded;
      }

      if (decoded is Map) {
        return Map<String, dynamic>.from(decoded);
      }

      return {};
    } on FormatException {
      return {};
    }
  }

  static Future<bool> ping() async {
    try {
      final response = await http
          .get(Uri.parse('$_baseUrl/'))
          .timeout(const Duration(seconds: 20));

      return response.statusCode == 200;
    } on TimeoutException {
      return false;
    } on SocketException {
      return false;
    } on http.ClientException {
      return false;
    } catch (_) {
      return false;
    }
  }
}