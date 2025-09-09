class TransactionTypeModel {
  final String transactionTypeId;
  final String transactionTypeName;
  final bool? isActive;
  final String? createdAt;
  final String? updatedAt;

  TransactionTypeModel({
    required this.transactionTypeId,
    required this.transactionTypeName,
    this.isActive,
    this.createdAt,
    this.updatedAt,
  });

  factory TransactionTypeModel.fromJson(Map<String, dynamic> json) {
    return TransactionTypeModel(
      transactionTypeId: json['transaction_type_id']?.toString() ?? '',
      transactionTypeName:
          json['transaction_type_name']?.toString() ??
          json['type_name']?.toString() ??
          '',
      isActive: json['isActive'] is bool
          ? json['isActive']
          : (json['isActive']?.toString().toLowerCase() == 'true' ||
                json['isActive'] == 1),
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'transaction_type_id': transactionTypeId,
      'transaction_type_name': transactionTypeName,
      'type_name': transactionTypeName, // For backend compatibility
      if (isActive != null) 'isActive': isActive,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    };
  }

  TransactionTypeModel copyWith({
    String? transactionTypeId,
    String? transactionTypeName,
    bool? isActive,
    String? createdAt,
    String? updatedAt,
  }) {
    return TransactionTypeModel(
      transactionTypeId: transactionTypeId ?? this.transactionTypeId,
      transactionTypeName: transactionTypeName ?? this.transactionTypeName,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
