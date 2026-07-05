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
    final cs = theme.colorScheme;

    return Scaffold(
      backgroundColor: cs.surface,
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
                mainAxisSize: MainAxisSize.min,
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
              mainAxisSize: MainAxisSize.min,
              children: [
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
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              if (controller.filteredTransactions.isEmpty) {
                return Center(
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: cs.primary.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.receipt_long_rounded,
                              size: 64,
                              color: cs.primary,
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            'No Transactions Found',
                            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Try adjusting your filters or add a new transaction.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                          ),
                          const SizedBox(height: 24),
                          FilledButton.icon(
                            onPressed: () => Get.to(() => const AddTransactionPage()),
                            icon: const Icon(Icons.add),
                            label: const Text('Add Transaction'),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }
              return RefreshIndicator(
                onRefresh: controller.loadTransactions,
                child: ListView.builder(
                  padding: const EdgeInsets.only(top: 4),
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
              );
            }),
          ),
        ],
      ),
      floatingActionButton: Obx(() {
        if (controller.transactions.isEmpty) return const SizedBox.shrink();
        return FloatingActionButton(
          onPressed: () => Get.to(() => const AddTransactionPage()),
          child: const Icon(Icons.add),
        );
      }),
    );
  }

  void _showSearch(BuildContext context) {}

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

class _FilterBar extends StatefulWidget {
  final TransactionController controller;

  const _FilterBar({required this.controller});

  @override
  State<_FilterBar> createState() => _FilterBarState();
}

class _FilterBarState extends State<_FilterBar> {
  late final TextEditingController _searchCtrl;

  @override
  void initState() {
    super.initState();
    _searchCtrl = TextEditingController(text: widget.controller.searchQuery.value);
    
    // Sync external clears with local search controller
    widget.controller.searchQuery.listen((q) {
      if (q.isEmpty && _searchCtrl.text.isNotEmpty) {
        _searchCtrl.clear();
      }
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  static const _datePresets = ['Today', 'Yesterday', 'Last 7', 'Last 30', 'This Month'];

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            TextField(
              controller: _searchCtrl,
              onChanged: (v) => widget.controller.search(v),
              decoration: InputDecoration(
                hintText: 'Search merchant, note, category...',
                prefixIcon: const Icon(Icons.search, size: 20),
                suffixIcon: Obx(() => widget.controller.searchQuery.value.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded, size: 18),
                        onPressed: () {
                          _searchCtrl.clear();
                          widget.controller.search('');
                        },
                      )
                    : const SizedBox.shrink()),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                fillColor: cs.surfaceContainerHighest.withValues(alpha: 0.4),
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ..._datePresets.map((p) => Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: Obx(() => FilterChip(
                              label: Text(p, style: const TextStyle(fontSize: 12)),
                              selected: widget.controller.selectedDatePreset.value == p.toLowerCase(),
                              onSelected: (_) => widget.controller.setDatePreset(p.toLowerCase()),
                              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                            )),
                      )),
                  ActionChip(
                    label: const Text('Custom', style: TextStyle(fontSize: 12)),
                    onPressed: _pickCustomRange,
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _DropdownBox(
                    cs: cs,
                    child: Obx(() => DropdownButton<String>(
                          value: widget.controller.selectedCategory.value.isEmpty
                              ? null
                              : widget.controller.selectedCategory.value,
                          hint: const Text('Category', style: TextStyle(fontSize: 13)),
                          isDense: true,
                          underline: const SizedBox(),
                          items: [
                            const DropdownMenuItem(value: null, child: Text('All Categories', style: TextStyle(fontSize: 13))),
                            ...widget.controller.allCategories.map((c) =>
                                DropdownMenuItem(value: c, child: Text(c, style: const TextStyle(fontSize: 13)))),
                          ],
                          onChanged: (v) => widget.controller.filterByCategory(v ?? ''),
                        )),
                  ),
                  const SizedBox(width: 8),
                  _DropdownBox(
                    cs: cs,
                    child: Obx(() => DropdownButton<String>(
                          value: widget.controller.selectedType.value.isEmpty
                              ? null
                              : widget.controller.selectedType.value,
                          hint: const Text('Type', style: TextStyle(fontSize: 13)),
                          isDense: true,
                          underline: const SizedBox(),
                          items: [
                            const DropdownMenuItem(value: null, child: Text('All Types', style: TextStyle(fontSize: 13))),
                            ...AppConstants.transactionTypes.map((t) =>
                                DropdownMenuItem(value: t, child: Text(t, style: const TextStyle(fontSize: 13)))),
                          ],
                          onChanged: (v) => widget.controller.filterByType(v ?? ''),
                        )),
                  ),
                  const SizedBox(width: 8),
                  _DropdownBox(
                    cs: cs,
                    child: Obx(() => DropdownButton<String>(
                          value: '${widget.controller.sortField.value}_${widget.controller.sortAsc.value}',
                          hint: const Text('Sort', style: TextStyle(fontSize: 13)),
                          isDense: true,
                          underline: const SizedBox(),
                          items: const [
                            DropdownMenuItem(value: 'date_false', child: Text('Date ↓', style: TextStyle(fontSize: 13))),
                            DropdownMenuItem(value: 'date_true', child: Text('Date ↑', style: TextStyle(fontSize: 13))),
                            DropdownMenuItem(value: 'amount_false', child: Text('Amount ↓', style: TextStyle(fontSize: 13))),
                            DropdownMenuItem(value: 'amount_true', child: Text('Amount ↑', style: TextStyle(fontSize: 13))),
                            DropdownMenuItem(value: 'category_true', child: Text('A-Z', style: TextStyle(fontSize: 13))),
                            DropdownMenuItem(value: 'category_false', child: Text('Z-A', style: TextStyle(fontSize: 13))),
                          ],
                          onChanged: (v) {
                            if (v == null) return;
                            final parts = v.split('_');
                            widget.controller.sortBy(parts[0], parts[1] == 'true');
                          },
                        )),
                  ),
                ],
              ),
            ),
          ],
        ),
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
      widget.controller.filterByDateRange(range.start, range.end.add(const Duration(days: 1)));
    }
  }
}

class _DropdownBox extends StatelessWidget {
  final ColorScheme cs;
  final Widget child;

  const _DropdownBox({required this.cs, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.3)),
      ),
      child: child,
    );
  }
}
