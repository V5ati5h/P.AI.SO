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
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 36,
                      backgroundColor: cs.primaryContainer,
                      child: Text(s.name.isNotEmpty ? s.name[0].toUpperCase() : '?',
                          style: TextStyle(fontSize: 28, fontWeight: FontWeight.w600, color: cs.onPrimaryContainer)),
                    ),
                    const SizedBox(height: 12),
                    Text(s.name.isNotEmpty ? s.name : 'User', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text('${s.currency} ${Formatters.currency(s.monthlyIncome)} / month',
                        style: theme.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _quickStat(cs, Icons.account_balance_wallet, 'Income', Formatters.currency(s.monthlyIncome), cs.primary),
                    _quickStat(cs, Icons.savings, 'Budget', Formatters.currency(s.monthlyBudget), cs.tertiary),
                    _quickStat(cs, Icons.calendar_today, 'Salary Day', '${s.salaryDay}', cs.secondary),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text('Settings', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600, color: cs.onSurfaceVariant)),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: cs.primaryContainer, borderRadius: BorderRadius.circular(8)),
                      child: Icon(Icons.edit, color: cs.onPrimaryContainer, size: 20),
                    ),
                    title: const Text('Edit Profile'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Get.to(() => const EditProfilePage())?.then((_) => controller.loadSettings()),
                  ),
                  Divider(height: 1, indent: 56, color: cs.outlineVariant.withValues(alpha: 0.3)),
                  SwitchListTile(
                    secondary: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: cs.secondaryContainer, borderRadius: BorderRadius.circular(8)),
                      child: Icon(Icons.dark_mode, color: cs.onSecondaryContainer, size: 20),
                    ),
                    title: const Text('Dark Theme'),
                    value: s.themeMode == 'dark',
                    onChanged: (v) => controller.updateTheme(v ? 'dark' : 'light'),
                  ),
                  Divider(height: 1, indent: 56, color: cs.outlineVariant.withValues(alpha: 0.3)),
                  SwitchListTile(
                    secondary: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: cs.tertiaryContainer, borderRadius: BorderRadius.circular(8)),
                      child: Icon(Icons.fingerprint, color: cs.onTertiaryContainer, size: 20),
                    ),
                    title: const Text('Biometric Lock'),
                    value: s.biometricEnabled,
                    onChanged: (_) => controller.toggleBiometric(),
                  ),
                  Divider(height: 1, indent: 56, color: cs.outlineVariant.withValues(alpha: 0.3)),
                  SwitchListTile(
                    secondary: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: cs.primaryContainer, borderRadius: BorderRadius.circular(8)),
                      child: Icon(Icons.notifications, color: cs.onPrimaryContainer, size: 20),
                    ),
                    title: const Text('Notifications'),
                    value: s.notificationsEnabled,
                    onChanged: (_) => controller.toggleNotifications(),
                  ),
                  Divider(height: 1, indent: 56, color: cs.outlineVariant.withValues(alpha: 0.3)),
                  SwitchListTile(
                    secondary: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: cs.secondaryContainer, borderRadius: BorderRadius.circular(8)),
                      child: Icon(Icons.sms, color: cs.onSecondaryContainer, size: 20),
                    ),
                    title: const Text('SMS Sync'),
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
                      decoration: BoxDecoration(color: cs.tertiaryContainer, borderRadius: BorderRadius.circular(8)),
                      child: Icon(Icons.key, color: cs.onTertiaryContainer, size: 20),
                    ),
                    title: const Text('Groq API Key'),
                    subtitle: Text(s.groqApiKey != null && s.groqApiKey!.isNotEmpty ? '•' * 16 : 'Not set'),
                    trailing: const Icon(Icons.edit),
                    onTap: () => _showApiKeyDialog(context),
                  ),
                  Divider(height: 1, indent: 56, color: cs.outlineVariant.withValues(alpha: 0.3)),
                  ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: cs.surfaceContainerHighest, borderRadius: BorderRadius.circular(8)),
                      child: const Icon(Icons.info, size: 20),
                    ),
                    title: const Text('About'),
                    subtitle: const Text('P.AI.SO v1.0.0'),
                    onTap: () => Get.defaultDialog(title: 'About', content: const Text('P.AI.SO - Personal AI Spending Organizer')),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.logout),
                label: const Text('Logout'),
                style: OutlinedButton.styleFrom(foregroundColor: cs.error, side: BorderSide(color: cs.error.withValues(alpha: 0.4))),
                onPressed: () => Get.defaultDialog(
                  title: 'Logout',
                  middleText: 'Are you sure?',
                  textConfirm: 'Logout',
                  confirmTextColor: cs.onError,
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
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8)),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(height: 8),
        Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        Text(label, style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant)),
      ],
    );
  }

  void _showApiKeyDialog(BuildContext context) {
    final ctrl = TextEditingController(text: controller.settings.value?.groqApiKey ?? '');
    Get.defaultDialog(
      title: 'Groq API Key',
      content: TextField(
        controller: ctrl,
        decoration: const InputDecoration(labelText: 'API Key', border: OutlineInputBorder()),
        obscureText: true,
      ),
      textConfirm: 'Save',
      onConfirm: () {
        controller.saveGroqApiKey(ctrl.text);
        Get.back();
      },
    );
  }
}
