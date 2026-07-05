import 'dart:math';
import 'package:get/get.dart';
import 'package:pai_so/core/models/transaction_model.dart';
import 'package:pai_so/core/models/reminder_model.dart';
import 'package:pai_so/core/services/database_service.dart';

class DashboardController extends GetxController {
  final DatabaseService _db = Get.find();

  final balance = 0.0.obs;
  final monthlyIncome = 0.0.obs;
  final monthlyExpenses = 0.0.obs;
  final savings = 0.0.obs;
  final totalInvested = 0.0.obs;
  final healthScore = 0.obs;
  final upcomingBills = <ReminderModel>[].obs;
  final recentTransactions = <TransactionModel>[].obs;
  final isLoading = false.obs;

  int get _month => DateTime.now().month;
  int get _year => DateTime.now().year;

  @override
  void onInit() {
    loadDashboard();
    super.onInit();
  }

  Future<void> loadDashboard() async {
    isLoading.value = true;

    monthlyIncome.value = await _db.getTotalIncome(_month, _year);
    monthlyExpenses.value = await _db.getTotalSpent(_month, _year);
    totalInvested.value = await _db.getTotalByType('investment', _month, _year);

    savings.value = monthlyIncome.value - monthlyExpenses.value;
    balance.value = savings.value - totalInvested.value;

    upcomingBills.value = await _db.getUpcomingReminders();

    final all = await _db.getTransactions();
    recentTransactions.value = all.take(10).toList();

    await calculateHealthScore();

    isLoading.value = false;
  }

  Future<void> calculateHealthScore() async {
    final settings = await _db.getSettings();
    final budget = settings?.monthlyBudget ?? 0;

    final sr = monthlyIncome.value > 0
        ? ((monthlyIncome.value - monthlyExpenses.value) / monthlyIncome.value * 100).clamp(0, 100)
        : 0.0;

    final ba = budget > 0 && monthlyExpenses.value > 0
        ? (budget / monthlyExpenses.value * 100).clamp(0, 100)
        : 50.0;

    // ponytail: naive consistency, per-category variance if needed
    double sc = 80;
    try {
      final amounts = await Future.wait([1, 2, 3].map((m) {
        final month = _month - m;
        return _db.getTotalSpent(month <= 0 ? month + 12 : month, month <= 0 ? _year - 1 : _year);
      }));
      if (amounts.every((a) => a > 0)) {
        final avg = amounts.fold(0.0, (a, b) => a + b) / 3;
        final variance = amounts.fold(0.0, (a, b) => a + (b - avg) * (b - avg)) / 3;
        final cv = sqrt(variance) / avg;
        sc = (100 - (cv.clamp(0.0, 1.0) * 50)).clamp(0.0, 100.0);
      }
    } catch (_) {}

    double bp = 100;
    final reminders = await _db.getReminders();
    if (reminders.isNotEmpty) {
      final paid = reminders.where((r) => r.isPaid).length;
      bp = (paid / reminders.length * 100).clamp(0, 100);
    }

    healthScore.value = (sr * 0.3 + ba * 0.3 + sc * 0.2 + bp * 0.2).round();
  }
}
