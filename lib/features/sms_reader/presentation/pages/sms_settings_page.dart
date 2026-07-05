import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pai_so/features/sms_reader/presentation/controllers/sms_controller.dart';

class SmsSettingsPage extends GetView<SmsController> {
  const SmsSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('SMS Reader')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Permission', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600, color: cs.onSurfaceVariant)),
                  const SizedBox(height: 12),
                  Obx(() => Row(
                        children: [
                          Icon(
                            controller.hasPermission.value
                                ? Icons.check_circle_rounded
                                : Icons.cancel_rounded,
                            color: controller.hasPermission.value
                                ? cs.primary
                                : cs.error,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              controller.hasPermission.value
                                  ? 'SMS permission granted'
                                  : 'SMS permission not granted',
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                          if (!controller.hasPermission.value)
                            TextButton(
                              onPressed: controller.checkPermission,
                              child: const Text('Grant'),
                            ),
                        ],
                      )),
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
                  Text('Auto-Sync', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600, color: cs.onSurfaceVariant)),
                  const SizedBox(height: 12),
                  Obx(() => SwitchListTile(
                        title: const Text('Auto-sync SMS'),
                        subtitle: Text(
                          controller.autoSync.value
                              ? 'New transaction SMS will be processed automatically'
                              : 'Manually scan SMS to import transactions',
                        ),
                        value: controller.autoSync.value,
                        onChanged: (_) => controller.toggleAutoSync(),
                        contentPadding: EdgeInsets.zero,
                        secondary: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: controller.autoSync.value ? cs.primaryContainer : cs.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            controller.autoSync.value ? Icons.sync_rounded : Icons.sync_disabled_rounded,
                            color: controller.autoSync.value ? cs.onPrimaryContainer : cs.onSurfaceVariant,
                            size: 20,
                          ),
                        ),
                      )),
                  Obx(() {
                    if (!controller.autoSync.value) return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Row(
                        children: [
                          Container(
                            width: 8, height: 8,
                            decoration: BoxDecoration(
                              color: cs.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'SMS receiver is active',
                            style: theme.textTheme.bodySmall?.copyWith(color: cs.primary),
                          ),
                        ],
                      ),
                    );
                  }),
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
                  Text('Statistics', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600, color: cs.onSurfaceVariant)),
                  const SizedBox(height: 12),
                  Obx(() => ListTile(
                        title: const Text('Processed SMS'),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: cs.primaryContainer,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${controller.processedCount.value}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: cs.onPrimaryContainer,
                            ),
                          ),
                        ),
                        contentPadding: EdgeInsets.zero,
                      )),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Obx(() => FilledButton.icon(
                onPressed: controller.isScanning.value ? null : controller.readSms,
                icon: controller.isScanning.value
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.sync_rounded),
                label: Text(controller.isScanning.value ? 'Scanning...' : 'Scan SMS Now'),
              )),
        ],
      ),
    );
  }
}
