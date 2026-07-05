import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pai_so/core/utils/formatters.dart';
import '../controllers/profile_controller.dart';
import 'edit_profile_page.dart';

class ProfilePage extends GetView<ProfileController> {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(title: const Text('Profile')),
      body: Obx(() {
        final s = controller.settings.value;
        if (s == null) return const Center(child: CircularProgressIndicator());
        return ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [cs.primary.withValues(alpha: 0.1), cs.secondary.withValues(alpha: 0.05)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.2)),
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: cs.primaryContainer,
                    child: Text(
                      s.name.isNotEmpty ? s.name[0].toUpperCase() : '?',
                      style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: cs.onPrimaryContainer),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    s.name.isNotEmpty ? s.name : 'User',
                    style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${s.currency} ${Formatters.currency(s.monthlyIncome)} / month',
                    style: theme.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(child: _quickStat(cs, Icons.account_balance_wallet_rounded, 'Income', Formatters.currency(s.monthlyIncome), cs.primary)),
                const SizedBox(width: 8),
                Expanded(child: _quickStat(cs, Icons.savings_rounded, 'Budget', Formatters.currency(s.monthlyBudget), cs.tertiary)),
                const SizedBox(width: 8),
                Expanded(child: _quickStat(cs, Icons.calendar_today_rounded, 'Salary Day', '${s.salaryDay}', cs.secondary)),
              ],
            ),
            const SizedBox(height: 28),
            Text(
              'Settings',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: cs.onSurfaceVariant,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 10),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: cs.primaryContainer, borderRadius: BorderRadius.circular(10)),
                      child: Icon(Icons.edit_rounded, color: cs.onPrimaryContainer, size: 20),
                    ),
                    title: const Text('Edit Profile', style: TextStyle(fontWeight: FontWeight.w500)),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => Get.to(() => const EditProfilePage())?.then((_) => controller.loadSettings()),
                  ),
                  Divider(height: 1, indent: 56, color: cs.outlineVariant.withValues(alpha: 0.2)),
                  SwitchListTile(
                    secondary: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: cs.secondaryContainer, borderRadius: BorderRadius.circular(10)),
                      child: Icon(Icons.dark_mode_rounded, color: cs.onSecondaryContainer, size: 20),
                    ),
                    title: const Text('Dark Theme', style: TextStyle(fontWeight: FontWeight.w500)),
                    value: s.themeMode == 'dark',
                    onChanged: (v) => controller.updateTheme(v ? 'dark' : 'light'),
                  ),
                  Divider(height: 1, indent: 56, color: cs.outlineVariant.withValues(alpha: 0.2)),
                  SwitchListTile(
                    secondary: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: cs.tertiaryContainer, borderRadius: BorderRadius.circular(10)),
                      child: Icon(Icons.fingerprint_rounded, color: cs.onTertiaryContainer, size: 20),
                    ),
                    title: const Text('Biometric Lock', style: TextStyle(fontWeight: FontWeight.w500)),
                    value: s.biometricEnabled,
                    onChanged: (_) => controller.toggleBiometric(),
                  ),
                  Divider(height: 1, indent: 56, color: cs.outlineVariant.withValues(alpha: 0.2)),
                  SwitchListTile(
                    secondary: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: cs.primaryContainer, borderRadius: BorderRadius.circular(10)),
                      child: Icon(Icons.notifications_rounded, color: cs.onPrimaryContainer, size: 20),
                    ),
                    title: const Text('Notifications', style: TextStyle(fontWeight: FontWeight.w500)),
                    value: s.notificationsEnabled,
                    onChanged: (_) => controller.toggleNotifications(),
                  ),
                  Divider(height: 1, indent: 56, color: cs.outlineVariant.withValues(alpha: 0.2)),
                  SwitchListTile(
                    secondary: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: cs.secondaryContainer, borderRadius: BorderRadius.circular(10)),
                      child: Icon(Icons.sms_rounded, color: cs.onSecondaryContainer, size: 20),
                    ),
                    title: const Text('SMS Sync', style: TextStyle(fontWeight: FontWeight.w500)),
                    value: s.smsSyncEnabled,
                    onChanged: (_) => controller.toggleSmsSync(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: cs.tertiaryContainer, borderRadius: BorderRadius.circular(10)),
                      child: Icon(Icons.key_rounded, color: cs.onTertiaryContainer, size: 20),
                    ),
                    title: const Text('Groq API Key', style: TextStyle(fontWeight: FontWeight.w500)),
                    subtitle: Text(s.groqApiKey != null && s.groqApiKey!.isNotEmpty ? '•' * 16 : 'Not set'),
                    trailing: const Icon(Icons.edit_rounded),
                    onTap: () => _showApiKeyDialog(context),
                  ),
                  Divider(height: 1, indent: 56, color: cs.outlineVariant.withValues(alpha: 0.2)),
                  ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: cs.secondaryContainer, borderRadius: BorderRadius.circular(10)),
                      child: Icon(Icons.sms_rounded, color: cs.onSecondaryContainer, size: 20),
                    ),
                    title: const Text('SMS Settings', style: TextStyle(fontWeight: FontWeight.w500)),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => Get.toNamed('/sms-settings'),
                  ),
                  Divider(height: 1, indent: 56, color: cs.outlineVariant.withValues(alpha: 0.2)),
                  ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: cs.surfaceContainerHighest, borderRadius: BorderRadius.circular(10)),
                      child: const Icon(Icons.info_outline_rounded, size: 20),
                    ),
                    title: const Text('About', style: TextStyle(fontWeight: FontWeight.w500)),
                    subtitle: const Text('P.AI.SO v1.0.0'),
                    onTap: () => Get.defaultDialog(
                      title: 'About',
                      middleText: 'P.AI.SO - Personal AI Spending Organizer',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.logout_rounded),
                label: const Text('Logout'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  foregroundColor: cs.error,
                  side: BorderSide(color: cs.error.withValues(alpha: 0.3)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () => Get.defaultDialog(
                  title: 'Logout',
                  middleText: 'Are you sure you want to logout?',
                  textConfirm: 'Logout',
                  confirmTextColor: cs.onError,
                  buttonColor: cs.error,
                  onConfirm: () => controller.logout(),
                ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        );
      }),
    );
  }

  Widget _quickStat(ColorScheme cs, IconData icon, String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.15), width: 1),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(fontSize: 10, color: cs.onSurfaceVariant, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  void _showApiKeyDialog(BuildContext context) {
    final ctrl = TextEditingController(text: controller.settings.value?.groqApiKey ?? '');
    Get.defaultDialog(
      title: 'Groq API Key',
      content: SizedBox(
        width: 320,
        child: TextField(
          controller: ctrl,
          decoration: const InputDecoration(labelText: 'API Key'),
          obscureText: true,
        ),
      ),
      textConfirm: 'Save',
      onConfirm: () {
        controller.saveGroqApiKey(ctrl.text);
        Get.back();
      },
    );
  }
}
