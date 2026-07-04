import 'package:get/get.dart';
import '../core/services/database_service.dart';
import '../core/services/groq_service.dart';
import '../core/services/notification_service.dart';
import '../core/services/sms_service.dart';
import '../features/dashboard/presentation/controllers/dashboard_controller.dart';
import '../features/transactions/presentation/controllers/transaction_controller.dart';
import '../features/analytics/presentation/controllers/analytics_controller.dart';
import '../features/ai_assistant/presentation/controllers/ai_controller.dart';
import '../features/profile/presentation/controllers/profile_controller.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(DatabaseService(), permanent: true);
    Get.put(GroqService(), permanent: true);
    Get.put(NotificationService(), permanent: true);
    Get.put(SmsService(), permanent: true);
    Get.lazyPut(() => DashboardController());
    Get.lazyPut(() => TransactionController());
    Get.lazyPut(() => AnalyticsController());
    Get.lazyPut(() => AIController());
    Get.lazyPut(() => ProfileController());
  }
}
