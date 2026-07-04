import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fl_chart/fl_chart.dart';
import '../controllers/analytics_controller.dart';

class ExpensePieChart extends StatelessWidget {
  const ExpensePieChart({super.key});

  static const _colors = [
    Colors.red, Colors.blue, Colors.green, Colors.orange,
    Colors.purple, Colors.teal, Colors.pink, Colors.amber,
    Colors.indigo, Colors.cyan, Colors.brown, Colors.grey,
  ];

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<AnalyticsController>();
    return FutureBuilder<Map<String, double>>(
      future: ctrl.getExpenseBreakdown(),
      builder: (_, snap) {
        if (!snap.hasData || snap.data!.isEmpty) {
          return const Center(child: Text('No data'));
        }
        final data = snap.data!;
        final total = data.values.fold(0.0, (a, b) => a + b);
        if (total == 0) return const Center(child: Text('No expenses'));

        return Row(
          children: [
            Expanded(
              child: PieChart(
                PieChartData(
                  sections: data.entries.toList().asMap().entries.map((e) {
                    final i = e.key;
                    final entry = e.value;
                    return PieChartSectionData(
                      value: entry.value,
                      color: _colors[i % _colors.length],
                      radius: 60,
                      title: '${(entry.value / total * 100).toStringAsFixed(0)}%',
                      titleStyle: const TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold),
                    );
                  }).toList(),
                  sectionsSpace: 2,
                  centerSpaceRadius: 30,
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: data.entries.toList().asMap().entries.map((e) {
                final i = e.key;
                final entry = e.value;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(width: 10, height: 10, color: _colors[i % _colors.length]),
                      const SizedBox(width: 4),
                      Text('${entry.key} (${(entry.value / total * 100).toStringAsFixed(0)}%)', style: const TextStyle(fontSize: 11)),
                    ],
                  ),
                );
              }).toList(),
            ),
          ],
        );
      },
    );
  }
}
