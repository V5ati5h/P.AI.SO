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

  @override
  void onInit() {
    super.onInit();
    _checkBiometrics();
  }

  Future<void> _checkBiometrics() async {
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
      );
    } catch (_) {
      return false;
    }
  }

  Future<void> checkAuth() async {
    final settings = await _db.getSettings();
    if (settings == null || !settings.onboardingComplete) {
      Get.offAllNamed('/onboarding');
      return;
    }
    if (settings.biometricEnabled) {
      final authed = await authenticateBiometric();
      if (authed) {
        Get.offAllNamed('/home');
        return;
      }
      // ponytail: fall through to PIN if biometric fails
    }
    final pin = await _secure.read(key: _pinKey);
    if (pin != null) {
      Get.offAllNamed('/pin-lock');
    } else {
      Get.offAllNamed('/home');
    }
  }

  Future<bool> hasPin() async {
    final pin = await _secure.read(key: _pinKey);
    return pin != null;
  }

  Future<void> setPin(String pin) async {
    await _secure.write(key: _pinKey, value: pin);
  }

  Future<bool> verifyPin(String pin) async {
    final stored = await _secure.read(key: _pinKey);
    return stored == pin;
  }

  Future<bool> requestSmsPermission() async {
    final status = await Permission.sms.request();
    return status.isGranted;
  }

  Future<bool> requestNotificationPermission() async {
    final status = await Permission.notification.request();
    return status.isGranted;
  }

  Future<void> completeSetup(UserSettingsModel settings) async {
    isLoading.value = true;
    try {
      settings.onboardingComplete = true;
      await _db.saveSettings(settings);
      Get.offAllNamed('/home');
    } finally {
      isLoading.value = false;
    }
  }

  void toggleBiometric(bool value) {
    isBiometricEnabled.value = value;
  }
}
