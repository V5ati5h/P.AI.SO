import 'dart:async';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:android_sms_reader/android_sms_reader.dart';
import 'package:pai_so/core/models/transaction_model.dart';
import 'package:pai_so/core/services/database_service.dart';
import 'package:pai_so/core/services/sms_service.dart';
import 'package:pai_so/features/profile/presentation/controllers/profile_controller.dart';

class SmsController extends GetxController {
  final db = Get.find<DatabaseService>();
  final smsService = SmsService();
  static const _channel = MethodChannel('com.paiso.pai_so/sms');

  StreamSubscription<AndroidSMSMessage>? _smsSubscription;

  final hasPermission = false.obs;
  final autoSync = false.obs;
  final processedCount = 0.obs;
  final isScanning = false.obs;

  @override
  void onInit() {
    _init();
    super.onInit();
  }

  @override
  void onClose() {
    _smsSubscription?.cancel();
    super.onClose();
  }

  Future<void> _init() async {
    hasPermission.value = await smsService.hasPermission();

    try {
      final s = Get.find<ProfileController>().settings.value;
      autoSync.value = s?.smsSyncEnabled ?? false;
    } catch (_) {}

    if (hasPermission.value && autoSync.value) {
      _startListening();
    }

    _processPendingSms();
  }

  Future<void> checkPermission() async {
    hasPermission.value = await smsService.requestPermission();
    if (hasPermission.value && autoSync.value) {
      _startListening();
    }
  }

  void _startListening() {
    _smsSubscription?.cancel();
    _smsSubscription = AndroidSMSReader.observeIncomingMessages().listen(
      (message) async {
        if (!autoSync.value) return;
        await processSms(message.body, message.address);
      },
      onError: (e) {
        // ponytail: listener may fail on older devices, manual scan still works
      },
    );
  }

  Future<void> _processPendingSms() async {
    try {
      final pending = await _channel.invokeListMethod<String>('getPendingSms') ?? [];
      if (pending.isEmpty || !autoSync.value) return;

      for (final entry in pending) {
        final parts = entry.split('||');
        if (parts.length >= 2) {
          await processSms(parts[1], parts[0]);
        }
      }
    } catch (_) {}
  }

  Future<void> readSms() async {
    if (!hasPermission.value) {
      hasPermission.value = await smsService.requestPermission();
      if (!hasPermission.value) return;
    }

    isScanning.value = true;
    try {
      final smsMessages = await AndroidSMSReader.fetchMessages(
        type: AndroidSMSType.inbox,
        count: 100,
      );
      for (final sms in smsMessages) {
        await processSms(sms.body, sms.address);
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to read SMS: $e');
    }
    isScanning.value = false;
  }

  Future<void> processSms(String body, String sender) async {
    final parsed = smsService.parseSms(body, sender);
    if (parsed == null) return;

    final amount = parsed['amount'] as double;
    if (amount <= 0) return;

    if (parsed['referenceNumber'] != null) {
      final existing = await db.getTransactions();
      if (existing.any((t) => t.referenceNumber == parsed['referenceNumber'])) {
        return;
      }
    }

    final tx = TransactionModel(
      amount: amount,
      date: DateTime.now(),
      category: _mapCategory(parsed['type'] as String),
      type: parsed['type'] as String,
      merchant: parsed['merchant'] as String?,
      referenceNumber: parsed['referenceNumber'] as String?,
    );

    await db.saveTransaction(tx);
    processedCount.value++;
  }

  Future<void> toggleAutoSync() async {
    autoSync.value = !autoSync.value;

    if (autoSync.value && hasPermission.value) {
      _startListening();
    } else {
      _smsSubscription?.cancel();
    }

    try {
      final profileCtrl = Get.find<ProfileController>();
      final s = profileCtrl.settings.value;
      if (s != null) {
        s.smsSyncEnabled = autoSync.value;
        await Get.find<DatabaseService>().saveSettings(s);
        profileCtrl.settings.refresh();
      }
    } catch (_) {}
  }

  String _mapCategory(String type) {
    switch (type) {
      case 'salary':
        return 'Salary';
      case 'refund':
        return 'Miscellaneous';
      case 'investment':
        return 'Investment';
      case 'emi':
        return 'Miscellaneous';
      default:
        return 'Miscellaneous';
    }
  }
}
