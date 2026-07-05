import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:pai_so/features/auth/presentation/controllers/auth_controller.dart';

class PinLockPage extends StatefulWidget {
  const PinLockPage({super.key});

  @override
  State<PinLockPage> createState() => _PinLockPageState();
}

class _PinLockPageState extends State<PinLockPage> {
  final _authCtrl = Get.find<AuthController>();
  final _pinCtrl = PinInputController();
  bool _showError = false;

  @override
  void dispose() {
    _pinCtrl.dispose();
    super.dispose();
  }

  Future<void> _onPinComplete(String pin) async {
    final valid = await _authCtrl.verifyPin(pin);
    if (valid) {
      Get.offAllNamed('/home');
    } else {
      setState(() => _showError = true);
      _pinCtrl.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: cs.primaryContainer.withValues(alpha: 0.3),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.lock_outline, size: 56, color: cs.primary),
                  ),
                  const SizedBox(height: 28),
                  Text('Enter PIN', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text('Enter your PIN to access P.AI.SO',
                      style: theme.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
                  const SizedBox(height: 36),
                  MaterialPinField(
                    pinController: _pinCtrl,
                    length: 4,
                    onCompleted: _onPinComplete,
                    theme: MaterialPinTheme(
                      shape: MaterialPinShape.outlined,
                      cellSize: const Size(56, 56),
                    ),
                  ),
                  if (_showError) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: cs.error.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text('Incorrect PIN. Try again.', style: TextStyle(color: cs.error, fontWeight: FontWeight.w500)),
                    ),
                  ],
                  const SizedBox(height: 36),
                  if (_authCtrl.isBiometricAvailable.value)
                    OutlinedButton.icon(
                      onPressed: () async {
                        final authed = await _authCtrl.authenticateBiometric();
                        if (authed) Get.offAllNamed('/home');
                      },
                      icon: const Icon(Icons.fingerprint),
                      label: const Text('Use Biometric'),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
