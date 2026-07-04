class ReminderModel {
  int? id;
  String name;
  double amount;
  DateTime dueDate;
  String category;
  String? notes;
  bool isPaid;
  String repeat;
  bool notificationsEnabled;
  DateTime createdAt;

  ReminderModel({
    this.id,
    required this.name,
    required this.amount,
    required this.dueDate,
    required this.category,
    this.notes,
    this.isPaid = false,
    this.repeat = 'none',
    this.notificationsEnabled = true,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'amount': amount,
        'dueDate': dueDate.toIso8601String(),
        'category': category,
        'notes': notes,
        'isPaid': isPaid ? 1 : 0,
        'repeat': repeat,
        'notificationsEnabled': notificationsEnabled ? 1 : 0,
        'createdAt': createdAt.toIso8601String(),
      };

  factory ReminderModel.fromMap(Map<String, dynamic> m) => ReminderModel(
        id: m['id'] as int?,
        name: m['name'] as String,
        amount: m['amount'] as double,
        dueDate: DateTime.parse(m['dueDate'] as String),
        category: m['category'] as String,
        notes: m['notes'] as String?,
        isPaid: (m['isPaid'] as int) == 1,
        repeat: m['repeat'] as String,
        notificationsEnabled: (m['notificationsEnabled'] as int) == 1,
        createdAt: DateTime.parse(m['createdAt'] as String),
      );
}
