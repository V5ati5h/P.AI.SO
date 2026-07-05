import 'package:get/get.dart';
import 'package:pai_so/core/services/database_service.dart';
import 'package:pai_so/core/services/groq_service.dart';

class AIController extends GetxController {
  final GroqService _groq = Get.find();
  final DatabaseService _db = Get.find();

  final messages = <Map<String, String>>[].obs;
  final isLoading = false.obs;

  @override
  void onInit() {
    _loadHistory();
    super.onInit();
  }

  Future<void> _loadHistory() async {
    final history = await _db.getChatMessages();
    if (history.isEmpty) {
      messages.add({
        'role': 'assistant',
        'content': 'Hi! I\'m your financial assistant. Ask me about your spending, savings, or anything about your finances.',
      });
    } else {
      messages.addAll(history);
    }
  }

  Future<String> loadFinancialContext() async {
    final now = DateTime.now();
    final income = await _db.getTotalIncome(now.month, now.year);
    final expense = await _db.getTotalSpent(now.month, now.year);
    final settings = await _db.getSettings();
    return 'Monthly Income: $income, Monthly Expenses: $expense, Budget: ${settings?.monthlyBudget ?? 0}, Currency: ${settings?.currency ?? 'INR'}';
  }

  Future<void> sendMessage(String msg) async {
    if (msg.trim().isEmpty) return;
    messages.add({'role': 'user', 'content': msg});
    await _db.saveChatMessage('user', msg);
    isLoading.value = true;

    final context = await loadFinancialContext();
    final reply = await _groq.chat(msg, context: context);

    isLoading.value = false;
    messages.add({'role': 'assistant', 'content': reply});
    await _db.saveChatMessage('assistant', reply);
  }

  Future<void> clearHistory() async {
    await _db.clearChatMessages();
    messages.clear();
    messages.add({
      'role': 'assistant',
      'content': 'Hi! I\'m your financial assistant. Ask me about your spending, savings, or anything about your finances.',
    });
  }

  Future<String> getInsights() async {
    final ctx = await loadFinancialContext();
    return _groq.getInsights(ctx);
  }
}
