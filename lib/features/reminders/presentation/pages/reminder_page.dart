import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pai_so/core/models/reminder_model.dart';
import 'package:pai_so/core/utils/formatters.dart';
import '../controllers/reminder_controller.dart';
import 'add_reminder_page.dart';

class ReminderPage extends GetView<ReminderController> {
  const ReminderPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Reminders')),
      body: Obx(() {
        if (controller.reminders.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: cs.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.notifications_off_outlined, size: 64, color: cs.primary),
                ),
                const SizedBox(height: 24),
                Text('No reminders yet', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('Tap + to add a reminder', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
              ],
            ),
          );
        }
        return DefaultTabController(
          length: 2,
          child: Column(
            children: [
              TabBar(
                tabs: [
                  Tab(text: 'Upcoming (${controller.unpaidReminders.length})'),
                  Tab(text: 'All (${controller.reminders.length})'),
                ],
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    _buildList(context, controller.unpaidReminders),
                    _buildList(context, controller.reminders),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Get.to(() => const AddReminderPage())?.then((_) => controller.loadReminders()),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildList(BuildContext context, List<ReminderModel> items) {
    final cs = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle_outline_rounded, size: 48, color: cs.outline),
            const SizedBox(height: 12),
            Text('All caught up!', style: theme.textTheme.titleMedium?.copyWith(color: cs.onSurfaceVariant)),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: items.length,
      itemBuilder: (_, i) {
        final r = items[i];
        final iconData = _categoryIcon(r.category);
        final categoryColor = _categoryColor(r.category, cs);

        return Dismissible(
          key: Key('reminder_${r.id}'),
          direction: DismissDirection.endToStart,
          background: Container(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: cs.errorContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            child: Icon(Icons.delete_sweep_rounded, color: cs.onErrorContainer),
          ),
          onDismissed: (_) {
            controller.deleteReminder(r.id!);
            Get.snackbar(
              'Reminder Deleted',
              '${r.name} has been deleted.',
              snackPosition: SnackPosition.BOTTOM,
            );
          },
          child: Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              leading: CircleAvatar(
                backgroundColor: categoryColor.withValues(alpha: 0.12),
                child: Icon(iconData, color: categoryColor, size: 20),
              ),
              title: Text(
                r.name,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Icon(Icons.calendar_today_rounded, size: 12, color: cs.onSurfaceVariant.withValues(alpha: 0.6)),
                      const SizedBox(width: 4),
                      Text(
                        Formatters.date(r.dueDate),
                        style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: categoryColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          r.category,
                          style: TextStyle(
                            fontSize: 10,
                            color: categoryColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (r.notes != null && r.notes!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      r.notes!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant.withValues(alpha: 0.7),
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ],
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    Formatters.currency(r.amount),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: r.isPaid ? cs.primary : cs.error,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (r.isPaid)
                    Icon(Icons.check_circle_rounded, color: cs.primary, size: 22)
                  else
                    IconButton.filledTonal(
                      icon: const Icon(Icons.check_circle_outline_rounded, size: 18),
                      onPressed: () {
                        controller.markAsPaid(r.id!);
                        Get.snackbar(
                          'Bill Paid',
                          '${r.name} marked as paid.',
                          snackPosition: SnackPosition.BOTTOM,
                          backgroundColor: cs.primaryContainer,
                          colorText: cs.onPrimaryContainer,
                        );
                      },
                      tooltip: 'Mark as Paid',
                      style: IconButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(32, 32),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  IconData _categoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'credit card':
        return Icons.credit_card_rounded;
      case 'utility':
        return Icons.bolt_rounded;
      case 'rent':
        return Icons.home_rounded;
      case 'subscription':
        return Icons.subscriptions_rounded;
      case 'loan':
        return Icons.monetization_on_rounded;
      default:
        return Icons.receipt_long_rounded;
    }
  }

  Color _categoryColor(String category, ColorScheme cs) {
    switch (category.toLowerCase()) {
      case 'credit card':
        return Colors.blue;
      case 'utility':
        return Colors.orange;
      case 'rent':
        return Colors.purple;
      case 'subscription':
        return Colors.red;
      case 'loan':
        return Colors.teal;
      default:
        return cs.primary;
    }
  }
}
