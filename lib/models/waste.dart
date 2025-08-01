class Waste {
  final int id;
  final String wasteNumber;
  final String wasteDate;
  final String outletName;
  final String status;
  final int totalItems;
  final String totalAmount;
  final String wasteType;
  final String notes;
  final String createdBy;
  final String? approvedBy;
  final String createdAt;
  final String updatedAt;
  final List<WasteItem> items;

  Waste({
    required this.id,
    required this.wasteNumber,
    required this.wasteDate,
    required this.outletName,
    required this.status,
    required this.totalItems,
    required this.totalAmount,
    required this.wasteType,
    required this.notes,
    required this.createdBy,
    this.approvedBy,
    required this.createdAt,
    required this.updatedAt,
    required this.items,
  });

  factory Waste.fromJson(Map<String, dynamic> json) {
    return Waste(
      id: json['id'] ?? 0,
      wasteNumber: json['waste_number'] ?? '',
      wasteDate: json['waste_date'] ?? '',
      outletName: json['outlet_name'] ?? '',
      status: json['status'] ?? '',
      totalItems: json['total_items'] ?? 0,
      totalAmount: json['total_amount'] ?? '0',
      wasteType: json['waste_type'] ?? '',
      notes: json['notes'] ?? '',
      createdBy: json['created_by'] ?? '',
      approvedBy: json['approved_by'],
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
      items:
          (json['items'] as List<dynamic>?)
              ?.map((item) => WasteItem.fromJson(item))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'waste_number': wasteNumber,
      'waste_date': wasteDate,
      'outlet_name': outletName,
      'status': status,
      'total_items': totalItems,
      'total_amount': totalAmount,
      'waste_type': wasteType,
      'notes': notes,
      'created_by': createdBy,
      'approved_by': approvedBy,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'items': items.map((item) => item.toJson()).toList(),
    };
  }
}

class WasteItem {
  final int id;
  final int wasteId;
  final String itemCode;
  final String itemName;
  final int quantity;
  final String unit;
  final String unitPrice;
  final String total;
  final String reason;
  final String disposalMethod;

  WasteItem({
    required this.id,
    required this.wasteId,
    required this.itemCode,
    required this.itemName,
    required this.quantity,
    required this.unit,
    required this.unitPrice,
    required this.total,
    required this.reason,
    required this.disposalMethod,
  });

  factory WasteItem.fromJson(Map<String, dynamic> json) {
    return WasteItem(
      id: json['id'] ?? 0,
      wasteId: json['waste_id'] ?? 0,
      itemCode: json['item_code'] ?? '',
      itemName: json['item_name'] ?? '',
      quantity: json['quantity'] ?? 0,
      unit: json['unit'] ?? '',
      unitPrice: json['unit_price'] ?? '0',
      total: json['total'] ?? '0',
      reason: json['reason'] ?? '',
      disposalMethod: json['disposal_method'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'waste_id': wasteId,
      'item_code': itemCode,
      'item_name': itemName,
      'quantity': quantity,
      'unit': unit,
      'unit_price': unitPrice,
      'total': total,
      'reason': reason,
      'disposal_method': disposalMethod,
    };
  }
}
