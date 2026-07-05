import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'bindings/initial_binding.dart';
import 'core/services/database_service.dart';
import 'core/services/groq_service.dart';
import 'core/services/notification_service.dart';
import 'core/theme/app_theme.dart';
import 'routes/app_pages.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  InitialBinding().dependencies();

  // Load user settings to initialize theme mode and API key
  final db = Get.find<DatabaseService>();
  final settings = await db.getSettings();
  final themeMode = settings?.themeMode == 'dark'
      ? ThemeMode.dark
      : (settings?.themeMode == 'light' ? ThemeMode.light : ThemeMode.system);

  final groq = Get.find<GroqService>();
  if (settings?.groqApiKey != null && settings!.groqApiKey!.isNotEmpty) {
    groq.setApiKey(settings.groqApiKey!);
  }
  if (settings?.groqModel != null && settings!.groqModel!.isNotEmpty) {
    groq.model = settings.groqModel!;
  }

  final notif = Get.find<NotificationService>();
  await notif.init();
  runApp(PaiSoApp(initialThemeMode: themeMode));
}

class PaiSoApp extends StatelessWidget {
  final ThemeMode initialThemeMode;

  const PaiSoApp({super.key, required this.initialThemeMode});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'P.AI.SO',
      debugShowCheckedModeBanner: false,
      initialRoute: AppPages.initial,
      getPages: AppPages.routes,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: initialThemeMode,
    );
  }
}
