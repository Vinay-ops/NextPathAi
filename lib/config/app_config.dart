import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConfig {
  static String get groqApiKey => dotenv.env['GROQ_API_KEY'] ?? '';
  static const String groqBaseUrl = 'https://api.groq.com/openai/v1';
  static const String groqModel = 'llama-3.3-70b-versatile';
}
