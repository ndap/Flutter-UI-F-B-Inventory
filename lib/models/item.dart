class ItemModel {
  final String itemId;
  final String itemName;
  final String? uomId;
  final String? uomName;
  final bool? isActive;
  final String? createdAt;
  final String? updatedAt;
  final bool hasUomConfig;
  final bool hasTransactionType;

  ItemModel({
    required this.itemId,
    required this.itemName,
    this.uomId,
    this.uomName,
    this.isActive,
    this.createdAt,
    this.updatedAt,
    this.hasUomConfig = false,
    this.hasTransactionType = false,
  });

  factory ItemModel.fromJson(Map<String, dynamic> json) {
    final uomJson = json['uom'];
    final uomTypeTrans =
        json['uom_type_trans'] ??
        json['uom_type_transaction'] ??
        json['item_uom_type_trans'] ??
        json['uom_type_trans_id'];
    // Cek konfigurasi dengan heuristik: jika ada uom (obj atau id) dan ada uom_type_trans (obj atau id)
    final hasUom =
        (uomJson is Map<String, dynamic>) || (json['uom_id'] != null);
    final hasTrans = (uomTypeTrans != null);

    return ItemModel(
      itemId: json['item_id']?.toString() ?? '',
      itemName: json['item_name']?.toString() ?? '',
      uomId: (uomJson is Map<String, dynamic>)
          ? (uomJson['uom_id']?.toString())
          : (json['uom_id']?.toString()),
      uomName: (uomJson is Map<String, dynamic>)
          ? (uomJson['uom_name']?.toString())
          : null,
      isActive: json['isActive'] is bool
          ? json['isActive']
          : (json['isActive']?.toString().toLowerCase() == 'true' ||
                json['isActive'] == 1),
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
      hasUomConfig: hasUom,
      hasTransactionType: hasTrans,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'item_id': itemId,
      'item_name': itemName,
      if (uomId != null) 'uom_id': uomId,
      if (isActive != null) 'isActive': isActive,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    };
  }

  ItemModel copyWith({
    String? itemId,
    String? itemName,
    String? uomId,
    String? uomName,
    bool? isActive,
    String? createdAt,
    String? updatedAt,
    bool? hasUomConfig,
    bool? hasTransactionType,
  }) {
    return ItemModel(
      itemId: itemId ?? this.itemId,
      itemName: itemName ?? this.itemName,
      uomId: uomId ?? this.uomId,
      uomName: uomName ?? this.uomName,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      hasUomConfig: hasUomConfig ?? this.hasUomConfig,
      hasTransactionType: hasTransactionType ?? this.hasTransactionType,
    );
  }
}
