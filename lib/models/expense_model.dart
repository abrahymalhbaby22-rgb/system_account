class Expense {
  final String? id;
  final String category;
  final String description;
  final double amount;
  final String paymentMethod;
  final DateTime expenseDate;
  final String? attachmentPath;
  final String? notes;
  final DateTime createdAt;
  final DateTime? updatedAt;

  Expense({
    this.id,
    required this.category,
    required this.description,
    required this.amount,
    this.paymentMethod = 'cash',
    required this.expenseDate,
    this.attachmentPath,
    this.notes,
    required this.createdAt,
    this.updatedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category': category,
      'description': description,
      'amount': amount,
      'paymentMethod': paymentMethod,
      'expenseDate': expenseDate.toIso8601String(),
      'attachmentPath': attachmentPath,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: json['id'],
      category: json['category'],
      description: json['description'],
      amount: (json['amount'] as num).toDouble(),
      paymentMethod: json['paymentMethod'],
      expenseDate: DateTime.parse(json['expenseDate']),
      attachmentPath: json['attachmentPath'],
      notes: json['notes'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
    );
  }
}
