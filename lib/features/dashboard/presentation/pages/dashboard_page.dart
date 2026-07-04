import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pai_so/core/utils/formatters.dart';
import 'package:pai_so/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:pai_so/features/dashboard/presentation/widgets/financial_summary_card.dart';
import 'package:pai_so/features/dashboard/presentation/widgets/health_score_widget.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late final DashboardController _ctrl = Get.find();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        title: const Text('P.AI.SO'),
      ),
      body: Obx(() => RefreshIndicator(
            onRefresh: _ctrl.loadDashboard,
            child: _ctrl.isLoading.value
                ? const Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FinancialSummaryCard(
                          balance: _ctrl.balance.value,
                          income: _ctrl.monthlyIncome.value,
                          expenses: _ctrl.monthlyExpenses.value,
                          savings: _ctrl.savings.value,
                          investments: _ctrl.totalInvested.value,
                        ),
                        const SizedBox(height: 16),
                        HealthScoreWidget(score: _ctrl.healthScore.value),
                        const SizedBox(height: 16),
                        Text('Upcoming Bills', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 8),
                        if (_ctrl.upcomingBills.isEmpty)
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Center(
                                child: Text('No upcoming bills', style: theme.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
                              ),
                            ),
                          )
                        else
                          ..._ctrl.upcomingBills.map((bill) => Card(
                                child: ListTile(
                                  leading: CircleAvatar(child: Icon(Icons.receipt_outlined, color: cs.primary)),
                                  title: Text(bill.name, style: const TextStyle(fontWeight: FontWeight.w500)),
                                  subtitle: Text(Formatters.date(bill.dueDate)),
                                  trailing: Text(Formatters.currency(bill.amount),
                                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600, color: cs.error)),
                                ),
                              )),
                        const SizedBox(height: 16),
                        Text('Recent Transactions', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 8),
                        if (_ctrl.recentTransactions.isEmpty)
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Center(
                                child: Text('No transactions yet', style: theme.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
                              ),
                            ),
                          )
                        else
                          ..._ctrl.recentTransactions.map((tx) => Card(
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: _txColor(tx.type, cs).withValues(alpha: 0.15),
                                    child: Icon(_txIcon(tx.type), color: _txColor(tx.type, cs), size: 20),
                                  ),
                                  title: Text(tx.merchant ?? tx.category, style: const TextStyle(fontWeight: FontWeight.w500)),
                                  subtitle: Text(Formatters.date(tx.date)),
                                  trailing: Text(
                                    '${_txSign(tx.type)}${Formatters.currency(tx.amount)}',
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: _txColor(tx.type, cs),
                                    ),
                                  ),
                                ),
                              )),
                      ],
                    ),
                  ),
          )),
    );
  }

  Color _txColor(String type, ColorScheme cs) {
    if (type == 'debit' || type == 'emi') return cs.error;
    if (type == 'credit' || type == 'salary' || type == 'refund') return cs.primary;
    return cs.primary;
  }

  IconData _txIcon(String type) {
    switch (type) {
      case 'debit': return Icons.shopping_bag_outlined;
      case 'credit': return Icons.account_balance_wallet_outlined;
      case 'salary': return Icons.work_outline;
      case 'refund': return Icons.refresh;
      case 'investment': return Icons.trending_up;
      case 'emi': return Icons.credit_card;
      default: return Icons.receipt_outlined;
    }
  }

  String _txSign(String type) => (type == 'debit' || type == 'emi') ? '-' : '+';
}
