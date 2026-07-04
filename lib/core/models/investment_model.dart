class InvestmentModel {
  int? id;
  String name;
  double amount;
  DateTime date;
  String type;
  String? notes;
  DateTime createdAt;

  InvestmentModel({
    this.id,
    required this.name,
    required this.amount,
    required this.date,
    required this.type,
    this.notes,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'amount': amount,
        'date': date.toIso8601String(),
        'type': type,
        'notes': notes,
        'createdAt': createdAt.toIso8601String(),
      };

  factory InvestmentModel.fromMap(Map<String, dynamic> m) => InvestmentModel(
        id: m['id'] as int?,
        name: m['name'] as String,
        amount: m['amount'] as double,
        date: DateTime.parse(m['date'] as String),
        type: m['type'] as String,
        notes: m['notes'] as String?,
        createdAt: DateTime.parse(m['createdAt'] as String),
      );
}
