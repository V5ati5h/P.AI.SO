import 'dart:convert';
import 'package:get/get.dart';
import 'package:pai_so/core/models/transaction_model.dart';
import 'package:pai_so/core/services/database_service.dart';
import 'package:pai_so/core/services/groq_service.dart';
import 'package:pai_so/core/utils/formatters.dart';

class AIController extends GetxController {
  final GroqService _groq = Get.find();
  final DatabaseService _db = Get.find();

  final messages = <Map<String, dynamic>>[].obs;
  final sessions = <Map<String, dynamic>>[].obs;
  final currentSessionId = 1.obs;
  final isLoading = false.obs;
  final isLoadingSessions = false.obs;

  @override
  void onInit() {
    _init();
    super.onInit();
  }

  Future<void> _init() async {
    await loadSessions();
    final sid = currentSessionId.value;
    await _loadHistory(sid);
  }

  String get _systemPrompt {
    final now = DateTime.now();
    return '''You are P.AI.SO, a financial AI assistant integrated into a personal finance app. You have access to the user's financial data through function calls.

Current date: ${now.toIso8601String().split('T')[0]}

You can:
- Query transactions, budgets, income, investments, reminders
- Create new transactions on the user's behalf
- Provide analytics and insights

When the user asks you to do something (like add a transaction or check data), use the appropriate function. Be concise and helpful.

Currency is INR by default unless the user specifies otherwise.''';
  }

  Future<void> loadSessions() async {
    isLoadingSessions.value = true;
    try {
      sessions.value = await _db.getChatSessions();
    } finally {
      isLoadingSessions.value = false;
    }
  }

  Future<void> _loadHistory(int sessionId) async {
    final history = await _db.getChatMessages(sessionId: sessionId);
    if (history.isEmpty) {
      messages.add({
        'role': 'assistant',
        'content': 'Hi! I\'m your financial assistant. I can check your spending, add transactions, show analytics, and more. Try asking me something!',
      });
    } else {
      messages.addAll(history);
    }
  }

  Future<void> switchSession(int sessionId) async {
    currentSessionId.value = sessionId;
    messages.clear();
    await _loadHistory(sessionId);
  }

  Future<void> newSession() async {
    final id = await _db.createChatSession();
    await loadSessions();
    await switchSession(id);
  }

  Future<void> deleteSession(int id) async {
    await _db.deleteChatSession(id);
    await loadSessions();
    if (sessions.isEmpty) {
      await newSession();
    } else if (currentSessionId.value == id) {
      await switchSession(sessions.first['id'] as int);
    }
  }

  Future<void> sendMessage(String msg) async {
    if (msg.trim().isEmpty) return;
    final sid = currentSessionId.value;
    messages.add({'role': 'user', 'content': msg});
    await _db.saveChatMessage('user', msg, sessionId: sid);
    isLoading.value = true;
    try {
      await _sendWithTools(msg, [], sid);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _sendWithTools(String userMsg, List<Map<String, dynamic>> history, int sessionId) async {
    final reply = await _groq.sendWithTools(
      history,
      [],
      userMsg,
      context: _systemPrompt,
    );

    if (reply.startsWith('{"_tool_calls":true')) {
      final parsed = jsonDecode(reply);
      final calls = parsed['calls'] as List;
      final assistantMsg = parsed['message'] as Map<String, dynamic>;

      history.add(assistantMsg);

      final toolResults = <Map<String, dynamic>>[];
      for (final call in calls) {
        final name = call['function']['name'] as String;
        final args = jsonDecode(call['function']['arguments'] as String) as Map<String, dynamic>;
        final result = await _executeTool(name, args);

        toolResults.add({
          'role': 'tool',
          'tool_call_id': call['id'],
          'content': jsonEncode(result),
        });
      }

      final finalReply = await _groq.sendWithTools(
        history,
        toolResults,
        '',
        toolCallsFromPrev: calls.cast<Map<String, dynamic>>(),
      );

      if (finalReply.startsWith('{"_tool_calls":true')) {
        await _sendWithTools('', history, sessionId);
      } else {
        _addAssistantMessage(finalReply, sessionId);
      }
    } else {
      _addAssistantMessage(reply, sessionId);
    }
  }

  Future<Map<String, dynamic>> _executeTool(String name, Map<String, dynamic> args) async {
    final now = DateTime.now();
    final month = args['month'] as int? ?? now.month;
    final year = args['year'] as int? ?? now.year;

    switch (name) {
      case 'get_financial_summary':
        final income = await _db.getTotalIncome(month, year);
        final expenses = await _db.getTotalSpent(month, year);
        final settings = await _db.getSettings();
        final budgets = await _db.getBudgets(month, year);
        final totalBudget = budgets.fold<double>(0, (s, b) => s + b.limit);
        return {
          'month': month,
          'year': year,
          'total_income': income,
          'total_expenses': expenses,
          'savings': income - expenses,
          'savings_rate': income > 0 ? ((income - expenses) / income * 100).toStringAsFixed(1) : '0',
          'total_budget': totalBudget,
          'currency': settings?.currency ?? 'INR',
        };

      case 'get_transactions':
        final limit = args['limit'] as int? ?? 20;
        final txMonth = args['month'] as int?;
        final txYear = args['year'] as int?;
        List transactions;
        if (txMonth != null && txYear != null) {
          transactions = await _db.getTransactionsByMonth(txMonth, txYear);
        } else {
          transactions = await _db.getTransactions();
        }
        if (args['category'] != null) {
          transactions = transactions.where((t) => t.category == args['category']).toList();
        }
        if (args['type'] != null) {
          transactions = transactions.where((t) => t.type == args['type']).toList();
        }
        if (args['merchant'] != null) {
          final q = (args['merchant'] as String).toLowerCase();
          transactions = transactions.where((t) => (t.merchant ?? '').toLowerCase().contains(q)).toList();
        }
        transactions = transactions.take(limit).toList();
        return {
          'count': transactions.length,
          'transactions': transactions.map((t) => {
            'id': t.id,
            'amount': t.amount,
            'type': t.type,
            'category': t.category,
            'merchant': t.merchant ?? '',
            'notes': t.notes ?? '',
            'date': Formatters.date(t.date),
          }).toList(),
        };

      case 'get_analytics':
        final allTx = await _db.getTransactionsByMonth(month, year);
        final byCategory = <String, double>{};
        double total = 0;
        for (final tx in allTx) {
          if (tx.type == 'debit' || tx.type == 'emi') {
            byCategory.update(tx.category, (v) => v + tx.amount, ifAbsent: () => tx.amount);
            total += tx.amount;
          }
        }
        final sorted = byCategory.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
        return {
          'month': month,
          'year': year,
          'total_spent': total,
          'categories': sorted.map((e) => {
            'category': e.key,
            'amount': e.value,
            'percentage': total > 0 ? (e.value / total * 100).toStringAsFixed(1) : '0',
          }).toList(),
        };

      case 'create_transaction':
        final dateStr = args['date'] as String?;
        final tx = TransactionModel(
          amount: (args['amount'] as num).toDouble(),
          type: args['type'] as String,
          category: args['category'] as String,
          merchant: args['merchant'] as String?,
          notes: args['notes'] as String?,
          date: dateStr != null ? DateTime.parse(dateStr) : DateTime.now(),
        );
        await _db.saveTransaction(tx);
        return {'success': true, 'id': tx.id, 'message': 'Transaction created'};

      case 'get_budgets':
        final budgets = await _db.getBudgets(month, year);
        return {
          'month': month,
          'year': year,
          'budgets': budgets.map((b) => {
            'name': b.name,
            'category': b.category,
            'limit': b.limit,
            'spent': b.spent,
            'remaining': b.remaining,
            'percentage': b.percentage.toStringAsFixed(1),
            'is_overspent': b.isOverspent,
          }).toList(),
        };

      case 'get_income':
        final incomeList = await _db.getIncomeByMonth(month, year);
        final total = await _db.getTotalIncomeAmount(month, year);
        return {
          'month': month,
          'year': year,
          'total_income': total,
          'entries': incomeList.map((i) => {
            'source': i.source,
            'amount': i.amount,
            'date': Formatters.date(i.date),
            'notes': i.notes ?? '',
          }).toList(),
        };

      case 'get_investments':
        final investments = await _db.getInvestments();
        final total = await _db.getTotalInvested();
        return {
          'total_invested': total,
          'count': investments.length,
          'investments': investments.map((i) => {
            'name': i.name,
            'type': i.type,
            'amount': i.amount,
            'date': Formatters.date(i.date),
          }).toList(),
        };

      case 'get_reminders':
        final days = args['days'] as int? ?? 30;
        final reminders = await _db.getUpcomingReminders(days: days);
        return {
          'count': reminders.length,
          'reminders': reminders.map((r) => {
            'name': r.name,
            'amount': r.amount,
            'category': r.category,
            'due_date': Formatters.date(r.dueDate),
            'is_paid': r.isPaid,
          }).toList(),
        };

      default:
        return {'error': 'Unknown tool: $name'};
    }
  }

  void _addAssistantMessage(String content, int sessionId) {
    messages.add({'role': 'assistant', 'content': content});
    _db.saveChatMessage('assistant', content, sessionId: sessionId);
  }

  Future<void> clearHistory() async {
    final sid = currentSessionId.value;
    await _db.clearChatMessages(sessionId: sid);
    messages.clear();
    messages.add({
      'role': 'assistant',
      'content': 'Hi! I\'m your financial assistant. I can check your spending, add transactions, show analytics, and more. Try asking me something!',
    });
  }
}
