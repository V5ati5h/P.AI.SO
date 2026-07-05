import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:local_auth/local_auth.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pai_so/core/models/user_settings_model.dart';
import 'package:pai_so/core/services/database_service.dart';

class AuthController extends GetxController {
  final DatabaseService _db = Get.find<DatabaseService>();
  final FlutterSecureStorage _secure = const FlutterSecureStorage();
  final LocalAuthentication _auth = LocalAuthentication();

  static const _pinKey = 'paiso_pin';

  RxBool isBiometricAvailable = false.obs;
  RxBool isBiometricEnabled = false.obs;
  RxBool isLoading = false.obs;
  RxBool isCheckingAuth = true.obs;

  @override
  void onInit() {
    ensureBiometricsReady();
    super.onInit();
  }

  Future<void> ensureBiometricsReady() async {
    try {
      isBiometricAvailable.value =
          await _auth.canCheckBiometrics || await _auth.isDeviceSupported();
    } catch (_) {
      isBiometricAvailable.value = false;
    }
  }

  Future<bool> authenticateBiometric() async {
    try {
      return await _auth.authenticate(
        localizedReason: 'Authenticate to access P.AI.SO',
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
          useErrorDialogs: true,
        ),
      );
    } catch (_) {
      return false;
    }
  }

  Future<void> checkAuth() async {
    isCheckingAuth.value = true;
    try {
      final settings = await _db.getSettings();
      if (settings == null || !settings.onboardingComplete) {
        isCheckingAuth.value = false;
        return;
      }
      if (settings.biometricEnabled) {
        final authed = await authenticateBiometric();
        if (authed) {
          Get.offAllNamed('/home');
          isCheckingAuth.value = false;
          return;
        }
      }
      final storedPin = await _readPin();
      if (storedPin != null) {
        Get.offAllNamed('/pin-lock');
      } else {
        Get.offAllNamed('/home');
      }
    } finally {
      isCheckingAuth.value = false;
    }
  }

  Future<String?> _readPin() async {
    try {
      final secure = await _secure.read(key: _pinKey);
      if (secure != null) return secure;
    } catch (_) {}
    try {
      final s = await _db.getSettings();
      if (s?.pin != null && s!.pin!.isNotEmpty) return s.pin;
    } catch (_) {}
    return null;
  }

  Future<bool> hasPin() async {
    return (await _readPin()) != null;
  }

  Future<void> setPin(String pin) async {
    try {
      await _secure.write(key: _pinKey, value: pin);
    } catch (_) {}
    try {
      var s = await _db.getSettings();
      if (s != null) {
        s.pin = pin;
        await _db.saveSettings(s);
      }
    } catch (_) {}
  }

  Future<bool> verifyPin(String pin) async {
    final stored = await _readPin();
    return stored == pin;
  }

  Future<UserSettingsModel?> getExistingSettings() => _db.getSettings();

  Future<bool> requestSmsPermission() async {
    final status = await Permission.sms.request();
    return status.isGranted;
  }

  Future<bool> requestNotificationPermission() async {
    final status = await Permission.notification.request();
    return status.isGranted;
  }

  Future<void> completeSetup({
    String? name,
    String? currency,
    double? monthlyIncome,
    int? salaryDay,
    double? monthlyBudget,
    bool? smsSyncEnabled,
    bool? biometricEnabled,
    bool? notificationsEnabled,
  }) async {
    isLoading.value = true;
    try {
      final existingPin = await _readPin();
      var s = await _db.getSettings();
      if (s == null) {
        s = UserSettingsModel(
          name: name ?? '',
          currency: currency ?? 'INR',
          monthlyIncome: monthlyIncome ?? 0,
          salaryDay: salaryDay ?? 1,
          monthlyBudget: monthlyBudget ?? 0,
          smsSyncEnabled: smsSyncEnabled ?? false,
          biometricEnabled: biometricEnabled ?? false,
          notificationsEnabled: notificationsEnabled ?? true,
          onboardingComplete: true,
          pin: existingPin,
        );
      } else {
        if (name != null) s.name = name;
        if (currency != null) s.currency = currency;
        if (monthlyIncome != null) s.monthlyIncome = monthlyIncome;
        if (salaryDay != null) s.salaryDay = salaryDay;
        if (monthlyBudget != null) s.monthlyBudget = monthlyBudget;
        if (smsSyncEnabled != null) s.smsSyncEnabled = smsSyncEnabled;
        if (biometricEnabled != null) s.biometricEnabled = biometricEnabled;
        if (notificationsEnabled != null) s.notificationsEnabled = notificationsEnabled;
        s.onboardingComplete = true;
      }
      await _db.saveSettings(s);
      Get.offAllNamed('/home');
    } finally {
      isLoading.value = false;
    }
  }

  void toggleBiometric(bool value) {
    isBiometricEnabled.value = value;
  }
}
