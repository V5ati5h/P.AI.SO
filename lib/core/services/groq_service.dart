import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/app_constants.dart';

class GroqService {
  String? _apiKey;
  String _model;

  GroqService({String? apiKey, String? model})
      : _apiKey = apiKey,
        _model = model ?? AppConstants.defaultModel;

  void setApiKey(String key) => _apiKey = key;
  bool get hasKey => _apiKey != null && _apiKey!.isNotEmpty;
  String get model => _model;
  set model(String m) => _model = m;

  static final List<Map<String, dynamic>> tools = [
    {
      'type': 'function',
      'function': {
        'name': 'get_financial_summary',
        'description': 'Get monthly financial summary including income, expenses, savings, and budget info',
        'parameters': {
          'type': 'object',
          'properties': {
            'month': {'type': 'integer', 'description': 'Month (1-12), defaults to current'},
            'year': {'type': 'integer', 'description': 'Year, defaults to current'},
          },
        },
      },
    },
    {
      'type': 'function',
      'function': {
        'name': 'get_transactions',
        'description': 'Get transactions with optional filters',
        'parameters': {
          'type': 'object',
          'properties': {
            'category': {'type': 'string', 'description': 'Filter by category'},
            'type': {'type': 'string', 'description': 'Filter by type (debit/credit/salary/refund/investment/emi)'},
            'merchant': {'type': 'string', 'description': 'Search by merchant name'},
            'limit': {'type': 'integer', 'description': 'Max results (default 20)'},
            'month': {'type': 'integer', 'description': 'Month (1-12)'},
            'year': {'type': 'integer', 'description': 'Year'},
          },
        },
      },
    },
    {
      'type': 'function',
      'function': {
        'name': 'get_analytics',
        'description': 'Get spending analytics by category for a period',
        'parameters': {
          'type': 'object',
          'properties': {
            'month': {'type': 'integer', 'description': 'Month (1-12)'},
            'year': {'type': 'integer', 'description': 'Year'},
          },
        },
      },
    },
    {
      'type': 'function',
      'function': {
        'name': 'create_transaction',
        'description': 'Create a new transaction',
        'parameters': {
          'type': 'object',
          'properties': {
            'amount': {'type': 'number', 'description': 'Transaction amount'},
            'type': {'type': 'string', 'description': 'debit/credit/salary/refund/investment/emi'},
            'category': {'type': 'string', 'description': 'Category name'},
            'merchant': {'type': 'string', 'description': 'Merchant name'},
            'notes': {'type': 'string', 'description': 'Optional notes'},
            'date': {'type': 'string', 'description': 'Date in YYYY-MM-DD format, defaults to today'},
          },
          'required': ['amount', 'type', 'category'],
        },
      },
    },
    {
      'type': 'function',
      'function': {
        'name': 'get_budgets',
        'description': 'Get current budget status for all categories',
        'parameters': {
          'type': 'object',
          'properties': {
            'month': {'type': 'integer', 'description': 'Month (1-12)'},
            'year': {'type': 'integer', 'description': 'Year'},
          },
        },
      },
    },
    {
      'type': 'function',
      'function': {
        'name': 'get_income',
        'description': 'Get income entries for a period',
        'parameters': {
          'type': 'object',
          'properties': {
            'month': {'type': 'integer', 'description': 'Month (1-12)'},
            'year': {'type': 'integer', 'description': 'Year'},
          },
        },
      },
    },
    {
      'type': 'function',
      'function': {
        'name': 'get_investments',
        'description': 'Get investment portfolio summary',
        'parameters': {'type': 'object', 'properties': {}},
      },
    },
    {
      'type': 'function',
      'function': {
        'name': 'get_reminders',
        'description': 'Get upcoming reminders',
        'parameters': {
          'type': 'object',
          'properties': {
            'days': {'type': 'integer', 'description': 'Days ahead to look (default 30)'},
          },
        },
      },
    },
  ];

  Future<String> chat(String message, {String? context}) async {
    return sendWithTools([], [], message, context: context);
  }

  Future<String> sendWithTools(
    List<Map<String, dynamic>> history,
    List<Map<String, dynamic>> toolResults,
    String userMessage, {
    String? context,
    List<Map<String, dynamic>>? toolCallsFromPrev,
  }) async {
    if (!hasKey) return 'Please set your Groq API key in Settings.';

    final messages = <Map<String, dynamic>>[];

    if (context != null) {
      messages.add({'role': 'system', 'content': context});
    }

    messages.addAll(history);

    if (toolCallsFromPrev != null && toolCallsFromPrev.isNotEmpty) {
      messages.add({
        'role': 'assistant',
        'content': null,
        'tool_calls': toolCallsFromPrev,
      });
      messages.addAll(toolResults);
    } else {
      messages.add({'role': 'user', 'content': userMessage});
    }

    final body = {
      'model': _model,
      'messages': messages,
      'tools': tools,
      'temperature': 0.7,
      'max_tokens': 1000,
    };

    try {
      final response = await http.post(
        Uri.parse(AppConstants.groqBaseUrl),
        headers: {
          'Authorization': 'Bearer $_apiKey',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(body),
      );

      if (response.statusCode != 200) {
        try {
          final err = jsonDecode(response.body);
          return 'Error: ${err['error']?['message'] ?? response.statusCode}';
        } catch (_) {
          return 'Error: ${response.statusCode}';
        }
      }

      final data = jsonDecode(response.body);
      final choice = data['choices']?[0];
      final msg = choice?['message'];

      if (msg == null) return 'No response';

      // Check for tool calls
      final calls = msg['tool_calls'];
      if (calls != null && calls is List && calls.isNotEmpty) {
        // Return the raw data so caller can handle the loop
        return jsonEncode({
          '_tool_calls': true,
          'calls': calls,
          'message': msg,
        });
      }

      return msg['content'] ?? 'No response';
    } catch (e) {
      return 'Network error: ${e.toString()}';
    }
  }

  Future<String> getInsights(String financialSummary) async {
    return chat(
        'Generate financial insights based on this data: $financialSummary. Highlight spending changes, savings rate, and suggestions.');
  }
}
