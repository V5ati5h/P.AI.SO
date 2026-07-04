import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/app_constants.dart';

class GroqService {
  String? _apiKey;
  final String _model;

  GroqService({String? apiKey, String? model}) : _apiKey = apiKey, _model = model ?? AppConstants.defaultModel;

  void setApiKey(String key) => _apiKey = key;
  bool get hasKey => _apiKey != null && _apiKey!.isNotEmpty;

  Future<String> chat(String message, {String? context}) async {
    if (!hasKey) return 'Please set your Groq API key in Settings.';

    final response = await http.post(
      Uri.parse(AppConstants.groqBaseUrl),
      headers: {
        'Authorization': 'Bearer $_apiKey',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'model': _model,
        'messages': [
          {'role': 'system', 'content': 'You are a financial assistant. Answer based on the user\'s financial data provided in context. Be concise and helpful.${context != null ? "\n\nUser's financial data:\n$context" : ""}'},
          {'role': 'user', 'content': message},
        ],
        'temperature': 0.7,
        'max_tokens': 500,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['choices'][0]['message']['content'] ?? 'No response';
    }
    return 'Error: ${response.statusCode}';
  }

  // ponytail: simple insight generation. Add prompt tuning as needed.
  Future<String> getInsights(String financialSummary) async {
    return chat('Generate financial insights based on this data: $financialSummary. Highlight spending changes, savings rate, and suggestions.');
  }
}
