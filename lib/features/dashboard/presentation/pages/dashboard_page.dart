import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pai_so/core/utils/formatters.dart';
import 'package:pai_so/features/analytics/presentation/controllers/analytics_controller.dart';
import 'package:pai_so/features/analytics/presentation/widgets/expense_pie_chart.dart';
import 'package:pai_so/features/analytics/presentation/widgets/monthly_bar_chart.dart';
import 'package:pai_so/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:pai_so/features/dashboard/presentation/widgets/financial_summary_card.dart';
import 'package:pai_so/features/dashboard/presentation/widgets/health_score_widget.dart';
import 'package:pai_so/features/profile/presentation/pages/profile_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late final DashboardController _ctrl = Get.find();
  late final AnalyticsController _analyticsCtrl = Get.find();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        title: const Text('P.AI.SO'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () => Get.to(() => const ProfilePage()),
          ),
        ],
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
                        const SizedBox(height: 20),
                        _sectionHeader(theme, 'Upcoming Bills', Icons.receipt_outlined),
                        const SizedBox(height: 10),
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
                          Card(
                            child: Column(
                              children: _ctrl.upcomingBills.map((bill) => ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: cs.error.withValues(alpha: 0.1),
                                  child: Icon(Icons.receipt_outlined, color: cs.error, size: 20),
                                ),
                                title: Text(bill.name, style: const TextStyle(fontWeight: FontWeight.w500)),
                                subtitle: Text(Formatters.date(bill.dueDate)),
                                trailing: Text(Formatters.currency(bill.amount),
                                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600, color: cs.error)),
                              )).toList(),
                            ),
                          ),
                        const SizedBox(height: 20),
                        _sectionHeader(theme, 'Recent Transactions', Icons.swap_horiz_rounded),
                        const SizedBox(height: 10),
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
                          Card(
                            child: Column(
                              children: _ctrl.recentTransactions.map((tx) => ListTile(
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
                              )).toList(),
                            ),
                          ),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _sectionHeader(theme, 'Analytics', Icons.analytics_outlined),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Center(
                          child: Card(
                            color: cs.surfaceContainerHigh,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.chevron_left),
                                    onPressed: () {
                                      final m = _analyticsCtrl.selectedMonth.value;
                                      final y = _analyticsCtrl.selectedYear.value;
                                      if (m > 1) {
                                        _analyticsCtrl.setMonth(m - 1);
                                      } else {
                                        _analyticsCtrl.setMonth(12);
                                        _analyticsCtrl.setYear(y - 1);
                                      }
                                    },
                                  ),
                                  Obx(() => Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 12),
                                    child: Text(
                                      '${_monthName(_analyticsCtrl.selectedMonth.value)} ${_analyticsCtrl.selectedYear.value}',
                                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                                    ),
                                  )),
                                  IconButton(
                                    icon: const Icon(Icons.chevron_right),
                                    onPressed: () {
                                      final m = _analyticsCtrl.selectedMonth.value;
                                      final y = _analyticsCtrl.selectedYear.value;
                                      if (m < 12) {
                                        _analyticsCtrl.setMonth(m + 1);
                                      } else {
                                        _analyticsCtrl.setMonth(1);
                                        _analyticsCtrl.setYear(y + 1);
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        _subHeader(theme, 'Expense Breakdown', cs),
                        const SizedBox(height: 8),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: SizedBox(height: 220, child: ExpensePieChart()),
                          ),
                        ),
                        const SizedBox(height: 16),
                        _subHeader(theme, 'Monthly Spending', cs),
                        const SizedBox(height: 8),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: SizedBox(height: 220, child: MonthlyBarChart()),
                          ),
                        ),
                        const SizedBox(height: 16),
                        _subHeader(theme, 'Income vs Expense', cs),
                        const SizedBox(height: 8),
                        FutureBuilder<Map<String, double>>(
                          future: _analyticsCtrl.getIncomeVsExpense(),
                          builder: (_, snap) {
                            if (!snap.hasData) {
                              return const Card(child: Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator())));
                            }
                            final d = snap.data!;
                            final income = d['income'] ?? 0;
                            final expense = d['expense'] ?? 0;
                            final ratio = income > 0 ? (expense / income).clamp(0.0, 1.0) : 0.0;
                            return Card(
                              child: Padding(
                                padding: const EdgeInsets.all(20),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(child: _statTile('Income', income, cs.primary, Icons.trending_up)),
                                        const SizedBox(width: 12),
                                        Expanded(child: _statTile('Expense', expense, cs.error, Icons.trending_down)),
                                      ],
                                    ),
                                    const SizedBox(height: 20),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: LinearProgressIndicator(
                                        value: ratio,
                                        backgroundColor: cs.surfaceContainerHighest,
                                        color: cs.error,
                                        minHeight: 8,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text('${(ratio * 100).toStringAsFixed(0)}% of income spent',
                                        style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
          )),
    );
  }

  Widget _sectionHeader(ThemeData theme, String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 18, color: theme.colorScheme.primary),
        const SizedBox(width: 8),
        Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _subHeader(ThemeData theme, String title, ColorScheme cs) {
    return Text(title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600, color: cs.onSurfaceVariant));
  }

  Widget _statTile(String label, double amount, Color color, IconData icon) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.15), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: Theme.of(context).textTheme.labelMedium?.copyWith(color: cs.onSurfaceVariant)),
              Icon(icon, color: color, size: 20),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            Formatters.currency(amount),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  String _monthName(int m) => ['', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'][m];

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
