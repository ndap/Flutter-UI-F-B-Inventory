import 'package:haus/utils/number_utils.dart';
import 'package:intl/intl.dart';

class DirectPurchase {
  final int? id;
  final String userId;
  final String purchaseDate;
  final String supplier;
  final String expenseType;
  final String? notes;
  final String totalAmount;
  final String status;
  final List<DirectPurchaseItem> items;
  final DateTime createdAt;
  final DateTime updatedAt;
  final Map<String, dynamic>? user;
  final String? remarks;
  final String? no;
  final Map<String, dynamic>? approvedByUser;
  final Map<String, dynamic>? rejectedByUser;

  DirectPurchase({
    this.id,
    required this.userId,
    required this.purchaseDate,
    required this.supplier,
    required this.expenseType,
    this.notes,
    required this.totalAmount,
    required this.status,
    required this.items,
    required this.createdAt,
    required this.updatedAt,
    this.user,
    this.remarks,
    this.no,
    this.approvedByUser,
    this.rejectedByUser,
  });

  factory DirectPurchase.fromJson(Map<String, dynamic> json) {
    return DirectPurchase(
      id: json['id'],
      userId: json['user_id'].toString(),
      purchaseDate: json['purchase_date'],
      supplier: json['supplier'],
      expenseType: json['expense_type'],
      notes: json['notes'],
      totalAmount: json['total_amount'].toString(),
      status: json['status'],
      items: (json['items'] as List?)
              ?.map((item) => DirectPurchaseItem.fromJson(item))
              .toList() ?? [],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      user: json['user'],
      remarks: json['remarks'],
      no: json['no'],
      approvedByUser: json['approved_by_user'],
      rejectedByUser: json['rejected_by_user'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'purchase_date': purchaseDate,
      'supplier': supplier,
      'expense_type': expenseType,
      'notes': notes,
      'total_amount': totalAmount,
      'status': status,
      'items': items.map((item) => item.toJson()).toList(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'user': user,
      'remarks': remarks,
      'no': no,
      'approved_by_user': approvedByUser,
      'rejected_by_user': rejectedByUser,
    };
  }

  DirectPurchase copyWith({
    int? id,
    String? userId,
    String? purchaseDate,
    String? supplier,
    String? expenseType,
    String? notes,
    String? totalAmount,
    String? status,
    List<DirectPurchaseItem>? items,
    DateTime? createdAt,
    DateTime? updatedAt,
    Map<String, dynamic>? user,
    String? remarks,
    String? no,
    Map<String, dynamic>? approvedByUser,
    Map<String, dynamic>? rejectedByUser,
  }) {
    return DirectPurchase(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      supplier: supplier ?? this.supplier,
      expenseType: expenseType ?? this.expenseType,
      notes: notes ?? this.notes,
      totalAmount: totalAmount ?? this.totalAmount,
      status: status ?? this.status,
      items: items ?? this.items,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      user: user ?? this.user,
      remarks: remarks ?? this.remarks,
      no: no ?? this.no,
      approvedByUser: approvedByUser ?? this.approvedByUser,
      rejectedByUser: rejectedByUser ?? this.rejectedByUser,
    );
  }

  @override
  String toString() {
    return 'DirectPurchase{id: $id, supplier: $supplier, purchaseDate: $purchaseDate, status: $status}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is DirectPurchase &&
        other.id == id &&
        other.userId == userId &&
        other.purchaseDate == purchaseDate &&
        other.supplier == supplier &&
        other.expenseType == expenseType &&
        other.notes == notes &&
        other.totalAmount == totalAmount &&
        other.status == status;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        userId.hashCode ^
        purchaseDate.hashCode ^
        supplier.hashCode ^
        expenseType.hashCode ^
        notes.hashCode ^
        totalAmount.hashCode ^
        status.hashCode;
  }

  double getTotalAmountAsDouble() {
    return NumberUtils.parseDouble(totalAmount);
  }

  String getFormattedTotalAmount() {
    return NumberUtils.formatCurrency(totalAmount);
  }

  String getFormattedPurchaseDate() {
    try {
      final date = DateTime.parse(purchaseDate);
      return DateFormat('dd MMM yyyy').format(date);
    } catch (e) {
      return purchaseDate;
    }
  }

  String calculateTotalFromItems() {
    double total = 0;
    for (var item in items) {
      total += item.getTotalAsDouble();
    }
    return total.toString();
  }
}

class DirectPurchaseItem {
  final int? id;
  final String directPurchaseId;
  final String itemName;
  final String description;
  final String quantity; // String agar aman untuk jumlah besar
  final String? unit;
  final String unitPrice; // String agar aman untuk nominal besar
  final String total; // String agar aman untuk nominal besar
  final String? purchaseProof;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  DirectPurchaseItem({
    this.id,
    required this.directPurchaseId,
    required this.itemName,
    required this.description,
    required this.quantity,
    required this.unit,
    required this.unitPrice,
    required this.total,
    this.purchaseProof,
    this.createdAt,
    this.updatedAt,
  });

  factory DirectPurchaseItem.fromJson(Map<String, dynamic> json) {
    return DirectPurchaseItem(
      id: json['id'],
      directPurchaseId: json['direct_purchase_id']?.toString() ?? '',
      itemName: json['item_name'] ?? '',
      description: json['description'] ?? '',
      quantity: json['quantity']?.toString() ?? '0',
      unit: json['unit'] ?? '',
      unitPrice: json['unit_price']?.toString() ?? '0',
      total: json['total']?.toString() ?? '0',
      purchaseProof: json['purchase_proof'],
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
    );
  }

  String calculateTotal() {
    double price = NumberUtils.parseDouble(unitPrice);
    double qty = NumberUtils.parseDouble(quantity);
    return (price * qty).toString();
  }

  double getTotalAsDouble() {
    return NumberUtils.parseDouble(total);
  }

  double getUnitPriceAsDouble() {
    return NumberUtils.parseDouble(unitPrice);
  }

  double getQuantityAsDouble() {
    return NumberUtils.parseDouble(quantity);
  }

  String getFormattedTotal() {
    return NumberUtils.formatCurrency(total);
  }

  String getFormattedUnitPrice() {
    return NumberUtils.formatCurrency(unitPrice);
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'direct_purchase_id': directPurchaseId,
      'item_name': itemName,
      'description': description,
      'quantity': quantity,
      'unit': unit,
      'unit_price': unitPrice,
      'total': total,
      'purchase_proof': purchaseProof,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  DirectPurchaseItem copyWith({
    int? id,
    String? directPurchaseId,
    String? itemName,
    String? description,
    String? quantity,
    String? unit,
    String? unitPrice,
    String? total,
    String? purchaseProof,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return DirectPurchaseItem(
      id: id ?? this.id,
      directPurchaseId: directPurchaseId ?? this.directPurchaseId,
      itemName: itemName ?? this.itemName,
      description: description ?? this.description,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      unitPrice: unitPrice ?? this.unitPrice,
      total: total ?? this.total,
      purchaseProof: purchaseProof ?? this.purchaseProof,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'DirectPurchaseItem{id: $id, itemName: $itemName, quantity: $quantity, total: $total}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is DirectPurchaseItem &&
        other.id == id &&
        other.directPurchaseId == directPurchaseId &&
        other.itemName == itemName &&
        other.description == description &&
        other.quantity == quantity &&
        other.unitPrice == unitPrice &&
        other.total == total &&
        other.purchaseProof == purchaseProof;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        directPurchaseId.hashCode ^
        itemName.hashCode ^
        description.hashCode ^
        quantity.hashCode ^
        unitPrice.hashCode ^
        total.hashCode ^
        purchaseProof.hashCode;
  }
}