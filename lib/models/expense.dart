class ExpenseModel {
  final String expenseId;
  final String expenseName;
  final String? createdAt;
  final String? updatedAt;

  ExpenseModel({
    required this.expenseId,
    required this.expenseName,
    this.createdAt,
    this.updatedAt,
  });

  factory ExpenseModel.fromJson(Map<String, dynamic> json) {
    return ExpenseModel(
      expenseId: json['expense_id']?.toString() ?? '',
      expenseName: json['expense_name']?.toString() ?? '',
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'expense_id': expenseId,
      'expense_name': expenseName,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    };
  }

  ExpenseModel copyWith({
    String? expenseId,
    String? expenseName,
    String? createdAt,
    String? updatedAt,
  }) {
    return ExpenseModel(
      expenseId: expenseId ?? this.expenseId,
      expenseName: expenseName ?? this.expenseName,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
