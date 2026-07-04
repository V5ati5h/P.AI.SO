import 'package:get/get.dart';
import 'package:pai_so/core/models/income_model.dart';
import 'package:pai_so/core/services/database_service.dart';

class IncomeController extends GetxController {
  final db = Get.find<DatabaseService>();

  final incomeList = <IncomeModel>[].obs;
  final monthlyTotal = 0.0.obs;
  final annualTotal = 0.0.obs;

  @override
  void onInit() {
    loadIncome();
    super.onInit();
  }

  Future<void> loadIncome() async {
    final items = await db.getIncome();
    incomeList.value = items;

    final now = DateTime.now();
    monthlyTotal.value = await db.getTotalIncomeAmount(now.month, now.year);

    double annual = 0;
    for (int m = 1; m <= 12; m++) {
      annual += await db.getTotalIncomeAmount(m, now.year);
    }
    annualTotal.value = annual;
  }

  Future<void> addIncome(IncomeModel income) async {
    await db.saveIncome(income);
    await loadIncome();
  }

  Future<void> deleteIncome(int id) async {
    await db.deleteIncome(id);
    await loadIncome();
  }
}
