import 'dart:convert';
import 'package:dio/dio.dart';
import '../config/app_config.dart';

class GroqService {
  final Dio _dio = Dio();

  GroqService() {
    _dio.options.baseUrl = AppConfig.groqBaseUrl;
    _dio.options.headers = {
      'Authorization': 'Bearer ${AppConfig.groqApiKey}',
      'Content-Type': 'application/json',
    };
    _dio.options.connectTimeout = const Duration(seconds: 30);
    _dio.options.receiveTimeout = const Duration(seconds: 60);
  }

  void _ensureApiKey() {
    if (AppConfig.groqApiKey.isEmpty) {
      throw Exception('GROQ_API_KEY is missing. Add it to your .env file.');
    }
  }

  String _extractJson(String content) {
    var cleaned = content.trim();
    if (cleaned.contains('```')) {
      final match = RegExp(r'```(?:json)?\s*([\s\S]*?)```').firstMatch(cleaned);
      if (match != null) {
        cleaned = match.group(1)!.trim();
      }
    }
    final jsonStart = cleaned.indexOf('{');
    final jsonEnd = cleaned.lastIndexOf('}') + 1;
    if (jsonStart == -1 || jsonEnd <= jsonStart) {
      throw Exception('AI response did not contain valid JSON.');
    }
    return cleaned.substring(jsonStart, jsonEnd);
  }

  Future<Map<String, dynamic>> getChatCompletion(String prompt) async {
    _ensureApiKey();
    try {
      final response = await _dio.post(
        '/chat/completions',
        data: {
          'model': AppConfig.groqModel,
          'messages': [
            {'role': 'user', 'content': prompt}
          ],
          'temperature': 0.7,
        },
      );

      final content = response.data['choices'][0]['message']['content'] as String;
      return jsonDecode(_extractJson(content)) as Map<String, dynamic>;
    } on DioException catch (e) {
      final message = e.response?.data?['error']?['message'] ?? e.message;
      throw Exception('Groq API Error: $message');
    } catch (e) {
      throw Exception('Groq API Error: $e');
    }
  }

  Future<String> getChatbotResponse(String message, List<Map<String, String>> history) async {
    _ensureApiKey();
    try {
      final messages = <Map<String, String>>[
        {
          'role': 'system',
          'content':
              'You are NextPath AI, a helpful career guidance assistant. Provide clear, actionable advice about careers, education, skills, and job preparation. Keep responses concise and friendly.',
        },
        if (history.isNotEmpty)
          ...history.map((m) => {'role': m['role']!, 'content': m['content']!})
        else
          {'role': 'user', 'content': message},
      ];

      final response = await _dio.post(
        '/chat/completions',
        data: {
          'model': AppConfig.groqModel,
          'messages': messages,
          'temperature': 0.7,
        },
      );
      return response.data['choices'][0]['message']['content'] as String;
    } on DioException catch (e) {
      final message = e.response?.data?['error']?['message'] ?? e.message;
      throw Exception('Chatbot Error: $message');
    } catch (e) {
      throw Exception('Chatbot Error: $e');
    }
  }
}
