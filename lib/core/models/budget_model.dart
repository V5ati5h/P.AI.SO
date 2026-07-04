class BudgetModel {
  int? id;
  String name;
  String category;
  double limit;
  double spent;
  int month;
  int year;
  DateTime createdAt;

  BudgetModel({
    this.id,
    required this.name,
    required this.category,
    required this.limit,
    this.spent = 0,
    required this.month,
    required this.year,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  double get remaining => limit - spent;
  double get percentage => limit > 0 ? (spent / limit) * 100 : 0;
  bool get isOverspent => spent > limit;

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'category': category,
        'budget_limit': limit,
        'spent': spent,
        'month': month,
        'year': year,
        'createdAt': createdAt.toIso8601String(),
      };

  factory BudgetModel.fromMap(Map<String, dynamic> m) => BudgetModel(
        id: m['id'] as int?,
        name: m['name'] as String,
        category: m['category'] as String,
        limit: m['budget_limit'] as double,
        spent: m['spent'] as double,
        month: m['month'] as int,
        year: m['year'] as int,
        createdAt: DateTime.parse(m['createdAt'] as String),
      );
}
