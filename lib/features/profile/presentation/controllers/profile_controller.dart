import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pai_so/core/models/user_settings_model.dart';
import 'package:pai_so/core/services/database_service.dart';
import 'package:pai_so/core/services/groq_service.dart';
import 'package:pai_so/features/auth/presentation/controllers/auth_controller.dart';
import 'package:pai_so/features/sms_reader/presentation/controllers/sms_controller.dart';

class ProfileController extends GetxController {
  final DatabaseService _db = Get.find();

  final settings = Rx<UserSettingsModel?>(null);

  @override
  void onInit() {
    loadSettings();
    super.onInit();
  }

  Future<void> loadSettings() async {
    settings.value = await _db.getSettings();
    if (settings.value == null) {
      settings.value = UserSettingsModel();
    }
  }

  Future<void> updateProfile({String? name, String? currency, double? monthlyIncome, int? salaryDay, double? monthlyBudget}) async {
    final s = settings.value;
    if (s == null) return;
    if (name != null) s.name = name;
    if (currency != null) s.currency = currency;
    if (monthlyIncome != null) s.monthlyIncome = monthlyIncome;
    if (salaryDay != null) s.salaryDay = salaryDay;
    if (monthlyBudget != null) s.monthlyBudget = monthlyBudget;
    await _db.saveSettings(s);
    settings.refresh();
  }

  Future<void> updateTheme(String mode) async {
    final s = settings.value;
    if (s == null) return;
    s.themeMode = mode;
    await _db.saveSettings(s);
    Get.changeThemeMode(mode == 'dark' ? ThemeMode.dark : ThemeMode.light);
    settings.refresh();
  }

  Future<void> toggleBiometric() async {
    final s = settings.value;
    if (s == null) return;
    final authCtrl = Get.find<AuthController>();
    if (s.biometricEnabled) {
      s.biometricEnabled = false;
      await _db.saveSettings(s);
      settings.refresh();
    } else {
      if (!authCtrl.isBiometricAvailable.value) {
        Get.snackbar('Not Available', 'Biometric authentication is not available on this device.');
        return;
      }
      final authed = await authCtrl.authenticateBiometric();
      if (authed) {
        s.biometricEnabled = true;
        await _db.saveSettings(s);
        settings.refresh();
      } else {
        Get.snackbar('Biometric', 'Authentication failed. Try again.');
      }
    }
  }

  Future<void> toggleNotifications() async {
    final s = settings.value;
    if (s == null) return;
    s.notificationsEnabled = !s.notificationsEnabled;
    await _db.saveSettings(s);
    settings.refresh();
  }

  Future<void> saveGroqApiKey(String key) async {
    final s = settings.value;
    if (s == null) return;
    s.groqApiKey = key;
    await _db.saveSettings(s);
    settings.refresh();
    Get.find<GroqService>().setApiKey(key);
  }

  Future<void> toggleSmsSync() async {
    final s = settings.value;
    if (s == null) return;
    s.smsSyncEnabled = !s.smsSyncEnabled;
    await _db.saveSettings(s);
    settings.refresh();
    try {
      final smsCtrl = Get.find<SmsController>();
      if (s.smsSyncEnabled) {
        smsCtrl.autoSync.value = true;
        smsCtrl.checkPermission();
      } else {
        smsCtrl.autoSync.value = false;
      }
    } catch (_) {}
  }

  void logout() {
    Get.offAllNamed('/onboarding');
  }
}
