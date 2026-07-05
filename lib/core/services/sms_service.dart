// ponytail: Android-only SMS reading via android_sms_reader.
// iOS does not permit SMS access. Add platform check if cross-platform needed.
import 'dart:async';
import 'package:permission_handler/permission_handler.dart';

class SmsService {
  static final List<Map<String, dynamic>> _bankPatterns = [
    {'name': 'SBI', 'prefix': 'SBI'},
    {'name': 'HDFC', 'prefix': 'HDFC'},
    {'name': 'ICICI', 'prefix': 'ICICI'},
    {'name': 'Axis', 'prefix': 'AXIS'},
    {'name': 'Kotak', 'prefix': 'KOTAK'},
    {'name': 'IDFC', 'prefix': 'IDFC'},
    {'name': 'PNB', 'prefix': 'PNB'},
    {'name': 'BOB', 'prefix': 'BOB'},
    {'name': 'Google Pay', 'prefix': 'GPay'},
    {'name': 'PhonePe', 'prefix': 'PHONEPE'},
    {'name': 'Paytm', 'prefix': 'PAYTM'},
    {'name': 'BHIM', 'prefix': 'BHIM'},
    {'name': 'Amazon Pay', 'prefix': 'AMAZON'},
  ];

  Future<bool> requestPermission() async {
    final status = await Permission.sms.request();
    return status.isGranted;
  }

  Future<bool> hasPermission() async => await Permission.sms.isGranted;

  // ponytail: basic regex-based SMS parser. Extend patterns for more banks.
  Map<String, dynamic>? parseSms(String body, String sender) {
    final amtMatch = RegExp(r'(?:Rs\.?|INR|₹)\s*([\d,]+\.?\d*)').firstMatch(body);
    if (amtMatch == null) return null;

    final amount = double.tryParse(amtMatch.group(1)!.replaceAll(',', '')) ?? 0;
    final isDebit = body.toLowerCase().contains('debited') || body.toLowerCase().contains('spent') ||
        body.toLowerCase().contains('payment');
    final isCredit = body.toLowerCase().contains('credited') || body.toLowerCase().contains('received') ||
        body.toLowerCase().contains('deposit');

    String type = 'miscellaneous';
    if (isDebit) type = 'debit';
    if (isCredit) type = 'credit';
    if (body.toLowerCase().contains('salary')) type = 'salary';
    if (body.toLowerCase().contains('refund')) type = 'refund';
    if (body.toLowerCase().contains('emi')) type = 'emi';

    String? merchant;
    for (final p in _bankPatterns) {
      if (sender.toUpperCase().contains(p['prefix'] as String)) {
        merchant = p['name'] as String;
        break;
      }
    }

    final refMatch = RegExp(r'(?:ref|txn|ref no)[.:\s]*([A-Za-z0-9]+)', caseSensitive: false).firstMatch(body);
    final balMatch = RegExp(r'(?:bal|balance)[.:\s]*Rs\.?\s*([\d,]+\.?\d*)', caseSensitive: false).firstMatch(body);

    return {
      'amount': amount,
      'type': type,
      'merchant': merchant ?? sender,
      'referenceNumber': refMatch?.group(1),
      'availableBalance': balMatch != null ? double.tryParse(balMatch.group(1)!.replaceAll(',', '')) : null,
    };
  }
}
