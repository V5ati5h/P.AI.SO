import 'package:get/get.dart';
import '../core/services/database_service.dart';
import '../core/services/groq_service.dart';
import '../core/services/notification_service.dart';
import '../core/services/sms_service.dart';
import '../features/auth/presentation/controllers/auth_controller.dart';
import '../features/dashboard/presentation/controllers/dashboard_controller.dart';
import '../features/transactions/presentation/controllers/transaction_controller.dart';
import '../features/analytics/presentation/controllers/analytics_controller.dart';
import '../features/ai_assistant/presentation/controllers/ai_controller.dart';
import '../features/profile/presentation/controllers/profile_controller.dart';
import '../features/sms_reader/presentation/controllers/sms_controller.dart';
import '../features/reminders/presentation/controllers/reminder_controller.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(DatabaseService(), permanent: true);
    Get.put(GroqService(), permanent: true);
    Get.put(NotificationService(), permanent: true);
    Get.put(SmsService(), permanent: true);
    Get.put(AuthController(), permanent: true);
    Get.put(DashboardController(), permanent: true);
    Get.put(TransactionController(), permanent: true);
    Get.put(AnalyticsController(), permanent: true);
    Get.put(AIController(), permanent: true);
    Get.put(ProfileController(), permanent: true);
    Get.put(SmsController(), permanent: true);
    Get.put(ReminderController(), permanent: true);
  }
}
