import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pai_so/core/utils/formatters.dart';
import 'package:pai_so/features/income/presentation/controllers/income_controller.dart';
import 'package:pai_so/features/income/presentation/pages/add_income_page.dart';

class IncomePage extends StatelessWidget {
  const IncomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.put(IncomeController());
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Income')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Get.to(() => const AddIncomePage()),
        child: const Icon(Icons.add),
      ),
      body: Obx(() {
        if (c.incomeList.isEmpty) {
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
                  child: Icon(Icons.payments_outlined, size: 64, color: theme.colorScheme.primary),
                ),
                const SizedBox(height: 24),
                Text('No income entries yet', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('Track your earnings to get better insights', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () => Get.to(() => const AddIncomePage()),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Income'),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => c.loadIncome(),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Text('Monthly', style: theme.textTheme.bodySmall),
                            const SizedBox(height: 4),
                            Text(Formatters.currency(c.monthlyTotal.value),
                              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Text('Annual', style: theme.textTheme.bodySmall),
                            const SizedBox(height: 4),
                            Text(Formatters.currency(c.annualTotal.value),
                              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Text('Income History', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600, color: theme.colorScheme.onSurfaceVariant)),
              const SizedBox(height: 8),
              ...c.incomeList.map((inc) => Card(
                child: ListTile(
                  leading: CircleAvatar(child: Icon(_sourceIcon(inc.source))),
                  title: Text(inc.source, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                  subtitle: Text(Formatters.date(inc.date)),
                  trailing: Text(Formatters.currency(inc.amount),
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: theme.colorScheme.primary)),
                  onLongPress: () => Get.defaultDialog(
                    title: 'Delete Income',
                    middleText: 'Delete this income entry?',
                    textConfirm: 'Delete',
                    textCancel: 'Cancel',
                    confirmTextColor: Theme.of(context).colorScheme.onError,
                    onConfirm: () { c.deleteIncome(inc.id!); Get.back(); },
                  ),
                ),
              )),
            ],
          ),
        );
      }),
    );
  }

  IconData _sourceIcon(String source) {
    switch (source.toLowerCase()) {
      case 'salary': return Icons.business_center;
      case 'freelancing': return Icons.laptop;
      case 'business': return Icons.store;
      case 'rental income': return Icons.house;
      case 'investments': return Icons.trending_up;
      default: return Icons.attach_money;
    }
  }
}
