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
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      requestNumber: json['request_number']?.toString() ?? '',
      requestDate: json['request_date']?.toString() ?? '',
      dueDate: json['due_date']?.toString() ?? '',
      requestReason: json['request_reason']?.toString(),
      requestBy: json['request_by']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      approvedBy: json['approved_by']?.toString(),
      rejectedBy: json['rejected_by']?.toString(),
      createdAt: json['created_at']?.toString() ?? '',
      updatedAt: json['updated_at']?.toString() ?? '',
      items: (json['items'] as List<dynamic>? ?? [])
          .map((item) => MaterialRequestItem.fromJson(item))
          .toList(),
      outletId: json['outlet_id'] is int ? json['outlet_id'] : (json['outlet_id'] != null ? int.tryParse(json['outlet_id'].toString()) : null),
      outletName: json['outlet_name']?.toString(),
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
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      materialRequestId: json['material_request_id'] is int ? json['material_request_id'] : int.tryParse(json['material_request_id'].toString()) ?? 0,
      itemId: json['item_id'] is int ? json['item_id'] : int.tryParse(json['item_id'].toString()) ?? 0,
      itemCode: json['item_code']?.toString() ?? '',
      itemName: json['item_name']?.toString() ?? '',
      itemQty: json['item_qty'] is int ? json['item_qty'] : int.tryParse(json['item_qty'].toString()) ?? 0,
      unit: json['unit']?.toString() ?? '',
      createdAt: json['created_at']?.toString() ?? '',
      updatedAt: json['updated_at']?.toString() ?? '',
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
