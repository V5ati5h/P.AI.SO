import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pai_so/features/auth/presentation/controllers/auth_controller.dart';

class SetupWizardPage extends StatefulWidget {
  const SetupWizardPage({super.key});

  @override
  State<SetupWizardPage> createState() => _SetupWizardPageState();
}

class _SetupWizardPageState extends State<SetupWizardPage> {
  final _pageCtrl = PageController();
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
  bool _pinError = false;
  bool _pinMatchError = false;
  int _currentStep = 0;

  final _currencies = ['INR', 'USD', 'EUR', 'GBP'];
  static const _steps = ['Profile', 'Permissions', 'Security'];

  @override
  void initState() {
    super.initState();
    _loadExisting();
    _checkPermissionStatus();
  }

  Future<void> _loadExisting() async {
    final s = await _authCtrl.getExistingSettings();
    if (s == null) return;
    _nameCtrl.text = s.name;
    _currency = s.currency;
    _incomeCtrl.text = s.monthlyIncome > 0 ? s.monthlyIncome.toString() : '';
    _salaryDay = s.salaryDay;
    _budgetCtrl.text = s.monthlyBudget > 0 ? s.monthlyBudget.toString() : '';
    _smsGranted = s.smsSyncEnabled;
    _notificationGranted = s.notificationsEnabled;
    if (mounted) setState(() {});
  }

  Future<void> _checkPermissionStatus() async {
    final sms = await Permission.sms.status;
    final notif = await Permission.notification.status;
    if (mounted) {
      setState(() {
        _smsGranted = sms.isGranted;
        _notificationGranted = notif.isGranted;
      });
    }
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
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

  bool _validateStep() {
    if (_currentStep == 0) {
      if (!_formKey.currentState!.validate()) return false;
    }
    if (_currentStep == 2 && _pinEnabled) {
      if (_pinCtrl.text.length < 4) {
        setState(() => _pinError = true);
        return false;
      }
      _pinError = false;
      if (_pinCtrl.text != _confirmPinCtrl.text) {
        setState(() => _pinMatchError = true);
        return false;
      }
      _pinMatchError = false;
    }
    return true;
  }

  void _next() {
    if (!_validateStep()) return;
    if (_currentStep < 2) {
      _pageCtrl.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
    } else {
      _onComplete();
    }
  }

  Future<void> _onComplete() async {
    if (!_validateStep()) return;

    if (_pinEnabled) {
      await _authCtrl.setPin(_pinCtrl.text);
    }

    if (_authCtrl.isBiometricAvailable.value &&
        _authCtrl.isBiometricEnabled.value) {
      final authed = await _authCtrl.authenticateBiometric();
      if (!authed) {
        final retry = await Get.defaultDialog<bool>(
          title: 'Biometric Failed',
          middleText: 'Could not authenticate. Try again or skip.',
          textConfirm: 'Skip',
          textCancel: 'Retry',
          onConfirm: () => Get.back(result: true),
        );
        if (retry != true) {
          final redo = await _authCtrl.authenticateBiometric();
          if (!redo) {
            _authCtrl.isBiometricEnabled.value = false;
            Get.snackbar('Biometric Disabled', 'Enable it later from Profile.');
          }
        }
      }
    }

    await _authCtrl.completeSetup(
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
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Set Up Your Profile'),
        elevation: 0,
      ),
      body: Column(
        children: [
          _buildStepIndicator(cs, theme),
          Expanded(
            child: Form(
              key: _formKey,
              child: PageView(
                controller: _pageCtrl,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (i) => setState(() => _currentStep = i),
                children: [
                  _buildProfileStep(theme, cs),
                  _buildPermissionsStep(theme, cs),
                  _buildSecurityStep(theme, cs),
                ],
              ),
            ),
          ),
          _buildBottomBar(cs),
        ],
      ),
    );
  }

  Widget _buildStepIndicator(ColorScheme cs, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border(bottom: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.2))),
      ),
      child: Row(
        children: List.generate(_steps.length, (index) {
          final isCompleted = index < _currentStep;
          final isActive = index == _currentStep;
          final isLast = index == _steps.length - 1;

          return Expanded(
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: isActive
                        ? cs.primary
                        : isCompleted
                            ? cs.primary.withValues(alpha: 0.1)
                            : cs.surfaceContainerHighest.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isActive
                          ? cs.primary
                          : isCompleted
                              ? cs.primary.withValues(alpha: 0.2)
                              : cs.outlineVariant.withValues(alpha: 0.2),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isCompleted)
                        Icon(Icons.check_circle_rounded, size: 14, color: cs.primary)
                      else
                        Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            color: isActive ? cs.onPrimary : cs.onSurfaceVariant.withValues(alpha: 0.3),
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '${index + 1}',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              color: isActive ? cs.primary : cs.surface,
                            ),
                          ),
                        ),
                      const SizedBox(width: 6),
                      Text(
                        _steps[index],
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: isActive || isCompleted ? FontWeight.bold : FontWeight.w500,
                          color: isActive
                              ? cs.onPrimary
                              : isCompleted
                                  ? cs.primary
                                  : cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      height: 2,
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      decoration: BoxDecoration(
                        color: isCompleted
                            ? cs.primary
                            : cs.outlineVariant.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(1),
                      ),
                    ),
                  ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildProfileStep(ThemeData theme, ColorScheme cs) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: cs.primaryContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(Icons.person_outline, size: 20, color: cs.onPrimaryContainer),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Personal Profile', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                          Text(
                            'Customize your base settings and currency.',
                            style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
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
                    prefixText: '₹ ',
                  ),
                  keyboardType: TextInputType.number,
                  validator: (v) =>
                      (v == null || double.tryParse(v) == null || double.parse(v) <= 0)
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
                  items: List.generate(31, (i) => DropdownMenuItem(value: i + 1, child: Text('${i + 1}'))),
                  onChanged: (v) => setState(() => _salaryDay = v ?? 1),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _budgetCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Monthly Budget',
                    prefixIcon: Icon(Icons.account_balance_wallet_outlined),
                    prefixText: '₹ ',
                  ),
                  keyboardType: TextInputType.number,
                  validator: (v) =>
                      (v == null || double.tryParse(v) == null || double.parse(v) <= 0)
                          ? 'Enter a valid budget'
                          : null,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPermissionsStep(ThemeData theme, ColorScheme cs) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: cs.tertiaryContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(Icons.shield_outlined, size: 20, color: cs.onTertiaryContainer),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Permissions', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                          Text(
                            'Enable auto-importing and notification alerts.',
                            style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                _permissionTile(
                  cs: cs,
                  icon: Icons.sms_outlined,
                  title: 'SMS Access',
                  subtitle: 'Auto-import transactions from bank SMS messages',
                  granted: _smsGranted,
                  onRequest: _requestSms,
                ),
                const SizedBox(height: 16),
                _permissionTile(
                  cs: cs,
                  icon: Icons.notifications_outlined,
                  title: 'Notifications',
                  subtitle: 'Receive warnings and upcoming bill reminders',
                  granted: _notificationGranted,
                  onRequest: _requestNotification,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _permissionTile({
    required ColorScheme cs,
    required IconData icon,
    required String title,
    required String subtitle,
    required bool granted,
    required VoidCallback onRequest,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: granted ? cs.primaryContainer : cs.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 22, color: granted ? cs.onPrimaryContainer : cs.onSurfaceVariant),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 2),
                Text(subtitle, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant, height: 1.2)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          granted
              ? Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: cs.primaryContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.check_circle_rounded, size: 14, color: cs.primary),
                      const SizedBox(width: 4),
                      Text('Active', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: cs.primary)),
                    ],
                  ),
                )
              : FilledButton.tonal(
                  onPressed: onRequest,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text('Enable'),
                ),
        ],
      ),
    );
  }

  Widget _buildSecurityStep(ThemeData theme, ColorScheme cs) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: cs.secondaryContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(Icons.lock_outline, size: 20, color: cs.onSecondaryContainer),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('App Security', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                          Text(
                            'Control how P.AI.SO is unlocked.',
                            style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Obx(() {
                  if (!_authCtrl.isBiometricAvailable.value) return const SizedBox.shrink();
                  return SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Biometric Lock', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    subtitle: const Text('Unlock using fingerprint or face'),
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
                  title: const Text('PIN Code Lock', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  subtitle: const Text('Unlock using a 4-digit PIN'),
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
              ],
            ),
          ),
        ),
        if (_pinEnabled) ...[
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text('Set PIN Code', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  Text('Enter Set PIN', style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
                  const SizedBox(height: 8),
                  MaterialPinField(
                    pinController: _pinCtrl,
                    length: 4,
                    onCompleted: (_) => setState(() => _pinError = false),
                    theme: MaterialPinTheme(
                      shape: MaterialPinShape.outlined,
                      cellSize: const Size(52, 52),
                      errorColor: _pinError ? cs.error : null,
                    ),
                  ),
                  if (_pinError)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text('PIN must be 4 digits', style: TextStyle(color: cs.error, fontSize: 12)),
                    ),
                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 16),
                  Text('Confirm PIN', style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
                  const SizedBox(height: 8),
                  MaterialPinField(
                    pinController: _confirmPinCtrl,
                    length: 4,
                    onCompleted: (_) => setState(() => _pinMatchError = false),
                    theme: MaterialPinTheme(
                      shape: MaterialPinShape.outlined,
                      cellSize: const Size(52, 52),
                      errorColor: _pinMatchError ? cs.error : null,
                    ),
                  ),
                  if (_pinMatchError)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text('PINs do not match', style: TextStyle(color: cs.error, fontSize: 12)),
                    ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildBottomBar(ColorScheme cs) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border(top: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.2))),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            if (_currentStep > 0)
              OutlinedButton(
                onPressed: () => _pageCtrl.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                ),
                child: const Text('Back'),
              ),
            if (_currentStep > 0) const SizedBox(width: 12),
            Expanded(
              child: Obx(
                () => FilledButton(
                  onPressed: _authCtrl.isLoading.value ? null : _next,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: _authCtrl.isLoading.value
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : Text(_currentStep < 2 ? 'Next' : 'Complete Setup'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
