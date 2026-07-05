import 'package:get/get.dart';
import 'package:android_sms_reader/android_sms_reader.dart';
import 'package:pai_so/core/models/transaction_model.dart';
import 'package:pai_so/core/services/database_service.dart';
import 'package:pai_so/core/services/sms_service.dart';

class SmsController extends GetxController {
  final db = Get.find<DatabaseService>();
  final smsService = SmsService();

  final hasPermission = false.obs;
  final autoSync = false.obs;
  final processedCount = 0.obs;
  final isScanning = false.obs;

  @override
  void onInit() {
    checkPermission();
    super.onInit();
  }

  Future<void> checkPermission() async {
    hasPermission.value = await smsService.requestPermission();
  }

  Future<void> readSms() async {
    if (!hasPermission.value) {
      hasPermission.value = await smsService.requestPermission();
      if (!hasPermission.value) return;
    }

    isScanning.value = true;
    // ponytail: uses android_sms_reader package for actual SMS reading
    try {
      final smsMessages = await _fetchSmsMessages();
      for (final sms in smsMessages) {
        await processSms(sms['body'] as String, sms['sender'] as String);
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

    // ponytail: skip duplicates by reference number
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

  void toggleAutoSync() {
    autoSync.value = !autoSync.value;
    // ponytail: persist setting via UserSettingsModel when available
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
        // ponytail: AI categorization via GroqService can be added later
        return 'Miscellaneous';
    }
  }

  Future<List<Map<String, dynamic>>> _fetchSmsMessages() async {
    try {
      final messages = await AndroidSMSReader.fetchMessages(
        type: AndroidSMSType.inbox,
        count: 100,
      );
      return messages.map((m) => {
        'body': m.body,
        'sender': m.address,
      }).toList();
    } catch (e) {
      print('Error fetching SMS: $e');
      return [];
    }
  }
}
