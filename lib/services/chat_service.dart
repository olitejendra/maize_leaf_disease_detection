// import 'dart:async';
// import 'dart:convert';
// import 'dart:io';

// import 'package:http/http.dart' as http;

// import '../models/disease_model.dart';

// class ChatService {
//   static const String _baseUrl =
//       'https://maize-leaf-disease-backend.onrender.com';

//   Future<String> sendMessage({
//     required String message,
//     Map<String, dynamic>? diseaseContext,
//   }) async {
//     final response = await http.post(
//       Uri.parse('$_baseUrl/chat'),
//       headers: {'Content-Type': 'application/json'},
//       body: jsonEncode({'message': message, 'context': diseaseContext}),
//     );

//     if (response.statusCode != 200) {
//       throw Exception('Failed to send message: ${response.statusCode}');
//     }

//     final decodedResponse = jsonDecode(response.body);
//     if (decodedResponse is! Map<String, dynamic>) {
//       throw Exception('Invalid response from server.');
//     }

//     return (decodedResponse['response'] ?? '').toString();
//   }
// }
import 'dart:convert';
import 'package:http/http.dart' as http;

class ChatService {
  static const String _baseUrl =
      'https://maize-leaf-disease-backend.onrender.com';

  static Future<String> sendMessage({
    required String message,
    Map<String, dynamic>? diseaseContext,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/chat'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'message': message.trim(),
          'context': diseaseContext,
        }),
      );

      if (response.statusCode != 200) {
        throw Exception();
      }

      final data = jsonDecode(response.body);

      return data['response']?.toString() ??
          'No response received.';
    } catch (_) {
      throw Exception(
        'Unable to get chatbot response. Please try again.',
      );
    }
  }
}