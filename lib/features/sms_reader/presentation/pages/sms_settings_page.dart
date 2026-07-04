import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pai_so/features/sms_reader/presentation/controllers/sms_controller.dart';

class SmsSettingsPage extends GetView<SmsController> {
  const SmsSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('SMS Reader')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Permission', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Obx(() => Row(
                        children: [
                          Icon(
                            controller.hasPermission.value
                                ? Icons.check_circle
                                : Icons.cancel,
                            color:                             controller.hasPermission.value
                                ? Theme.of(context).colorScheme.primary
                                : Theme.of(context).colorScheme.error,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            controller.hasPermission.value
                                ? 'SMS permission granted'
                                : 'SMS permission not granted',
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
                  Text('Auto-Sync', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Obx(() => SwitchListTile(
                        title: const Text('Auto-sync SMS'),
                        subtitle: const Text('Automatically process SMS when received'),
                        value: controller.autoSync.value,
                        onChanged: (_) => controller.toggleAutoSync(),
                        contentPadding: EdgeInsets.zero,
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
                  Text('Statistics', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Obx(() => ListTile(
                        title: const Text('Processed SMS'),
                        trailing: Text('${controller.processedCount.value}'),
                        contentPadding: EdgeInsets.zero,
                      )),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Obx(() => FilledButton.icon(
                onPressed:
                    controller.isScanning.value ? null : controller.readSms,
                icon: controller.isScanning.value
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.sync),
                label: Text(controller.isScanning.value
                    ? 'Scanning...'
                    : 'Scan SMS Now'),
              )),
        ],
      ),
    );
  }
}
