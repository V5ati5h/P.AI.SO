import 'package:get/get.dart';
import 'package:pai_so/core/constants/app_constants.dart';
import 'package:pai_so/core/models/transaction_model.dart';
import 'package:pai_so/core/services/database_service.dart';
import 'package:pai_so/features/profile/presentation/controllers/profile_controller.dart';

class TransactionController extends GetxController {
  final db = Get.find<DatabaseService>();

  final transactions = <TransactionModel>[].obs;
  final filteredTransactions = <TransactionModel>[].obs;
  final isLoading = false.obs;
  final selectedTransactions = <int>{}.obs;
  final isMultiSelectMode = false.obs;

  final searchQuery = ''.obs;
  final selectedCategory = ''.obs;
  final selectedDatePreset = ''.obs;
  final customStart = Rxn<DateTime>();
  final customEnd = Rxn<DateTime>();
  final sortField = 'date'.obs;
  final sortAsc = false.obs;
  final amountMin = 0.0.obs;
  final amountMax = double.infinity.obs;
  final selectedType = ''.obs;

  @override
  void onInit() {
    loadTransactions();
    super.onInit();
  }

  Future<void> loadTransactions() async {
    isLoading.value = true;
    transactions.value = await db.getTransactions();
    _applyFilters();
    isLoading.value = false;
  }

  Future<void> addTransaction(TransactionModel tx) async {
    await db.saveTransaction(tx);
    loadTransactions();
  }

  Future<void> editTransaction(TransactionModel tx) async {
    await db.saveTransaction(tx);
    loadTransactions();
  }

  Future<void> deleteTransaction(int id) async {
    await db.deleteTransaction(id);
    transactions.removeWhere((t) => t.id == id);
    _applyFilters();
  }

  Future<void> archiveTransaction(int id) async {
    await db.archiveTransaction(id);
    transactions.removeWhere((t) => t.id == id);
    _applyFilters();
  }

  void filterByDateRange(DateTime start, DateTime end) {
    selectedDatePreset.value = 'custom';
    customStart.value = start;
    customEnd.value = end;
    _applyFilters();
  }

  void filterByCategory(String cat) {
    selectedCategory.value = cat;
    _applyFilters();
  }

  void filterByType(String type) {
    selectedType.value = type;
    _applyFilters();
  }

  void filterByAmountRange(double min, double max) {
    amountMin.value = min;
    amountMax.value = max;
    _applyFilters();
  }

  void search(String query) {
    searchQuery.value = query;
    _applyFilters();
  }

  void sortBy(String field, bool asc) {
    sortField.value = field;
    sortAsc.value = asc;
    _applyFilters();
  }

  void setDatePreset(String preset) {
    selectedDatePreset.value = preset;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    switch (preset) {
      case 'today':
        customStart.value = today;
        customEnd.value = today.add(const Duration(days: 1));
        break;
      case 'yesterday':
        customStart.value = today.subtract(const Duration(days: 1));
        customEnd.value = today;
        break;
      case 'last7':
        customStart.value = today.subtract(const Duration(days: 7));
        customEnd.value = today.add(const Duration(days: 1));
        break;
      case 'last30':
        customStart.value = today.subtract(const Duration(days: 30));
        customEnd.value = today.add(const Duration(days: 1));
        break;
      case 'thisMonth':
        customStart.value = DateTime(now.year, now.month, 1);
        customEnd.value = DateTime(now.year, now.month + 1, 0, 23, 59, 59);
        break;
      default:
        break;
    }
    _applyFilters();
  }

  void toggleSelect(int id) {
    if (selectedTransactions.contains(id)) {
      selectedTransactions.remove(id);
      if (selectedTransactions.isEmpty) isMultiSelectMode.value = false;
    } else {
      selectedTransactions.add(id);
      isMultiSelectMode.value = true;
    }
  }

  void clearSelection() {
    selectedTransactions.clear();
    isMultiSelectMode.value = false;
  }

  List<String> get allCategories {
    final custom = _loadCustomCategories();
    return [...AppConstants.categories, ...custom];
  }

  List<String> _loadCustomCategories() {
    try {
      final s = Get.find<ProfileController>().settings.value;
      return s?.customCategories ?? [];
    } catch (_) {
      return [];
    }
  }

  Future<void> addCustomCategory(String cat) async {
    final profileCtrl = Get.find<ProfileController>();
    final s = profileCtrl.settings.value;
    if (s == null) return;
    if (s.customCategories.contains(cat)) return;
    s.customCategories = [...s.customCategories, cat];
    await Get.find<DatabaseService>().saveSettings(s);
    profileCtrl.settings.refresh();
  }

  Future<void> removeCustomCategory(String cat) async {
    final profileCtrl = Get.find<ProfileController>();
    final s = profileCtrl.settings.value;
    if (s == null) return;
    s.customCategories = s.customCategories.where((c) => c != cat).toList();
    await Get.find<DatabaseService>().saveSettings(s);
    profileCtrl.settings.refresh();
  }

  List<String> get allTransactionTypes {
    final custom = _loadCustomTypes();
    return [...AppConstants.transactionTypes, ...custom];
  }

  List<String> _loadCustomTypes() {
    try {
      final s = Get.find<ProfileController>().settings.value;
      return s?.customTransactionTypes ?? [];
    } catch (_) {
      return [];
    }
  }

  Future<void> addCustomTransactionType(String type) async {
    final profileCtrl = Get.find<ProfileController>();
    final s = profileCtrl.settings.value;
    if (s == null) return;
    if (s.customTransactionTypes.contains(type)) return;
    s.customTransactionTypes = [...s.customTransactionTypes, type];
    await Get.find<DatabaseService>().saveSettings(s);
    profileCtrl.settings.refresh();
  }

  Future<void> removeCustomTransactionType(String type) async {
    final profileCtrl = Get.find<ProfileController>();
    final s = profileCtrl.settings.value;
    if (s == null) return;
    s.customTransactionTypes = s.customTransactionTypes.where((t) => t != type).toList();
    await Get.find<DatabaseService>().saveSettings(s);
    profileCtrl.settings.refresh();
  }

  Future<void> bulkDelete() async {
    for (final id in selectedTransactions) {
      await db.deleteTransaction(id);
    }
    clearSelection();
    loadTransactions();
  }

  Future<void> bulkCategorize(String category) async {
    for (final id in selectedTransactions) {
      final tx = transactions.firstWhereOrNull((t) => t.id == id);
      if (tx != null) {
        tx.category = category;
        await db.saveTransaction(tx);
      }
    }
    clearSelection();
    loadTransactions();
  }

  void _applyFilters() {
    var result = List<TransactionModel>.from(transactions);

    if (searchQuery.isNotEmpty) {
      final q = searchQuery.value.toLowerCase();
      result = result.where((t) =>
        (t.merchant?.toLowerCase() ?? '').contains(q) ||
        (t.notes?.toLowerCase() ?? '').contains(q) ||
        t.category.toLowerCase().contains(q) ||
        (t.referenceNumber?.toLowerCase() ?? '').contains(q)
      ).toList();
    }

    if (selectedCategory.isNotEmpty) {
      result = result.where((t) => t.category == selectedCategory.value).toList();
    }

    if (selectedType.isNotEmpty) {
      result = result.where((t) => t.type == selectedType.value).toList();
    }

    if (customStart.value != null && customEnd.value != null) {
      result = result.where((t) =>
        t.date.isAfter(customStart.value!) && t.date.isBefore(customEnd.value!)
      ).toList();
    }

    if (amountMin.value > 0) {
      result = result.where((t) => t.amount >= amountMin.value).toList();
    }
    if (amountMax.value < double.infinity) {
      result = result.where((t) => t.amount <= amountMax.value).toList();
    }

    result.sort((a, b) {
      int cmp;
      switch (sortField.value) {
        case 'amount':
          cmp = a.amount.compareTo(b.amount);
          break;
        case 'category':
          cmp = a.category.compareTo(b.category);
          break;
        default:
          cmp = a.date.compareTo(b.date);
      }
      return sortAsc.value ? cmp : -cmp;
    });

    filteredTransactions.value = result;
  }

  void clearFilters() {
    searchQuery.value = '';
    selectedCategory.value = '';
    selectedDatePreset.value = '';
    selectedType.value = '';
    amountMin.value = 0;
    amountMax.value = double.infinity;
    customStart.value = null;
    customEnd.value = null;
    sortField.value = 'date';
    sortAsc.value = false;
    _applyFilters();
  }
}
