import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pai_so/core/models/budget_model.dart';
import 'package:pai_so/core/utils/formatters.dart';
import 'package:pai_so/features/budgets/presentation/controllers/budget_controller.dart';
import 'package:pai_so/features/budgets/presentation/pages/add_budget_page.dart';

class BudgetPage extends StatelessWidget {
  const BudgetPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.put(BudgetController());
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Budgets')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Get.to(() => const AddBudgetPage()),
        child: const Icon(Icons.add),
      ),
      body: Obx(() {
        if (c.budgets.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.account_balance_wallet_outlined, size: 64, color: theme.colorScheme.primary),
                ),
                const SizedBox(height: 24),
                Text('No budgets yet', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('Create a budget to track your spending limits', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () => Get.to(() => const AddBudgetPage()),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Budget'),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => c.loadBudgets(),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _MonthYearSelector(c: c),
              const SizedBox(height: 16),
              _OverallBudgetCard(c: c, theme: theme),
              const SizedBox(height: 16),
              ...c.budgets.where((b) => b.category != 'overall').map((b) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _CategoryBudgetCard(budget: b, onDelete: () => c.deleteBudget(b.id!)),
              )),
            ],
          ),
        );
      }),
    );
  }
}

class _MonthYearSelector extends StatelessWidget {
  final BudgetController c;
  const _MonthYearSelector({required this.c});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: () {
            if (c.selectedMonth.value == 1) {
              c.selectMonth(12, c.selectedYear.value - 1);
            } else {
              c.selectMonth(c.selectedMonth.value - 1, c.selectedYear.value);
            }
          },
        ),
        Text(
          Formatters.monthYear(DateTime(c.selectedYear.value, c.selectedMonth.value)),
          style: Theme.of(context).textTheme.titleLarge,
        ),
        IconButton(
          icon: const Icon(Icons.chevron_right),
          onPressed: () {
            if (c.selectedMonth.value == 12) {
              c.selectMonth(1, c.selectedYear.value + 1);
            } else {
              c.selectMonth(c.selectedMonth.value + 1, c.selectedYear.value);
            }
          },
        ),
      ],
    );
  }
}

class _OverallBudgetCard extends StatelessWidget {
  final BudgetController c;
  final ThemeData theme;
  const _OverallBudgetCard({required this.c, required this.theme});

  @override
  Widget build(BuildContext context) {
    final overall = c.budgets.firstWhereOrNull((b) => b.category == 'overall');
    if (overall == null) return const SizedBox.shrink();

    final pct = overall.percentage;
    Color barColor;
    if (overall.isOverspent) {
      barColor = theme.colorScheme.error;
    } else if (pct >= 75) {
      barColor = theme.colorScheme.tertiary;
    } else {
      barColor = theme.colorScheme.primary;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Overall Budget', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: overall.limit > 0 ? overall.spent / overall.limit : 0,
                minHeight: 12,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
                valueColor: AlwaysStoppedAnimation(barColor),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Spent: ${Formatters.currency(overall.spent)}', style: theme.textTheme.bodyMedium),
                Text('Limit: ${Formatters.currency(overall.limit)}', style: theme.textTheme.bodyMedium),
              ],
            ),
            if (overall.isOverspent)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  children: [
                    Icon(Icons.warning_amber_rounded, size: 16, color: theme.colorScheme.error),
                    const SizedBox(width: 4),
                    Text('Overspent by ${Formatters.currency(overall.remaining.abs())}',
                      style: TextStyle(color: theme.colorScheme.error, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CategoryBudgetCard extends StatelessWidget {
  final BudgetModel budget;
  final VoidCallback onDelete;
  const _CategoryBudgetCard({required this.budget, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pct = budget.percentage;

    Color barColor;
    if (budget.isOverspent) {
      barColor = theme.colorScheme.error;
    } else if (pct >= 75) {
      barColor = theme.colorScheme.tertiary;
    } else {
      barColor = theme.colorScheme.primary;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(budget.name, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600))),
                PopupMenuButton<String>(
                  onSelected: (v) => onDelete(),
                  itemBuilder: (_) => [const PopupMenuItem(value: 'delete', child: Text('Delete'))],
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: budget.limit > 0 ? budget.spent / budget.limit : 0,
                minHeight: 8,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
                valueColor: AlwaysStoppedAnimation(barColor),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${Formatters.currency(budget.spent)} / ${Formatters.currency(budget.limit)}',
                  style: theme.textTheme.bodySmall),
                Text('${pct.toStringAsFixed(1)}%', style: theme.textTheme.bodySmall),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Remaining: ${Formatters.currency(budget.remaining)}',
                  style: TextStyle(
                    fontSize: 12,
                    color: budget.isOverspent ? theme.colorScheme.error : theme.colorScheme.primary,
                    fontWeight: FontWeight.w500,
                  )),
                if (budget.isOverspent)
                  Text('Overspent!', style: TextStyle(fontSize: 12, color: theme.colorScheme.error, fontWeight: FontWeight.w600)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
