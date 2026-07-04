import 'dart:io';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:pai_so/core/services/database_service.dart';
import 'package:pai_so/core/utils/formatters.dart';

class ReportController extends GetxController {
  final DatabaseService _db = Get.find();

  final selectedMonth = DateTime.now().month.obs;
  final selectedYear = DateTime.now().year.obs;
  final reportData = Rx<Map<String, dynamic>?>(null);

  void setMonth(int m) => selectedMonth.value = m;
  void setYear(int y) => selectedYear.value = y;

  Future<void> generateMonthlyReport() async {
    final m = selectedMonth.value;
    final y = selectedYear.value;
    final income = await _db.getTotalIncome(m, y);
    final expense = await _db.getTotalSpent(m, y);
    final txs = await _db.getTransactionsByMonth(m, y);
    final savings = income - expense;
    final categories = <String, double>{};
    for (final t in txs.where((t) => t.type == 'debit' || t.type == 'emi')) {
      categories[t.category] = (categories[t.category] ?? 0) + t.amount;
    }
    final topCategories = categories.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final budgets = await _db.getBudgets(m, y);

    reportData.value = {
      'type': 'Monthly',
      'period': '${Formatters.monthYear(DateTime(y, m, 1))}',
      'income': income,
      'expense': expense,
      'savings': savings,
      'transactionCount': txs.length,
      'topCategories': topCategories.take(5).toList(),
      'budgets': budgets,
      'transactions': txs,
    };
  }

  Future<void> generateQuarterlyReport() async {
    final m = selectedMonth.value;
    final y = selectedYear.value;
    final startQ = ((m - 1) ~/ 3) * 3 + 1;
    double totalIncome = 0, totalExpense = 0;
    final allTxs = <dynamic>[];
    for (int i = 0; i < 3; i++) {
      totalIncome += await _db.getTotalIncome(startQ + i, y);
      totalExpense += await _db.getTotalSpent(startQ + i, y);
      allTxs.addAll(await _db.getTransactionsByMonth(startQ + i, y));
    }
    reportData.value = {
      'type': 'Quarterly',
      'period': 'Q${(startQ ~/ 3) + 1} $y',
      'income': totalIncome,
      'expense': totalExpense,
      'savings': totalIncome - totalExpense,
      'transactionCount': allTxs.length,
      'topCategories': [],
      'budgets': [],
      'transactions': allTxs,
    };
  }

  Future<void> generateAnnualReport() async {
    final y = selectedYear.value;
    double totalIncome = 0, totalExpense = 0;
    int totalTx = 0;
    for (int m = 1; m <= 12; m++) {
      totalIncome += await _db.getTotalIncome(m, y);
      totalExpense += await _db.getTotalSpent(m, y);
      totalTx += (await _db.getTransactionsByMonth(m, y)).length;
    }
    reportData.value = {
      'type': 'Annual',
      'period': '$y',
      'income': totalIncome,
      'expense': totalExpense,
      'savings': totalIncome - totalExpense,
      'transactionCount': totalTx,
      'topCategories': [],
      'budgets': [],
      'transactions': [],
    };
  }

  Future<void> exportPdf() async {
    // ponytail: placeholder. Add pdf package generation when needed.
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/report_${DateTime.now().millisecondsSinceEpoch}.pdf');
    await file.writeAsString('P.AI.SO Report - ${reportData.value?['period']}');
  }

  Future<void> exportExcel() async {
    // ponytail: placeholder. Add excel package generation when needed.
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/report_${DateTime.now().millisecondsSinceEpoch}.xlsx');
    await file.writeAsString('P.AI.SO Report - ${reportData.value?['period']}');
  }

  Future<void> shareReport() async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/report_${DateTime.now().millisecondsSinceEpoch}.txt');
    final data = reportData.value;
    if (data == null) return;
    await file.writeAsString('''
P.AI.SO Report
Type: ${data['type']}
Period: ${data['period']}
Income: ${Formatters.currency(data['income'] as double)}
Expenses: ${Formatters.currency(data['expense'] as double)}
Savings: ${Formatters.currency(data['savings'] as double)}
Transactions: ${data['transactionCount']}
''');
    await SharePlus.instance.share(ShareParams(files: [XFile(file.path)], text: 'P.AI.SO Report'));
  }
}
