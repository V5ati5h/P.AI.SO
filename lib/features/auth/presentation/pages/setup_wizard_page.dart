import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:pai_so/core/models/user_settings_model.dart';
import 'package:pai_so/features/auth/presentation/controllers/auth_controller.dart';

class SetupWizardPage extends StatefulWidget {
  const SetupWizardPage({super.key});

  @override
  State<SetupWizardPage> createState() => _SetupWizardPageState();
}

class _SetupWizardPageState extends State<SetupWizardPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _incomeCtrl = TextEditingController();
  final _budgetCtrl = TextEditingController();
  final _pinCtrl = PinInputController();
  final _confirmPinCtrl = PinInputController();
  final _authCtrl = Get.find<AuthController>();

  String _currency = 'INR';
  int _salaryDay = 1;
  bool _smsGranted = false;
  bool _notificationGranted = false;
  bool _pinEnabled = false;

  final _currencies = ['INR', 'USD', 'EUR', 'GBP'];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _incomeCtrl.dispose();
    _budgetCtrl.dispose();
    _pinCtrl.dispose();
    _confirmPinCtrl.dispose();
    super.dispose();
  }

  Future<void> _requestSms() async {
    final granted = await _authCtrl.requestSmsPermission();
    setState(() => _smsGranted = granted);
  }

  Future<void> _requestNotification() async {
    final granted = await _authCtrl.requestNotificationPermission();
    setState(() => _notificationGranted = granted);
  }

  Future<void> _onComplete() async {
    if (!_formKey.currentState!.validate()) return;

    // Auto-request permissions if not granted yet
    if (!_smsGranted) {
      final smsGranted = await _authCtrl.requestSmsPermission();
      if (smsGranted) setState(() => _smsGranted = true);
    }
    if (!_notificationGranted) {
      final notifGranted = await _authCtrl.requestNotificationPermission();
      if (notifGranted) setState(() => _notificationGranted = true);
    }

    if (_pinEnabled) {
      if (_pinCtrl.text.length < 4) {
        Get.snackbar('Error', 'PIN must be at least 4 digits');
        return;
      }
      if (_pinCtrl.text != _confirmPinCtrl.text) {
        Get.snackbar('Error', 'PINs do not match');
        return;
      }
      await _authCtrl.setPin(_pinCtrl.text);
    }

    if (_authCtrl.isBiometricAvailable.value &&
        _authCtrl.isBiometricEnabled.value) {
      final authed = await _authCtrl.authenticateBiometric();
      if (!authed) {
        final retry = await Get.defaultDialog<bool>(
          title: 'Biometric Failed',
          middleText: 'Could not authenticate. You can skip or try again.',
          textConfirm: 'Skip',
          textCancel: 'Retry',
          onConfirm: () => Get.back(result: true),
        );
        if (retry != true) {
          final redo = await _authCtrl.authenticateBiometric();
          if (!redo) {
            _authCtrl.isBiometricEnabled.value = false;
            Get.snackbar('Biometric Disabled', 'You can enable it later from Profile.');
          }
        }
      }
    }

    final settings = UserSettingsModel(
      name: _nameCtrl.text,
      currency: _currency,
      monthlyIncome: double.tryParse(_incomeCtrl.text) ?? 0,
      salaryDay: _salaryDay,
      monthlyBudget: double.tryParse(_budgetCtrl.text) ?? 0,
      smsSyncEnabled: _smsGranted,
      biometricEnabled:
          _authCtrl.isBiometricAvailable.value &&
          _authCtrl.isBiometricEnabled.value,
      notificationsEnabled: _notificationGranted,
      onboardingComplete: true,
    );

    await _authCtrl.completeSetup(settings);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Set Up Your Profile')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: cs.primaryContainer,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(Icons.person_outline, size: 18, color: cs.onPrimaryContainer),
                        ),
                        const SizedBox(width: 10),
                        Text('Personal Info', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600, color: cs.onSurfaceVariant)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Name',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                      textCapitalization: TextCapitalization.words,
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Enter your name' : null,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _currency,
                      decoration: const InputDecoration(
                        labelText: 'Currency',
                        prefixIcon: Icon(Icons.monetization_on_outlined),
                      ),
                      items: _currencies
                          .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                          .toList(),
                      onChanged: (v) => setState(() => _currency = v ?? 'INR'),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _incomeCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Monthly Income',
                        prefixIcon: Icon(Icons.trending_up),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (v) =>
                          (v == null ||
                              double.tryParse(v) == null ||
                              double.parse(v) <= 0)
                          ? 'Enter a valid income'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<int>(
                      value: _salaryDay,
                      decoration: const InputDecoration(
                        labelText: 'Salary Day',
                        prefixIcon: Icon(Icons.calendar_today),
                      ),
                      items: List.generate(
                        31,
                        (i) => DropdownMenuItem(value: i + 1, child: Text('${i + 1}')),
                      ),
                      onChanged: (v) => setState(() => _salaryDay = v ?? 1),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _budgetCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Monthly Budget',
                        prefixIcon: Icon(Icons.account_balance_wallet_outlined),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (v) =>
                          (v == null ||
                              double.tryParse(v) == null ||
                              double.parse(v) <= 0)
                          ? 'Enter a valid budget'
                          : null,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: cs.tertiaryContainer,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(Icons.shield_outlined, size: 18, color: cs.onTertiaryContainer),
                        ),
                        const SizedBox(width: 10),
                        Text('Permissions', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600, color: cs.onSurfaceVariant)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Grant permissions to enable auto-import and reminders',
                      style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _requestSms,
                            icon: Icon(
                              _smsGranted ? Icons.check_circle_rounded : Icons.sms_outlined,
                              color: _smsGranted ? cs.primary : null,
                            ),
                            label: Text(_smsGranted ? 'SMS Granted' : 'Enable SMS'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _requestNotification,
                            icon: Icon(
                              _notificationGranted
                                  ? Icons.check_circle_rounded
                                  : Icons.notifications_outlined,
                              color: _notificationGranted ? cs.primary : null,
                            ),
                            label: Text(
                              _notificationGranted
                                  ? 'Notifications On'
                                  : 'Enable Notifications',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: cs.secondaryContainer,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(Icons.lock_outline, size: 18, color: cs.onSecondaryContainer),
                        ),
                        const SizedBox(width: 10),
                        Text('Security', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600, color: cs.onSurfaceVariant)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Secure your app with biometric unlock, PIN, or both',
                      style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
                    const SizedBox(height: 8),
                    Obx(() {
                      if (!_authCtrl.isBiometricAvailable.value) return const SizedBox.shrink();
                      return SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Enable Biometric'),
                        subtitle: const Text('Unlock with fingerprint or face'),
                        value: _authCtrl.isBiometricEnabled.value,
                        onChanged: _authCtrl.toggleBiometric,
                        secondary: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: cs.tertiaryContainer,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(Icons.fingerprint_rounded, size: 20, color: cs.onTertiaryContainer),
                        ),
                      );
                    }),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Enable PIN Lock'),
                      subtitle: const Text('Secure app with a PIN code'),
                      value: _pinEnabled,
                      onChanged: (v) => setState(() => _pinEnabled = v),
                      secondary: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: cs.primaryContainer,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(Icons.pin_outlined, size: 20, color: cs.onPrimaryContainer),
                      ),
                    ),
                    if (_pinEnabled) ...[
                      const SizedBox(height: 12),
                      Text('Set PIN', style: theme.textTheme.titleSmall?.copyWith(color: cs.onSurfaceVariant)),
                      const SizedBox(height: 8),
                      MaterialPinField(
                        pinController: _pinCtrl,
                        length: 4,
                        theme: MaterialPinTheme(
                          shape: MaterialPinShape.outlined,
                          cellSize: const Size(48, 48),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text('Confirm PIN', style: theme.textTheme.titleSmall?.copyWith(color: cs.onSurfaceVariant)),
                      const SizedBox(height: 8),
                      MaterialPinField(
                        pinController: _confirmPinCtrl,
                        length: 4,
                        theme: MaterialPinTheme(
                          shape: MaterialPinShape.outlined,
                          cellSize: const Size(48, 48),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: Obx(
                () => FilledButton(
                  onPressed: _authCtrl.isLoading.value ? null : _onComplete,
                  child: _authCtrl.isLoading.value
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Complete Setup'),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
