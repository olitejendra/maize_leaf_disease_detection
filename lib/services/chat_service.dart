import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

class ChatService {
  static const String _baseUrl =
      'https://maize-leaf-disease-backend.onrender.com';

  static Future<String> sendMessage({
    required String message,
  }) async {
    final cleanMessage = message.trim();

    if (cleanMessage.isEmpty) {
      throw Exception('Please enter a message.');
    }

    try {
      final response = await http
          .post(
            Uri.parse('$_baseUrl/chat'),
            headers: {
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'message': cleanMessage,
            }),
          )
          .timeout(
            const Duration(seconds: 90),
          );

      if (response.body.trim().isEmpty) {
        throw Exception(
          'The chatbot returned an empty response.',
        );
      }

      final decodedResponse = jsonDecode(response.body);

      if (decodedResponse is! Map) {
        throw const FormatException(
          'Invalid chatbot response.',
        );
      }

      final data = Map<String, dynamic>.from(
        decodedResponse,
      );

      if (response.statusCode == 200 &&
          data['success'] == true) {
        return (
          data['response'] ??
          'The chatbot did not return an answer.'
        ).toString();
      }

      final errorMessage = (
        data['message'] ??
        data['error'] ??
        'Unable to get a chatbot response.'
      ).toString();

      throw Exception(errorMessage);
    } on TimeoutException {
      throw Exception(
        'The chatbot server is taking too long to respond. '
        'Please try again.',
      );
    } on SocketException {
      throw Exception(
        'No internet connection. Please check your network.',
      );
    } on FormatException {
      throw Exception(
        'The chatbot returned an invalid response.',
      );
    } on http.ClientException {
      throw Exception(
        'Unable to connect to the chatbot server.',
      );
    }
  }
}