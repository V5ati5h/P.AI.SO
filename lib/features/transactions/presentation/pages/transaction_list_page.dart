import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pai_so/core/constants/app_constants.dart';
import 'package:pai_so/features/transactions/presentation/controllers/transaction_controller.dart';
import 'package:pai_so/features/transactions/presentation/pages/add_transaction_page.dart';
import 'package:pai_so/features/transactions/presentation/widgets/transaction_tile.dart';

class TransactionListPage extends GetView<TransactionController> {
  const TransactionListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        title: Obx(() {
          if (controller.isMultiSelectMode.value) {
            return Text('${controller.selectedTransactions.length} selected');
          }
          return const Text('Transactions');
        }),
        actions: [
          Obx(() {
            if (controller.isMultiSelectMode.value) {
              return Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.label_outline),
                    tooltip: 'Categorize',
                    onPressed: _showBulkCategorize,
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete),
                    tooltip: 'Delete',
                    onPressed: _confirmBulkDelete,
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: controller.clearSelection,
                  ),
                ],
              );
            }
            return Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: () => _showSearch(context),
                ),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert),
                  onSelected: (v) {
                    if (v == 'clear') controller.clearFilters();
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(value: 'clear', child: Text('Clear Filters')),
                  ],
                ),
              ],
            );
          }),
        ],
      ),
      body: Column(
        children: [
          _FilterBar(controller: controller),
          Obx(() {
            if (controller.isLoading.value) {
              return const Expanded(
                child: Center(child: CircularProgressIndicator()),
              );
            }
            if (controller.filteredTransactions.isEmpty) {
              return Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Icon(Icons.receipt_long, size: 48, color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5)),
                      ),
                      const SizedBox(height: 16),
                      Text('No transactions', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Text('Add your first transaction to get started', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                      const SizedBox(height: 16),
                      FilledButton.tonalIcon(
                        onPressed: () => Get.to(() => const AddTransactionPage()),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Add Transaction'),
                      ),
                    ],
                  ),
                ),
              );
            }
            return Expanded(
              child: RefreshIndicator(
                onRefresh: controller.loadTransactions,
                child: ListView.builder(
                  itemCount: controller.filteredTransactions.length,
                  itemBuilder: (_, i) {
                    final tx = controller.filteredTransactions[i];
                    return TransactionTile(
                      transaction: tx,
                      onDelete: () => controller.deleteTransaction(tx.id!),
                      onTap: () => Get.to(() => AddTransactionPage(transaction: tx)),
                    );
                  },
                ),
              ),
            );
          }),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Get.to(() => const AddTransactionPage()),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showSearch(BuildContext context) {
    final searchCtrl = TextEditingController();
    Get.defaultDialog(
      title: 'Search',
      content: TextField(
        controller: searchCtrl,
        autofocus: true,
        decoration: const InputDecoration(
          hintText: 'Search by merchant, notes, category...',
          prefixIcon: Icon(Icons.search),
        ),
        onSubmitted: (v) {
          controller.search(v);
          Get.back();
        },
      ),
    );
  }

  void _confirmBulkDelete() async {
    final confirm = await Get.defaultDialog<bool>(
      title: 'Delete',
      middleText: 'Delete ${controller.selectedTransactions.length} transactions?',
      textConfirm: 'Delete',
      textCancel: 'Cancel',
      confirmTextColor: Theme.of(Get.context!).colorScheme.onError,
    );
    if (confirm == true) controller.bulkDelete();
  }

  void _showBulkCategorize() {
    Get.defaultDialog(
      title: 'Set Category',
      content: Wrap(
        spacing: 8,
        runSpacing: 4,
        children: AppConstants.categories
            .map((c) => ActionChip(
                  label: Text(c),
                  onPressed: () {
                    controller.bulkCategorize(c);
                    Get.back();
                  },
                ))
            .toList(),
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  final TransactionController controller;

  const _FilterBar({required this.controller});

  static const _datePresets = ['Today', 'Yesterday', 'Last 7', 'Last 30', 'This Month'];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        border: Border(bottom: BorderSide(color: Theme.of(context).dividerColor)),
      ),
      child: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ..._datePresets.map((p) => Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: Obx(() => FilterChip(
                            label: Text(p, style: const TextStyle(fontSize: 12)),
                            selected: controller.selectedDatePreset.value == p.toLowerCase(),
                            onSelected: (_) => controller.setDatePreset(p.toLowerCase()),
                          )),
                    )),
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: ActionChip(
                    label: const Text('Custom', style: TextStyle(fontSize: 12)),
                    onPressed: _pickCustomRange,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                Obx(() => DropdownButton<String>(
                      value: controller.selectedCategory.value.isEmpty
                          ? null
                          : controller.selectedCategory.value,
                      hint: const Text('Category', style: TextStyle(fontSize: 12)),
                      items: [
                        const DropdownMenuItem(value: null, child: Text('All')),
                        ...AppConstants.categories.map((c) =>
                            DropdownMenuItem(value: c, child: Text(c))),
                      ],
                      onChanged: (v) => controller.filterByCategory(v ?? ''),
                    )),
                const SizedBox(width: 12),
                Obx(() => DropdownButton<String>(
                      value: controller.selectedType.value.isEmpty
                          ? null
                          : controller.selectedType.value,
                      hint: const Text('Type', style: TextStyle(fontSize: 12)),
                      items: [
                        const DropdownMenuItem(value: null, child: Text('All')),
                        ...AppConstants.transactionTypes.map((t) =>
                            DropdownMenuItem(value: t, child: Text(t))),
                      ],
                      onChanged: (v) => controller.filterByType(v ?? ''),
                    )),
                const SizedBox(width: 12),
                Obx(() => DropdownButton<String>(
                      value: '${controller.sortField.value}_${controller.sortAsc.value}',
                      hint: const Text('Sort', style: TextStyle(fontSize: 12)),
                      items: const [
                        DropdownMenuItem(value: 'date_false', child: Text('Date \u2193')),
                        DropdownMenuItem(value: 'date_true', child: Text('Date \u2191')),
                        DropdownMenuItem(value: 'amount_false', child: Text('Amount \u2193')),
                        DropdownMenuItem(value: 'amount_true', child: Text('Amount \u2191')),
                        DropdownMenuItem(value: 'category_true', child: Text('Category A-Z')),
                        DropdownMenuItem(value: 'category_false', child: Text('Category Z-A')),
                      ],
                      onChanged: (v) {
                        if (v == null) return;
                        final parts = v.split('_');
                        controller.sortBy(parts[0], parts[1] == 'true');
                      },
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickCustomRange() async {
    final range = await showDateRangePicker(
      context: Get.context!,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (range != null) {
      controller.filterByDateRange(range.start, range.end.add(const Duration(days: 1)));
    }
  }
}
