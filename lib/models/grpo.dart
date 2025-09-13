class PurchaseOrder {
  final int id;
  final String noPo;
  final String date;
  final String supplier;
  final String status;
  final String? shipper;
  final String createdAt;
  final String updatedAt;
  final List<POItem> items;

  PurchaseOrder({
    required this.id,
    required this.noPo,
    required this.date,
    required this.supplier,
    required this.status,
    required this.shipper,
    required this.createdAt,
    required this.updatedAt,
    required this.items,
  });

  factory PurchaseOrder.fromJson(Map<String, dynamic> json) {
    return PurchaseOrder(
      id: json['id'],
      noPo: json['no_po'],
      date: json['date'],
      supplier: json['supplier'],
      status: json['status'],
      shipper: json['shipped_by'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      items: (json['items'] as List)
          .map((item) => POItem.fromJson(item))
          .toList(),
    );
  }
}

class POItem {
  final int id;
  final String purchaseOrderId;
  final String itemCode;
  final String itemName;
  final String qty;
  final String unit;
  final String createdAt;
  final String updatedAt;

  POItem({
    required this.id,
    required this.purchaseOrderId,
    required this.itemCode,
    required this.itemName,
    required this.qty,
    required this.unit,
    required this.createdAt,
    required this.updatedAt,
  });

  factory POItem.fromJson(Map<String, dynamic> json) {
    return POItem(
      id: json['id'],
      purchaseOrderId: json['purchase_order_id'],
      itemCode: json['item_code'],
      itemName: json['item_name'],
      qty: json['qty'],
      unit: json['unit'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }
}
