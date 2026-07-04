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
    return Scaffold(
      appBar: AppBar(title: const Text('Reminders')),
      body: Obx(() {
        if (controller.reminders.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.notifications_off, size: 64, color: Theme.of(context).colorScheme.outline),
                const SizedBox(height: 16),
                Text('No reminders yet', style: Theme.of(context).textTheme.titleMedium),
                Text('Tap + to add one', style: Theme.of(context).textTheme.bodySmall),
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
    if (items.isEmpty) {
      return Center(
        child: Text('No reminders here', style: Theme.of(context).textTheme.bodyMedium),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: items.length,
      itemBuilder: (_, i) {
        final r = items[i];
        return Card(
          child: ListTile(
            title: Text(r.name, style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${Formatters.currency(r.amount)} - Due: ${Formatters.date(r.dueDate)}'),
                Chip(label: Text(r.category, style: const TextStyle(fontSize: 11))),
              ],
            ),
            trailing: r.isPaid
                ? Icon(Icons.check_circle, color: Theme.of(context).colorScheme.primary)
                : ElevatedButton(
                    onPressed: () => controller.markAsPaid(r.id!),
                    child: const Text('Paid'),
                  ),
            isThreeLine: true,
          ),
        );
      },
    );
  }
}
