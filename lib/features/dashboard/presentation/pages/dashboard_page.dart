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
import 'package:pai_so/features/transactions/presentation/pages/add_transaction_page.dart';
import 'package:pai_so/features/transactions/presentation/pages/transaction_list_page.dart';
import 'package:pai_so/features/reminders/presentation/pages/add_reminder_page.dart';
import 'package:pai_so/features/reminders/presentation/pages/reminder_page.dart';
import 'package:pai_so/features/reminders/presentation/controllers/reminder_controller.dart';
import 'package:pai_so/features/dashboard/presentation/controllers/home_controller.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late final DashboardController _ctrl = Get.find();
  late final AnalyticsController _analyticsCtrl = Get.find();
  int _activeTabIndex = 0;
  int _dashboardView = 0; // 0 = Overview, 1 = Analytics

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
                        Center(
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: cs.surfaceContainerHigh,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _viewToggleButton(0, 'Overview', Icons.space_dashboard_rounded),
                                _viewToggleButton(1, 'Analytics', Icons.analytics_rounded),
                              ],
                            ),
                          ),
                        ),
                        if (_dashboardView == 0) ...[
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
                          Card(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Row(
                                          children: [
                                            _tabButton(0, 'Recent Activity', Icons.swap_horiz_rounded),
                                            const SizedBox(width: 8),
                                            _tabButton(1, 'Upcoming Bills', Icons.receipt_outlined),
                                          ],
                                        ),
                                      ),
                                      IconButton.filledTonal(
                                        icon: const Icon(Icons.add_rounded, size: 20),
                                        onPressed: _onAddPressed,
                                        tooltip: _activeTabIndex == 0 ? 'Add Transaction' : 'Add Upcoming Bill',
                                        style: IconButton.styleFrom(
                                          padding: const EdgeInsets.all(8),
                                          minimumSize: const Size(36, 36),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Divider(height: 1),
                                _activeTabIndex == 0 ? _buildActivityTab(cs, theme) : _buildUpcomingTab(cs, theme),
                                _buildFooter(theme, cs),
                              ],
                            ),
                          ),
                        ] else ...[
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

  Widget _tabButton(int index, String label, IconData icon) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isSelected = _activeTabIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _activeTabIndex = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? cs.primaryContainer : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: isSelected ? cs.onPrimaryContainer : cs.onSurfaceVariant),
            const SizedBox(width: 6),
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? cs.onPrimaryContainer : cs.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onAddPressed() {
    if (_activeTabIndex == 0) {
      Get.to(() => const AddTransactionPage())?.then((_) => _ctrl.loadDashboard());
    } else {
      Get.to(() => const AddReminderPage())?.then((_) => _ctrl.loadDashboard());
    }
  }

  Widget _buildActivityTab(ColorScheme cs, ThemeData theme) {
    final txs = _ctrl.recentTransactions;
    if (txs.isEmpty) {
      return _emptyState('No transactions yet');
    }
    return Column(
      children: txs.take(5).map((tx) => ListTile(
        leading: CircleAvatar(
          backgroundColor: _txColor(tx.type, cs).withValues(alpha: 0.12),
          child: Icon(_txIcon(tx.type), color: _txColor(tx.type, cs), size: 18),
        ),
        title: Text(
          tx.merchant ?? tx.category,
          style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          Formatters.date(tx.date),
          style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
        ),
        trailing: Text(
          '${_txSign(tx.type)}${Formatters.currency(tx.amount)}',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: _txColor(tx.type, cs),
            fontSize: 14,
          ),
        ),
        onTap: () => Get.to(() => AddTransactionPage(transaction: tx))?.then((_) => _ctrl.loadDashboard()),
      )).toList(),
    );
  }

  Widget _buildUpcomingTab(ColorScheme cs, ThemeData theme) {
    final bills = _ctrl.upcomingBills;
    if (bills.isEmpty) {
      return _emptyState('No upcoming bills');
    }
    return Column(
      children: bills.take(5).map((bill) => ListTile(
        leading: CircleAvatar(
          backgroundColor: cs.error.withValues(alpha: 0.12),
          child: Icon(Icons.receipt_outlined, color: cs.error, size: 18),
        ),
        title: Text(
          bill.name,
          style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          'Due: ${Formatters.date(bill.dueDate)}',
          style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              Formatters.currency(bill.amount),
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: cs.error,
                fontSize: 14,
              ),
            ),
            const SizedBox(width: 4),
            IconButton(
              icon: Icon(Icons.check_circle_outline_rounded, color: cs.primary, size: 20),
              onPressed: () async {
                final reminderCtrl = Get.find<ReminderController>();
                await reminderCtrl.markAsPaid(bill.id!);
                await _ctrl.loadDashboard();
                Get.snackbar(
                  'Bill Paid',
                  '${bill.name} marked as paid.',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: cs.primaryContainer,
                  colorText: cs.onPrimaryContainer,
                  margin: const EdgeInsets.all(16),
                );
              },
              tooltip: 'Mark as Paid',
              visualDensity: VisualDensity.compact,
            ),
          ],
        ),
      )).toList(),
    );
  }

  Widget _emptyState(String text) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.info_outline_rounded,
              size: 32,
              color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 10),
            Text(
              text,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter(ThemeData theme, ColorScheme cs) {
    return Column(
      children: [
        const Divider(height: 1),
        InkWell(
          onTap: () {
            if (_activeTabIndex == 0) {
              try {
                Get.find<HomeController>().goTo(1);
              } catch (_) {
                Get.to(() => const TransactionListPage());
              }
            } else {
              Get.to(() => const ReminderPage())?.then((_) => _ctrl.loadDashboard());
            }
          },
          borderRadius: const BorderRadius.vertical(bottom: Radius.circular(14)),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _activeTabIndex == 0 ? 'View All Transactions' : 'View All Reminders',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: cs.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(Icons.arrow_forward_rounded, size: 16, color: cs.primary),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _viewToggleButton(int value, String label, IconData icon) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isSelected = _dashboardView == value;
    return GestureDetector(
      onTap: () => setState(() => _dashboardView = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? cs.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: isSelected ? cs.onPrimary : cs.onSurfaceVariant),
            const SizedBox(width: 8),
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? cs.onPrimary : cs.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
