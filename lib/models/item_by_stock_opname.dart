class Item {
  final String itemId;
  final String? itemCode;
  final String itemName;
  final bool isActive;
  final Map<String, dynamic>? uomTypeTrans;
  final String? createdAt;
  final String? updatedAt;

  Item({
    required this.itemId,
    this.itemCode,
    required this.itemName,
    required this.isActive,
    this.uomTypeTrans,
    this.createdAt,
    this.updatedAt,
  });

  factory Item.fromJson(Map<String, dynamic> json) {
    return Item(
      itemId: json['item_id'] ?? '',
      itemCode: json['item_code'],
      itemName: json['item_name'] ?? '',
      isActive: json['isActive'] ?? false,
      uomTypeTrans: json['uom_type_trans'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'item_id': itemId,
      'item_code': itemCode,
      'item_name': itemName,
      'isActive': isActive,
      'uom_type_trans': uomTypeTrans,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}