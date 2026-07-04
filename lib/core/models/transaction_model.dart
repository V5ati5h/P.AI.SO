class TransactionModel {
  int? id;
  double amount;
  DateTime date;
  String category;
  String? notes;
  String? merchant;
  String type;
  String? paymentMethod;
  String? tags;
  String? referenceNumber;
  bool isArchived;
  DateTime createdAt;

  TransactionModel({
    this.id,
    required this.amount,
    required this.date,
    required this.category,
    this.notes,
    this.merchant,
    required this.type,
    this.paymentMethod,
    this.tags,
    this.referenceNumber,
    this.isArchived = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        'id': id,
        'amount': amount,
        'date': date.toIso8601String(),
        'category': category,
        'notes': notes,
        'merchant': merchant,
        'type': type,
        'paymentMethod': paymentMethod,
        'tags': tags,
        'referenceNumber': referenceNumber,
        'isArchived': isArchived ? 1 : 0,
        'createdAt': createdAt.toIso8601String(),
      };

  factory TransactionModel.fromMap(Map<String, dynamic> m) => TransactionModel(
        id: m['id'] as int?,
        amount: m['amount'] as double,
        date: DateTime.parse(m['date'] as String),
        category: m['category'] as String,
        notes: m['notes'] as String?,
        merchant: m['merchant'] as String?,
        type: m['type'] as String,
        paymentMethod: m['paymentMethod'] as String?,
        tags: m['tags'] as String?,
        referenceNumber: m['referenceNumber'] as String?,
        isArchived: (m['isArchived'] as int) == 1,
        createdAt: DateTime.parse(m['createdAt'] as String),
      );
}
