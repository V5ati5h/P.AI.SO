import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pai_so/core/models/transaction_model.dart';
import 'package:pai_so/core/utils/formatters.dart';
import 'package:pai_so/features/transactions/presentation/controllers/transaction_controller.dart';

class TransactionTile extends StatelessWidget {
  final TransactionModel transaction;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const TransactionTile({
    super.key,
    required this.transaction,
    this.onTap,
    this.onDelete,
  });

  static const _categoryIcons = {
    'Food': Icons.restaurant,
    'Grocery': Icons.shopping_cart,
    'Rent': Icons.home,
    'Transport': Icons.directions_bus,
    'Shopping': Icons.shopping_bag,
    'Entertainment': Icons.movie,
    'Healthcare': Icons.medical_services,
    'Utilities': Icons.flash_on,
    'Travel': Icons.flight,
    'Education': Icons.school,
    'Investment': Icons.trending_up,
    'Salary': Icons.account_balance,
    'Miscellaneous': Icons.category,
  };

  static const _categoryColors = {
    'Food': Color(0xFFE53935),
    'Grocery': Color(0xFF8E24AA),
    'Rent': Color(0xFF1E88E5),
    'Transport': Color(0xFF43A047),
    'Shopping': Color(0xFFFB8C00),
    'Entertainment': Color(0xFF00ACC1),
    'Healthcare': Color(0xFFD81B60),
    'Utilities': Color(0xFF6D4C41),
    'Travel': Color(0xFF3949AB),
    'Education': Color(0xFF00897B),
    'Investment': Color(0xFF7CB342),
    'Salary': Color(0xFF2E7D32),
    'Miscellaneous': Color(0xFF757575),
  };

  bool get _isCreditType =>
      transaction.type == 'credit' ||
      transaction.type == 'salary' ||
      transaction.type == 'refund';

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final icon = _categoryIcons[transaction.category] ?? Icons.category;
    final color = _categoryColors[transaction.category] ?? Colors.grey;
    final ctrl = Get.find<TransactionController>();
    final isSelected = ctrl.selectedTransactions.contains(transaction.id);
    final amountColor = transaction.type == 'debit' || transaction.type == 'emi' ? cs.error : cs.primary;

    return Dismissible(
      key: ValueKey(transaction.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        color: Theme.of(context).colorScheme.error,
        child: Icon(Icons.delete, color: Theme.of(context).colorScheme.onError),
      ),
      confirmDismiss: (_) async {
        return await Get.defaultDialog<bool>(
          title: 'Delete',
          middleText: 'Delete this transaction?',
          textConfirm: 'Delete',
          textCancel: 'Cancel',
          confirmTextColor: Theme.of(context).colorScheme.onError,
        );
      },
      onDismissed: (_) => onDelete?.call(),
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          leading: CircleAvatar(
            backgroundColor: color.withValues(alpha: 0.12),
            child: Icon(icon, color: color, size: 20),
          ),
          title: Text(
            transaction.merchant ?? transaction.category,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 2),
              Row(
                children: [
                  Text(
                    Formatters.date(transaction.date),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                  if (transaction.merchant != null) ...[
                    const SizedBox(width: 6),
                    Container(
                      width: 3,
                      height: 3,
                      decoration: BoxDecoration(color: cs.onSurfaceVariant.withValues(alpha: 0.5), shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      transaction.category,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ],
                ],
              ),
              if (transaction.notes != null && transaction.notes!.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  transaction.notes!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: cs.onSurfaceVariant.withValues(alpha: 0.7),
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ],
          ),
          trailing: Text(
            '${_isCreditType ? '+' : '-'}${Formatters.currency(transaction.amount)}',
            style: TextStyle(
              color: amountColor,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          selected: isSelected,
          selectedTileColor: Theme.of(context).colorScheme.primaryContainer,
          onTap: () {
            if (ctrl.isMultiSelectMode.value) {
              ctrl.toggleSelect(transaction.id!);
            } else {
              onTap?.call();
            }
          },
          onLongPress: () => ctrl.toggleSelect(transaction.id!),
        ),
      ),
    );
  }
}
