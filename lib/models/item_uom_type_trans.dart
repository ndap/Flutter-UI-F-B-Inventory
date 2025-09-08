import 'uom.dart';
import 'transaction_type.dart';

class ItemUoMTypeTransModel {
  final String iutTransId;
  final String uomId;
  final String itemId;
  final String transactionTypeId;
  final bool? isActive;
  final String? createdAt;
  final String? updatedAt;

  // Nested objects
  final UomModel? uom;
  final TransactionTypeModel? transactionType;

  ItemUoMTypeTransModel({
    required this.iutTransId,
    required this.uomId,
    required this.itemId,
    required this.transactionTypeId,
    this.isActive,
    this.createdAt,
    this.updatedAt,
    this.uom,
    this.transactionType,
  });

  factory ItemUoMTypeTransModel.fromJson(Map<String, dynamic> json) {
    return ItemUoMTypeTransModel(
      iutTransId: json['iut_trans_id']?.toString() ?? '',
      uomId: json['uom_id']?.toString() ?? '',
      itemId: json['item_id']?.toString() ?? '',
      transactionTypeId: json['transaction_type_id']?.toString() ?? '',
      isActive: json['isActive'] is bool
          ? json['isActive']
          : (json['isActive']?.toString().toLowerCase() == 'true' ||
                json['isActive'] == 1),
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
      uom: json['uom'] != null ? UomModel.fromJson(json['uom']) : null,
      transactionType: json['transaction_type'] != null
          ? TransactionTypeModel.fromJson(json['transaction_type'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'iut_trans_id': iutTransId,
      'uom_id': uomId,
      'item_id': itemId,
      'transaction_type_id': transactionTypeId,
      if (isActive != null) 'isActive': isActive,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (uom != null) 'uom': uom!.toJson(),
      if (transactionType != null)
        'transaction_type': transactionType!.toJson(),
    };
  }

  ItemUoMTypeTransModel copyWith({
    String? iutTransId,
    String? uomId,
    String? itemId,
    String? transactionTypeId,
    bool? isActive,
    String? createdAt,
    String? updatedAt,
    UomModel? uom,
    TransactionTypeModel? transactionType,
  }) {
    return ItemUoMTypeTransModel(
      iutTransId: iutTransId ?? this.iutTransId,
      uomId: uomId ?? this.uomId,
      itemId: itemId ?? this.itemId,
      transactionTypeId: transactionTypeId ?? this.transactionTypeId,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      uom: uom ?? this.uom,
      transactionType: transactionType ?? this.transactionType,
    );
  }
}
