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
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [cs.primaryContainer, cs.surfaceContainerHighest]
              : [cs.primary, Color.lerp(cs.primary, cs.secondary, 0.3) ?? cs.primary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: (isDark ? Colors.black : cs.primary).withValues(alpha: 0.15),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total Balance',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: isDark ? cs.onPrimaryContainer.withValues(alpha: 0.8) : Colors.white.withValues(alpha: 0.8),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Icon(
                  Icons.account_balance_wallet_rounded,
                  color: isDark ? cs.onPrimaryContainer.withValues(alpha: 0.6) : Colors.white.withValues(alpha: 0.6),
                  size: 22,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              Formatters.currency(balance),
              style: theme.textTheme.headlineLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: isDark ? cs.onPrimaryContainer : Colors.white,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                _miniStat(context, 'Income', Formatters.currency(income), const Color(0xFF22C55E), isDark),
                const SizedBox(width: 8),
                _miniStat(context, 'Expenses', Formatters.currency(expenses), const Color(0xFFEF4444), isDark),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _miniStat(context, 'Savings', Formatters.currency(savings), const Color(0xFF3B82F6), isDark),
                const SizedBox(width: 8),
                _miniStat(context, 'Invested', Formatters.currency(investments), const Color(0xFFF59E0B), isDark),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _miniStat(BuildContext context, String label, String value, Color statusColor, bool isDark) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final textColor = isDark ? cs.onPrimaryContainer : Colors.white;

    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withValues(alpha: 0.04)
              : Colors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.08)
                : Colors.white.withValues(alpha: 0.15),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 4,
              height: 24,
              decoration: BoxDecoration(
                color: statusColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: textColor.withValues(alpha: 0.7),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
