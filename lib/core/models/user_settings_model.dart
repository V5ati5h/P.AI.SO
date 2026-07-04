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
  String themeMode;
  bool notificationsEnabled;
  bool onboardingComplete;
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
    this.themeMode = 'system',
    this.notificationsEnabled = true,
    this.onboardingComplete = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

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
        'themeMode': themeMode,
        'notificationsEnabled': notificationsEnabled ? 1 : 0,
        'onboardingComplete': onboardingComplete ? 1 : 0,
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
        themeMode: m['themeMode'] as String? ?? 'system',
        notificationsEnabled: (m['notificationsEnabled'] as int?) != 0,
        onboardingComplete: (m['onboardingComplete'] as int?) == 1,
        createdAt: DateTime.parse(m['createdAt'] as String),
      );
}
