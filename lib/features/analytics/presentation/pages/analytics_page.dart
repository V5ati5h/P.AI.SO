import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pai_so/core/utils/formatters.dart';
import '../controllers/analytics_controller.dart';
import '../widgets/expense_pie_chart.dart';
import '../widgets/monthly_bar_chart.dart';

class AnalyticsPage extends GetView<AnalyticsController> {
  const AnalyticsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        title: const Text('Analytics'),
      ),
      body: Obx(() {
        final m = controller.selectedMonth.value;
        final y = controller.selectedYear.value;
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton.filledTonal(
                        icon: const Icon(Icons.chevron_left_rounded, size: 20),
                        onPressed: () {
                          if (m > 1) {
                            controller.setMonth(m - 1);
                          } else {
                            controller.setMonth(12);
                            controller.setYear(y - 1);
                          }
                        },
                        style: IconButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(36, 36),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          '${_monthName(m)} $y',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: cs.primary,
                          ),
                        ),
                      ),
                      IconButton.filledTonal(
                        icon: const Icon(Icons.chevron_right_rounded, size: 20),
                        onPressed: () {
                          if (m < 12) {
                            controller.setMonth(m + 1);
                          } else {
                            controller.setMonth(1);
                            controller.setYear(y + 1);
                          }
                        },
                        style: IconButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(36, 36),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              _buildSectionHeader(theme, cs, 'Expense Breakdown', Icons.pie_chart_outline_rounded),
              const SizedBox(height: 10),
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: SizedBox(height: 240, child: const ExpensePieChart()),
                ),
              ),
              const SizedBox(height: 24),
              _buildSectionHeader(theme, cs, 'Monthly Spending', Icons.bar_chart_rounded),
              const SizedBox(height: 10),
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: SizedBox(height: 240, child: const MonthlyBarChart()),
                ),
              ),
              const SizedBox(height: 24),
              _buildSectionHeader(theme, cs, 'Income vs Expense', Icons.compare_arrows_rounded),
              const SizedBox(height: 10),
              FutureBuilder<Map<String, double>>(
                future: controller.getIncomeVsExpense(),
                builder: (_, snap) {
                  if (!snap.hasData) {
                    return Card(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: const Padding(
                        padding: EdgeInsets.all(32),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                    );
                  }
                  final d = snap.data!;
                  final income = d['income'] ?? 0;
                  final expense = d['expense'] ?? 0;
                  final ratio = income > 0 ? (expense / income).clamp(0.0, 1.0) : 0.0;
                  return Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(child: _statTile('Income', income, cs.primary, Icons.trending_up_rounded)),
                              const SizedBox(width: 12),
                              Expanded(child: _statTile('Expense', expense, cs.error, Icons.trending_down_rounded)),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Spending Ratio', style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.bold)),
                              Text('${(ratio * 100).toStringAsFixed(0)}%', style: TextStyle(fontWeight: FontWeight.bold, color: cs.error)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: ratio,
                              backgroundColor: cs.surfaceContainerHighest,
                              color: cs.error,
                              minHeight: 10,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'You spent ${(ratio * 100).toStringAsFixed(0)}% of your monthly income.',
                            style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildSectionHeader(ThemeData theme, ColorScheme cs, String title, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: cs.primaryContainer,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 18, color: cs.onPrimaryContainer),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: cs.onSurface,
          ),
        ),
      ],
    );
  }

  Widget _statTile(String label, double amount, Color color, IconData icon) {
    final theme = Theme.of(Get.context!);
    final cs = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.12), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: theme.textTheme.labelMedium?.copyWith(color: cs.onSurfaceVariant, fontWeight: FontWeight.bold)),
              Icon(icon, color: color, size: 18),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            Formatters.currency(amount),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  String _monthName(int m) => ['', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'][m];
}
