import 'package:flutter/material.dart';
import 'package:pai_so/core/utils/formatters.dart';

class FinancialSummaryCard extends StatelessWidget {
  final double balance;
  final double income;
  final double expenses;
  final double savings;
  final double investments;

  const FinancialSummaryCard({
    super.key,
    required this.balance,
    required this.income,
    required this.expenses,
    required this.savings,
    required this.investments,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Current Balance', style: theme.textTheme.labelMedium?.copyWith(color: cs.onSurfaceVariant)),
            const SizedBox(height: 4),
            Text(Formatters.currency(balance), style: theme.textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            Row(
              children: [
                _miniStat(context, 'Income', Formatters.currency(income), cs.primary),
                const SizedBox(width: 16),
                _miniStat(context, 'Expenses', Formatters.currency(expenses), cs.error),
                const SizedBox(width: 16),
                _miniStat(context, 'Savings', Formatters.currency(savings), cs.tertiary),
                const SizedBox(width: 16),
                _miniStat(context, 'Invested', Formatters.currency(investments), cs.secondary),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _miniStat(BuildContext context, String label, String value, Color color) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(width: 20, height: 3, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 6),
          Text(label, style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          const SizedBox(height: 2),
          Text(value, style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
