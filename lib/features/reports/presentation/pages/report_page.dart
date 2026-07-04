import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pai_so/core/utils/formatters.dart';
import '../controllers/report_controller.dart';

class ReportPage extends GetView<ReportController> {
  const ReportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reports')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () {
                    if (controller.selectedMonth.value > 1) controller.setMonth(controller.selectedMonth.value - 1);
                    else { controller.setMonth(12); controller.setYear(controller.selectedYear.value - 1); }
                  },
                ),
                Obx(() => Text('${Formatters.monthYear(DateTime(controller.selectedYear.value, controller.selectedMonth.value, 1))}', style: Theme.of(context).textTheme.titleMedium)),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () {
                    if (controller.selectedMonth.value < 12) controller.setMonth(controller.selectedMonth.value + 1);
                    else { controller.setMonth(1); controller.setYear(controller.selectedYear.value + 1); }
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              children: [
                FilledButton.icon(icon: const Icon(Icons.calendar_month), label: const Text('Monthly'), onPressed: () => controller.generateMonthlyReport()),
                FilledButton.icon(icon: const Icon(Icons.date_range), label: const Text('Quarterly'), onPressed: () => controller.generateQuarterlyReport()),
                OutlinedButton.icon(icon: const Icon(Icons.calendar_today), label: const Text('Annual'), onPressed: () => controller.generateAnnualReport()),
              ],
            ),
            const SizedBox(height: 16),
            Obx(() {
              final data = controller.reportData.value;
              if (data == null) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      children: [
                        Icon(Icons.bar_chart, size: 48, color: Theme.of(context).colorScheme.outline),
                        const SizedBox(height: 8),
                        const Text('Generate a report to see your financial summary'),
                      ],
                    ),
                  ),
                );
              }
              return Column(
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${data['type']} Report - ${data['period']}', style: Theme.of(context).textTheme.titleMedium),
                          const Divider(),
                          _row('Total Income', Formatters.currency((data['income'] as double))),
                          _row('Total Expenses', Formatters.currency((data['expense'] as double))),
                          _row('Savings', Formatters.currency((data['savings'] as double)), valueColor: (data['savings'] as double) >= 0 ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.error),
                          _row('Transactions', '${data['transactionCount']}'),
                        ],
                      ),
                    ),
                  ),
                  if ((data['topCategories'] as List).isNotEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Top Categories', style: Theme.of(context).textTheme.titleSmall),
                            ...(data['topCategories'] as List).map((e) => _row(e.key as String, Formatters.currency(e.value as double))),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(child: OutlinedButton.icon(icon: const Icon(Icons.picture_as_pdf), label: const Text('PDF'), onPressed: () => controller.exportPdf())),
                      const SizedBox(width: 8),
                      Expanded(child: OutlinedButton.icon(icon: const Icon(Icons.table_chart), label: const Text('Excel'), onPressed: () => controller.exportExcel())),
                      const SizedBox(width: 8),
                      Expanded(child: FilledButton.icon(icon: const Icon(Icons.share), label: const Text('Share'), onPressed: () => controller.shareReport())),
                    ],
                  ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          Text(value, style: TextStyle(color: valueColor, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
