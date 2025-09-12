import 'item_uom_type_trans.dart';

class ItemModel {
  final String itemId;
  final String itemName;
  final String? itemCode;
  final bool? isActive;
  final String? createdAt;
  final String? updatedAt;
  final List<ItemUoMTypeTransModel>? uomTypeTrans;

  ItemModel({
    required this.itemId,
    required this.itemName,
    this.itemCode,
    this.isActive,
    this.createdAt,
    this.updatedAt,
    this.uomTypeTrans,
  });

  factory ItemModel.fromJson(Map<String, dynamic> json) {
    List<ItemUoMTypeTransModel>? uomTypeTransList;

    // Handle uom_type_trans data
    if (json['uom_type_trans'] != null) {
      if (json['uom_type_trans'] is List) {
        uomTypeTransList = (json['uom_type_trans'] as List)
            .map((e) => ItemUoMTypeTransModel.fromJson(e))
            .toList();
      } else if (json['uom_type_trans'] is Map) {
        uomTypeTransList = [
          ItemUoMTypeTransModel.fromJson(json['uom_type_trans']),
        ];
      }
    }

    return ItemModel(
      itemId: json['item_id']?.toString() ?? '',
      itemName: json['item_name']?.toString() ?? '',
      itemCode: json['item_code']?.toString(),
      isActive: json['isActive'] is bool
          ? json['isActive']
          : (json['isActive']?.toString().toLowerCase() == 'true' ||
                json['isActive'] == 1),
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
      uomTypeTrans: uomTypeTransList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'item_id': itemId,
      'item_name': itemName,
      if (itemCode != null) 'item_code': itemCode,
      if (isActive != null) 'isActive': isActive,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (uomTypeTrans != null)
        'uom_type_trans': uomTypeTrans!.map((e) => e.toJson()).toList(),
    };
  }

  ItemModel copyWith({
    String? itemId,
    String? itemName,
    String? itemCode,
    bool? isActive,
    String? createdAt,
    String? updatedAt,
    List<ItemUoMTypeTransModel>? uomTypeTrans,
  }) {
    return ItemModel(
      itemId: itemId ?? this.itemId,
      itemName: itemName ?? this.itemName,
      itemCode: itemCode ?? this.itemCode,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      uomTypeTrans: uomTypeTrans ?? this.uomTypeTrans,
    );
  }

  // Helper methods untuk backward compatibility
  String? get uomId {
    // Return first UoM ID if available
    if (uomTypeTrans != null && uomTypeTrans!.isNotEmpty) {
      return uomTypeTrans!.first.uomId;
    }
    return null;
  }

  String? get uomName {
    // Return first UoM name if available
    if (uomTypeTrans != null && uomTypeTrans!.isNotEmpty) {
      return uomTypeTrans!.first.uom?.uomName;
    }
    return null;
  }

  bool get hasUomConfig {
    return uomTypeTrans != null && uomTypeTrans!.isNotEmpty;
  }

  bool get hasTransactionType {
    return uomTypeTrans != null && uomTypeTrans!.isNotEmpty;
  }

  // Get UoM for specific transaction type
  String? getUomIdForTransactionType(String transactionTypeId) {
    if (uomTypeTrans == null) return null;

    for (var config in uomTypeTrans!) {
      if (config.transactionTypeId == transactionTypeId) {
        return config.uomId;
      }
    }
    return null;
  }

  String? getUomNameForTransactionType(String transactionTypeId) {
    if (uomTypeTrans == null) return null;

    for (var config in uomTypeTrans!) {
      if (config.transactionTypeId == transactionTypeId) {
        return config.uom?.uomName;
      }
    }
    return null;
  }

  // Get all available transaction types for this item
  List<String> getAvailableTransactionTypes() {
    if (uomTypeTrans == null) return [];

    return uomTypeTrans!.map((config) => config.transactionTypeId).toList();
  }
}
