class StockOpname {
  final int id;
  final String opnameNumber;
  final String opnameDate;
  final String outletName;
  final String status;
  final int totalItems;
  final int totalVariance;
  final String totalVarianceAmount;
  final String notes;
  final String createdBy;
  final String? approvedBy;
  final String createdAt;
  final String updatedAt;
  final List<StockOpnameItem> items;

  StockOpname({
    required this.id,
    required this.opnameNumber,
    required this.opnameDate,
    required this.outletName,
    required this.status,
    required this.totalItems,
    required this.totalVariance,
    required this.totalVarianceAmount,
    required this.notes,
    required this.createdBy,
    this.approvedBy,
    required this.createdAt,
    required this.updatedAt,
    required this.items,
  });

  factory StockOpname.fromJson(Map<String, dynamic> json) {
    return StockOpname(
      id: json['id'] ?? 0,
      opnameNumber: json['opname_number'] ?? '',
      opnameDate: json['opname_date'] ?? '',
      outletName: json['outlet_name'] ?? '',
      status: json['status'] ?? '',
      totalItems: json['total_items'] ?? 0,
      totalVariance: json['total_variance'] ?? 0,
      totalVarianceAmount: json['total_variance_amount'] ?? '0',
      notes: json['notes'] ?? '',
      createdBy: json['created_by'] ?? '',
      approvedBy: json['approved_by'],
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
      items:
          (json['items'] as List<dynamic>?)
              ?.map((item) => StockOpnameItem.fromJson(item))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'opname_number': opnameNumber,
      'opname_date': opnameDate,
      'outlet_name': outletName,
      'status': status,
      'total_items': totalItems,
      'total_variance': totalVariance,
      'total_variance_amount': totalVarianceAmount,
      'notes': notes,
      'created_by': createdBy,
      'approved_by': approvedBy,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'items': items.map((item) => item.toJson()).toList(),
    };
  }
}

class StockOpnameItem {
  final int id;
  final int stockOpnameId;
  final String itemCode;
  final String itemName;
  final int systemQty;
  final int actualQty;
  final int varianceQty;
  final String unitPrice;
  final String varianceAmount;
  final String unit;
  final String notes;

  StockOpnameItem({
    required this.id,
    required this.stockOpnameId,
    required this.itemCode,
    required this.itemName,
    required this.systemQty,
    required this.actualQty,
    required this.varianceQty,
    required this.unitPrice,
    required this.varianceAmount,
    required this.unit,
    required this.notes,
  });

  factory StockOpnameItem.fromJson(Map<String, dynamic> json) {
    return StockOpnameItem(
      id: json['id'] ?? 0,
      stockOpnameId: json['stock_opname_id'] ?? 0,
      itemCode: json['item_code'] ?? '',
      itemName: json['item_name'] ?? '',
      systemQty: json['system_qty'] ?? 0,
      actualQty: json['actual_qty'] ?? 0,
      varianceQty: json['variance_qty'] ?? 0,
      unitPrice: json['unit_price'] ?? '0',
      varianceAmount: json['variance_amount'] ?? '0',
      unit: json['unit'] ?? '',
      notes: json['notes'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'stock_opname_id': stockOpnameId,
      'item_code': itemCode,
      'item_name': itemName,
      'system_qty': systemQty,
      'actual_qty': actualQty,
      'variance_qty': varianceQty,
      'unit_price': unitPrice,
      'variance_amount': varianceAmount,
      'unit': unit,
      'notes': notes,
    };
  }
}
