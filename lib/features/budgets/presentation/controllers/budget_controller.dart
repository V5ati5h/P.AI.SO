import 'package:get/get.dart';
import 'package:pai_so/core/models/budget_model.dart';
import 'package:pai_so/core/services/database_service.dart';

class BudgetController extends GetxController {
  final db = Get.find<DatabaseService>();

  final budgets = <BudgetModel>[].obs;
  final selectedMonth = DateTime.now().month.obs;
  final selectedYear = DateTime.now().year.obs;
  final totalBudget = 0.0.obs;
  final totalSpent = 0.0.obs;

  @override
  void onInit() {
    loadBudgets();
    super.onInit();
  }

  Future<void> loadBudgets() async {
    final items = await db.getBudgets(selectedMonth.value, selectedYear.value);
    budgets.value = items;
    totalBudget.value = items.fold(0, (s, b) => s + b.limit);
    totalSpent.value = items.fold(0, (s, b) => s + b.spent);
    await db.updateBudgetSpent(selectedMonth.value, selectedYear.value);
    budgets.refresh();
  }

  Future<void> addBudget(BudgetModel budget) async {
    await db.saveBudget(budget);
    await loadBudgets();
  }

  Future<void> deleteBudget(int id) async {
    await db.deleteBudget(id);
    await loadBudgets();
  }

  void selectMonth(int month, int year) {
    selectedMonth.value = month;
    selectedYear.value = year;
    loadBudgets();
  }

  double getCategorySpending(String category) {
    final b = budgets.firstWhereOrNull((b) => b.category == category);
    return b?.spent ?? 0;
  }
}
