class AppConstants {
  static const String appName = 'P.AI.SO';
  static const String dbName = 'paiso';

  static const List<String> categories = [
    'Food', 'Grocery', 'Rent', 'Transport', 'Shopping',
    'Entertainment', 'Healthcare', 'Utilities', 'Travel',
    'Education', 'Investment', 'Salary', 'Miscellaneous',
  ];

  static const List<String> incomeSources = [
    'Salary', 'Freelancing', 'Business', 'Rental Income',
    'Investments', 'Other',
  ];

  static const List<String> investmentTypes = [
    'Mutual Funds', 'Stocks', 'SIP', 'Fixed Deposit',
    'PPF', 'EPF', 'NPS', 'Crypto',
  ];

  static const List<String> reminderCategories = [
    'Electricity', 'Water', 'Internet', 'Rent', 'EMI', 'Insurance', 'Custom',
  ];

  static const List<String> transactionTypes = [
    'debit', 'credit', 'salary', 'refund', 'investment', 'emi',
  ];

  static const List<String> paymentMethods = [
    'Cash', 'UPI', 'Credit Card', 'Debit Card', 'Net Banking', 'Other',
  ];

  static const String groqBaseUrl = 'https://api.groq.com/openai/v1/chat/completions';
  static const String defaultModel = 'llama-3.3-70b-versatile'; // ponytail: confirmed available, swap if qwen needed
}
