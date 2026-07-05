class UserSettingsModel {
  int? id;
  String name;
  String currency;
  double monthlyIncome;
  int salaryDay;
  double monthlyBudget;
  bool smsSyncEnabled;
  bool biometricEnabled;
  String? groqApiKey;
  String? groqModel;
  String themeMode;
  bool notificationsEnabled;
  bool onboardingComplete;
  String? pin;
  List<String> customCategories;
  List<String> customTransactionTypes;
  DateTime createdAt;

  UserSettingsModel({
    this.id,
    this.name = '',
    this.currency = 'INR',
    this.monthlyIncome = 0,
    this.salaryDay = 1,
    this.monthlyBudget = 0,
    this.smsSyncEnabled = false,
    this.biometricEnabled = false,
    this.groqApiKey,
    this.groqModel,
    this.themeMode = 'system',
    this.notificationsEnabled = true,
    this.onboardingComplete = false,
    this.pin,
    List<String>? customCategories,
    List<String>? customTransactionTypes,
    DateTime? createdAt,
  })  : customCategories = customCategories ?? [],
        customTransactionTypes = customTransactionTypes ?? [],
        createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'currency': currency,
        'monthlyIncome': monthlyIncome,
        'salaryDay': salaryDay,
        'monthlyBudget': monthlyBudget,
        'smsSyncEnabled': smsSyncEnabled ? 1 : 0,
        'biometricEnabled': biometricEnabled ? 1 : 0,
        'groqApiKey': groqApiKey,
        'groqModel': groqModel,
        'themeMode': themeMode,
        'notificationsEnabled': notificationsEnabled ? 1 : 0,
        'onboardingComplete': onboardingComplete ? 1 : 0,
        'pin': pin,
        'customCategories': customCategories.isEmpty ? null : customCategories.join(','),
        'customTransactionTypes': customTransactionTypes.isEmpty ? null : customTransactionTypes.join(','),
        'createdAt': createdAt.toIso8601String(),
      };

  factory UserSettingsModel.fromMap(Map<String, dynamic> m) => UserSettingsModel(
        id: m['id'] as int?,
        name: m['name'] as String? ?? '',
        currency: m['currency'] as String? ?? 'INR',
        monthlyIncome: (m['monthlyIncome'] as num?)?.toDouble() ?? 0,
        salaryDay: m['salaryDay'] as int? ?? 1,
        monthlyBudget: (m['monthlyBudget'] as num?)?.toDouble() ?? 0,
        smsSyncEnabled: (m['smsSyncEnabled'] as int?) == 1,
        biometricEnabled: (m['biometricEnabled'] as int?) == 1,
        groqApiKey: m['groqApiKey'] as String?,
        groqModel: m['groqModel'] as String?,
        themeMode: m['themeMode'] as String? ?? 'system',
        notificationsEnabled: (m['notificationsEnabled'] as int?) != 0,
        onboardingComplete: (m['onboardingComplete'] as int?) == 1,
        pin: m['pin'] as String?,
        customCategories: (m['customCategories'] as String?)
                ?.split(',')
                .where((c) => c.isNotEmpty)
                .toList() ??
            [],
        customTransactionTypes: (m['customTransactionTypes'] as String?)
                ?.split(',')
                .where((t) => t.isNotEmpty)
                .toList() ??
            [],
        createdAt: DateTime.parse(m['createdAt'] as String),
      );
}
