class IncomeModel {
  int? id;
  double amount;
  String source;
  DateTime date;
  String? notes;
  bool isRecurring;
  int? salaryDay;
  DateTime createdAt;

  IncomeModel({
    this.id,
    required this.amount,
    required this.source,
    required this.date,
    this.notes,
    this.isRecurring = false,
    this.salaryDay,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        'id': id,
        'amount': amount,
        'source': source,
        'date': date.toIso8601String(),
        'notes': notes,
        'isRecurring': isRecurring ? 1 : 0,
        'salaryDay': salaryDay,
        'createdAt': createdAt.toIso8601String(),
      };

  factory IncomeModel.fromMap(Map<String, dynamic> m) => IncomeModel(
        id: m['id'] as int?,
        amount: m['amount'] as double,
        source: m['source'] as String,
        date: DateTime.parse(m['date'] as String),
        notes: m['notes'] as String?,
        isRecurring: (m['isRecurring'] as int) == 1,
        salaryDay: m['salaryDay'] as int?,
        createdAt: DateTime.parse(m['createdAt'] as String),
      );
}
