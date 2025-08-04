class Transfer {
  final int id;
  final String transferNumber;
  final String transferDate;
  final String fromOutlet;
  final String toOutlet;
  final String status;
  final int totalItems;
  final String totalAmount;
  final String notes;
  final String createdBy;
  final String? approvedBy;
  final String createdAt;
  final String updatedAt;
  final List<TransferItem> items;

  Transfer({
    required this.id,
    required this.transferNumber,
    required this.transferDate,
    required this.fromOutlet,
    required this.toOutlet,
    required this.status,
    required this.totalItems,
    required this.totalAmount,
    required this.notes,
    required this.createdBy,
    this.approvedBy,
    required this.createdAt,
    required this.updatedAt,
    required this.items,
  });

  factory Transfer.fromJson(Map<String, dynamic> json) {
    return Transfer(
      id: json['id'] ?? 0,
      transferNumber: json['transfer_number'] ?? '',
      transferDate: json['transfer_date'] ?? '',
      fromOutlet: json['from_outlet'] ?? '',
      toOutlet: json['to_outlet'] ?? '',
      status: json['status'] ?? '',
      totalItems: json['total_items'] ?? 0,
      totalAmount: json['total_amount'] ?? '0',
      notes: json['notes'] ?? '',
      createdBy: json['created_by'] ?? '',
      approvedBy: json['approved_by'],
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
      items:
          (json['items'] as List<dynamic>?)
              ?.map((item) => TransferItem.fromJson(item))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'transfer_number': transferNumber,
      'transfer_date': transferDate,
      'from_outlet': fromOutlet,
      'to_outlet': toOutlet,
      'status': status,
      'total_items': totalItems,
      'total_amount': totalAmount,
      'notes': notes,
      'created_by': createdBy,
      'approved_by': approvedBy,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'items': items.map((item) => item.toJson()).toList(),
    };
  }

  Transfer copyWith({
    int? id,
    String? transferNumber,
    String? transferDate,
    String? fromOutlet,
    String? toOutlet,
    String? status,
    int? totalItems,
    String? totalAmount,
    String? notes,
    String? createdBy,
    String? approvedBy,
    String? createdAt,
    String? updatedAt,
    List<TransferItem>? items,
  }) {
    return Transfer(
      id: id ?? this.id,
      transferNumber: transferNumber ?? this.transferNumber,
      transferDate: transferDate ?? this.transferDate,
      fromOutlet: fromOutlet ?? this.fromOutlet,
      toOutlet: toOutlet ?? this.toOutlet,
      status: status ?? this.status,
      totalItems: totalItems ?? this.totalItems,
      totalAmount: totalAmount ?? this.totalAmount,
      notes: notes ?? this.notes,
      createdBy: createdBy ?? this.createdBy,
      approvedBy: approvedBy ?? this.approvedBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      items: items ?? this.items,
    );
  }
}

class TransferItem {
  final int id;
  final int transferId;
  final String itemCode;
  final String itemName;
  final int quantity;
  final String unit;
  final String unitPrice;
  final String total;

  TransferItem({
    required this.id,
    required this.transferId,
    required this.itemCode,
    required this.itemName,
    required this.quantity,
    required this.unit,
    required this.unitPrice,
    required this.total,
  });

  factory TransferItem.fromJson(Map<String, dynamic> json) {
    return TransferItem(
      id: json['id'] ?? 0,
      transferId: json['transfer_id'] ?? 0,
      itemCode: json['item_code'] ?? '',
      itemName: json['item_name'] ?? '',
      quantity: json['quantity'] ?? 0,
      unit: json['unit'] ?? '',
      unitPrice: json['unit_price'] ?? '0',
      total: json['total'] ?? '0',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'transfer_id': transferId,
      'item_code': itemCode,
      'item_name': itemName,
      'quantity': quantity,
      'unit': unit,
      'unit_price': unitPrice,
      'total': total,
    };
  }
}
