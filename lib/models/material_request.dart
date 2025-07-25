class MaterialRequest {
  final int id;
  final String requestNumber;
  final String requestDate;
  final String dueDate;
  final String? requestReason;
  final String requestBy;
  final String status;
  final String? approvedBy;
  final String? rejectedBy;
  final String createdAt;
  final String updatedAt;
  final List<MaterialRequestItem> items;
  final int? outletId;
  final String? outletName;

  MaterialRequest({
    required this.id,
    required this.requestNumber,
    required this.requestDate,
    required this.dueDate,
    this.requestReason,
    required this.requestBy,
    required this.status,
    this.approvedBy,
    this.rejectedBy,
    required this.createdAt,
    required this.updatedAt,
    required this.items,
    this.outletId,
    this.outletName,
  });

  factory MaterialRequest.fromJson(Map<String, dynamic> json) {
    return MaterialRequest(
      id: json['id'],
      requestNumber: json['request_number'] ?? '',
      requestDate: json['request_date'],
      dueDate: json['due_date'],
      requestReason: json['request_reason'],
      requestBy: json['request_by'],
      status: json['status'],
      approvedBy: json['approved_by'],
      rejectedBy: json['rejected_by'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      items: (json['items'] as List<dynamic>? ?? [])
          .map((item) => MaterialRequestItem.fromJson(item))
          .toList(),
      outletId: json['outlet_id'],
      outletName: json['outlet_name'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'request_number': requestNumber,
      'request_date': requestDate,
      'due_date': dueDate,
      'request_reason': requestReason,
      'request_by': requestBy,
      'status': status,
      'approved_by': approvedBy,
      'rejected_by': rejectedBy,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'items': items.map((item) => item.toJson()).toList(),
      'outlet_id': outletId,
      'outlet_name': outletName,
    };
  }
}

class MaterialRequestItem {
  final int id;
  final int materialRequestId;
  final int itemId;
  final String itemCode;
  final String itemName;
  final int itemQty;
  final String unit;
  final String createdAt;
  final String updatedAt;

  MaterialRequestItem({
    required this.id,
    required this.materialRequestId,
    required this.itemId,
    required this.itemCode,
    required this.itemName,
    required this.itemQty,
    required this.unit,
    required this.createdAt,
    required this.updatedAt,
  });

  factory MaterialRequestItem.fromJson(Map<String, dynamic> json) {
    return MaterialRequestItem(
      id: json['id'],
      materialRequestId: json['material_request_id'],
      itemId: json['item_id'],
      itemCode: json['item_code'],
      itemName: json['item_name'],
      itemQty: json['item_qty'],
      unit: json['unit'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'material_request_id': materialRequestId,
      'item_id': itemId,
      'item_code': itemCode,
      'item_name': itemName,
      'item_qty': itemQty,
      'unit': unit,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}
