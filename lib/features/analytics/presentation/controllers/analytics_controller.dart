import 'package:get/get.dart';
import 'package:pai_so/core/services/database_service.dart';

class AnalyticsController extends GetxController {
  final DatabaseService _db = Get.find();

  final selectedMonth = DateTime.now().month.obs;
  final selectedYear = DateTime.now().year.obs;

  void setMonth(int m) => selectedMonth.value = m;
  void setYear(int y) => selectedYear.value = y;

  Future<Map<String, double>> getExpenseBreakdown() async {
    final txs = await _db.getTransactionsByMonth(selectedMonth.value, selectedYear.value);
    final map = <String, double>{};
    for (final t in txs.where((t) => t.type == 'debit' || t.type == 'emi')) {
      map[t.category] = (map[t.category] ?? 0) + t.amount;
    }
    return map;
  }

  Future<List<Map<String, dynamic>>> getMonthlySpending() async {
    final list = <Map<String, dynamic>>[];
    for (int m = 1; m <= 12; m++) {
      final total = await _db.getTotalSpent(m, selectedYear.value);
      list.add({'month': m, 'amount': total});
    }
    return list;
  }

  Future<Map<String, double>> getIncomeVsExpense() async {
    final m = selectedMonth.value;
    final y = selectedYear.value;
    return {
      'income': await _db.getTotalIncome(m, y),
      'expense': await _db.getTotalSpent(m, y),
    };
  }

  Future<List<Map<String, dynamic>>> getSavingsTrend() async {
    final list = <Map<String, dynamic>>[];
    for (int m = 1; m <= 12; m++) {
      final income = await _db.getTotalIncome(m, selectedYear.value);
      final expense = await _db.getTotalSpent(m, selectedYear.value);
      list.add({'month': m, 'savings': income - expense});
    }
    return list;
  }

  Future<Map<String, double>> getCategoryAnalysis() async {
    return getExpenseBreakdown();
  }

  Future<void> loadAnalytics() async {
    update();
  }
}
