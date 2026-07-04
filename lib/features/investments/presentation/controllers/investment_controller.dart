import 'package:get/get.dart';
import 'package:pai_so/core/models/investment_model.dart';
import 'package:pai_so/core/services/database_service.dart';

class InvestmentController extends GetxController {
  final db = Get.find<DatabaseService>();

  final investments = <InvestmentModel>[].obs;
  final totalInvested = 0.0.obs;
  final portfolioAllocation = <String, double>{}.obs;

  @override
  void onInit() {
    loadInvestments();
    super.onInit();
  }

  Future<void> loadInvestments() async {
    final items = await db.getInvestments();
    investments.value = items;
    totalInvested.value = items.fold(0, (s, i) => s + i.amount);

    final allocation = <String, double>{};
    for (final inv in items) {
      allocation[inv.type] = (allocation[inv.type] ?? 0) + inv.amount;
    }
    portfolioAllocation.value = Map.from(allocation);
  }

  Future<void> addInvestment(InvestmentModel investment) async {
    await db.saveInvestment(investment);
    await loadInvestments();
  }

  Future<void> deleteInvestment(int id) async {
    await db.deleteInvestment(id);
    await loadInvestments();
  }
}
