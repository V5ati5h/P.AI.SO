import 'package:get/get.dart';
import 'package:pai_so/core/models/reminder_model.dart';
import 'package:pai_so/core/services/database_service.dart';
import 'package:pai_so/core/services/notification_service.dart';

class ReminderController extends GetxController {
  final DatabaseService _db = Get.find();
  final NotificationService _notif = Get.find();

  final reminders = <ReminderModel>[].obs;
  final upcomingReminders = <ReminderModel>[].obs;

  List<ReminderModel> get paidReminders => reminders.where((r) => r.isPaid).toList();
  List<ReminderModel> get unpaidReminders => reminders.where((r) => !r.isPaid).toList();

  @override
  void onInit() {
    loadReminders();
    super.onInit();
  }

  Future<void> loadReminders() async {
    reminders.value = await _db.getReminders();
    upcomingReminders.value = await _db.getUpcomingReminders();
  }

  Future<void> addReminder(ReminderModel reminder) async {
    await _db.saveReminder(reminder);
    await loadReminders();
    if (reminder.notificationsEnabled) {
      final dayBefore = reminder.dueDate.subtract(const Duration(days: 1));
      _notif.scheduleReminder(reminder.id!, 'Reminder: ${reminder.name}', 'Due tomorrow: ${reminder.name} - ${reminder.amount}', dayBefore);
    }
  }

  Future<void> deleteReminder(int id) async {
    await _db.deleteReminder(id);
    await loadReminders();
  }

  Future<void> markAsPaid(int id) async {
    await _db.markReminderPaid(id);
    await loadReminders();
  }

  Future<void> scheduleNotifications() async {
    for (final r in reminders.where((r) => !r.isPaid && r.notificationsEnabled)) {
      final dayBefore = r.dueDate.subtract(const Duration(days: 1));
      if (dayBefore.isAfter(DateTime.now())) {
        _notif.scheduleReminder(r.id!, 'Reminder: ${r.name}', 'Due tomorrow: ${r.name}', dayBefore);
      }
    }
  }
}
