import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pai_so/core/utils/formatters.dart';
import 'package:pai_so/features/investments/presentation/controllers/investment_controller.dart';
import 'package:pai_so/features/investments/presentation/pages/add_investment_page.dart';

class InvestmentPage extends StatelessWidget {
  const InvestmentPage({super.key});

  static const _colors = [
    Color(0xFF4F46E5), Color(0xFF059669), Color(0xFFD97706),
    Color(0xFFDC2626), Color(0xFF7C3AED), Color(0xFF0891B2),
    Color(0xFFDB2777), Color(0xFF65A30D),
  ];

  @override
  Widget build(BuildContext context) {
    final c = Get.put(InvestmentController());
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Investments')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Get.to(() => const AddInvestmentPage()),
        child: const Icon(Icons.add),
      ),
      body: Obx(() {
        if (c.investments.isEmpty) {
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
                  child: Icon(Icons.show_chart_outlined, size: 64, color: theme.colorScheme.primary),
                ),
                const SizedBox(height: 24),
                Text('No investments yet', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('Start investing and track your portfolio here', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () => Get.to(() => const AddInvestmentPage()),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Investment'),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => c.loadInvestments(),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text('Total Invested', style: theme.textTheme.bodySmall),
                      const SizedBox(height: 4),
                      Text(Formatters.currency(c.totalInvested.value),
                        style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (c.portfolioAllocation.isNotEmpty) ...[
                Text('Portfolio Allocation', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 12),
                _PieChart(allocation: c.portfolioAllocation, total: c.totalInvested.value),
                const SizedBox(height: 12),
                ...c.portfolioAllocation.entries.toList().asMap().entries.map((e) => _LegendRow(
                  color: _colors[e.key % _colors.length],
                  label: e.value.key,
                  amount: e.value.value,
                  total: c.totalInvested.value,
                )),
                const SizedBox(height: 16),
              ],
              Text('History', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              ...c.investments.map((inv) => Card(
                child: ListTile(
                  leading: CircleAvatar(child: Icon(_typeIcon(inv.type))),
                  title: Text(inv.name, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                  subtitle: Text('${inv.type} • ${Formatters.date(inv.date)}'),
                  trailing: Text(Formatters.currency(inv.amount),
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  onLongPress: () => Get.defaultDialog(
                    title: 'Delete Investment',
                    middleText: 'Delete this investment?',
                    textConfirm: 'Delete',
                    textCancel: 'Cancel',
                    confirmTextColor: Theme.of(context).colorScheme.onError,
                    onConfirm: () { c.deleteInvestment(inv.id!); Get.back(); },
                  ),
                ),
              )),
            ],
          ),
        );
      }),
    );
  }

  IconData _typeIcon(String type) {
    switch (type.toLowerCase()) {
      case 'mutual funds': return Icons.account_balance;
      case 'stocks': return Icons.trending_up;
      case 'sip': return Icons.repeat;
      case 'fixed deposit': return Icons.savings;
      case 'ppf': return Icons.shield;
      case 'epf': return Icons.work;
      case 'nps': return Icons.account_balance_wallet;
      case 'crypto': return Icons.currency_bitcoin;
      default: return Icons.show_chart;
    }
  }
}

class _PieChart extends StatelessWidget {
  final Map<String, double> allocation;
  final double total;
  const _PieChart({required this.allocation, required this.total});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 140,
      child: CustomPaint(
        size: const Size(140, 140),
        painter: _PiePainter(allocation: allocation, total: total, bgColor: Theme.of(context).colorScheme.surface),
      ),
    );
  }
}

class _PiePainter extends CustomPainter {
  final Map<String, double> allocation;
  final double total;
  final Color bgColor;
  _PiePainter({required this.allocation, required this.total, required this.bgColor});

  static const _colors = [
    Color(0xFF4F46E5), Color(0xFF059669), Color(0xFFD97706),
    Color(0xFFDC2626), Color(0xFF7C3AED), Color(0xFF0891B2),
    Color(0xFFDB2777), Color(0xFF65A30D),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (total <= 0) return;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) / 2;
    final circleRect = Rect.fromCircle(center: center, radius: radius);

    double startAngle = -pi / 2;
    final entries = allocation.entries.toList();

    for (int i = 0; i < entries.length; i++) {
      final sweepAngle = (entries[i].value / total) * 2 * pi;
      final paint = Paint()
        ..color = _colors[i % _colors.length]
        ..style = PaintingStyle.fill;
      canvas.drawArc(circleRect, startAngle, sweepAngle, true, paint);
      startAngle += sweepAngle;
    }

    canvas.drawCircle(center, radius * 0.55, Paint()..color = bgColor);
  }

  @override
  bool shouldRepaint(_PiePainter old) => old.total != total || old.allocation != allocation;
}

class _LegendRow extends StatelessWidget {
  final Color color;
  final String label;
  final double amount;
  final double total;
  const _LegendRow({required this.color, required this.label, required this.amount, required this.total});

  @override
  Widget build(BuildContext context) {
    final pct = total > 0 ? (amount / total) * 100 : 0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 8),
          Expanded(child: Text(label, style: Theme.of(context).textTheme.bodyMedium)),
          Text('${pct.toStringAsFixed(1)}%', style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(width: 8),
          Text(Formatters.currency(amount), style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
