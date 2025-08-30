import 'package:haus/utils/number_utils.dart';
import 'package:intl/intl.dart';

class DirectPurchase {
  final String? directPurchaseId;
  final String purchaseDate;
  final String purchaseStoreName;
  final Expense? expense;
  final DirectPurchaseStoreLocation? storeLocation;
  final String? createdBy;
  final String totalDirPurch;
  final String? notes;
  final String status;
  final bool isInterface;
  final List<DirectPurchaseDetail> details;
  final Attachment? attachment;
  final String? approvedAmBy;
  final String? approvedAmAt;
  final String? approvedScmBy;
  final String? approvedScmAt;
  final String? approvedAccBy;
  final String? approvedAccAt;
  final String? rejectedById;
  final String? rejectedAt;

  DirectPurchase({
    this.directPurchaseId,
    required this.purchaseDate,
    required this.purchaseStoreName,
    this.expense,
    this.storeLocation,
    this.createdBy,
    required this.totalDirPurch,
    this.notes,
    required this.status,
    required this.isInterface,
    required this.details,
    this.attachment,
    this.approvedAmBy,
    this.approvedAmAt,
    this.approvedScmBy,
    this.approvedScmAt,
    this.approvedAccBy,
    this.approvedAccAt,
    this.rejectedById,
    this.rejectedAt,
  });

  factory DirectPurchase.fromJson(Map<String, dynamic> json) {
    return DirectPurchase(
      directPurchaseId: json['direct_purchase_id'],
      purchaseDate: json['purchase_date'] ?? '',
      purchaseStoreName: json['purchase_store_name'] ?? '',
      expense: json['expense'] != null
          ? Expense.fromJson(json['expense'])
          : null,
      storeLocation: json['store_location'] != null
          ? DirectPurchaseStoreLocation.fromJson(json['store_location'])
          : null,
      createdBy: json['created_by'],
      totalDirPurch: json['total_dir_purch']?.toString() ?? '0',
      notes: json['notes'],
      status: json['status'] ?? '',
      isInterface: json['isInterface'] ?? false,
      details:
          (json['details'] as List?)
              ?.map((item) => DirectPurchaseDetail.fromJson(item))
              .toList() ??
          [],
      attachment: json['attachment'] != null
          ? Attachment.fromJson(json['attachment'])
          : null,
      approvedAmBy: json['approved_am_by'],
      approvedAmAt: json['approved_am_at'],
      approvedScmBy: json['approved_scm_by'],
      approvedScmAt: json['approved_scm_at'],
      approvedAccBy: json['approved_acc_by'],
      approvedAccAt: json['approved_acc_at'],
      rejectedById: json['rejected_by_id'],
      rejectedAt: json['rejected_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'direct_purchase_id': directPurchaseId,
      'purchase_date': purchaseDate,
      'purchase_store_name': purchaseStoreName,
      'expense': expense?.toJson(),
      'store_location': storeLocation?.toJson(),
      'created_by': createdBy,
      'total_dir_purch': totalDirPurch,
      'notes': notes,
      'status': status,
      'isInterface': isInterface,
      'details': details.map((item) => item.toJson()).toList(),
      'attachment': attachment?.toJson(),
      'approved_am_by': approvedAmBy,
      'approved_am_at': approvedAmAt,
      'approved_scm_by': approvedScmBy,
      'approved_scm_at': approvedScmAt,
      'approved_acc_by': approvedAccBy,
      'approved_acc_at': approvedAccAt,
      'rejected_by_id': rejectedById,
      'rejected_at': rejectedAt,
    };
  }

  DirectPurchase copyWith({
    String? directPurchaseId,
    String? purchaseDate,
    String? purchaseStoreName,
    Expense? expense,
    DirectPurchaseStoreLocation? storeLocation,
    String? createdBy,
    String? totalDirPurch,
    String? notes,
    String? status,
    bool? isInterface,
    List<DirectPurchaseDetail>? details,
    Attachment? attachment,
    String? approvedAmBy,
    String? approvedAmAt,
    String? approvedScmBy,
    String? approvedScmAt,
    String? approvedAccBy,
    String? approvedAccAt,
    String? rejectedById,
    String? rejectedAt,
  }) {
    return DirectPurchase(
      directPurchaseId: directPurchaseId ?? this.directPurchaseId,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      purchaseStoreName: purchaseStoreName ?? this.purchaseStoreName,
      expense: expense ?? this.expense,
      storeLocation: storeLocation ?? this.storeLocation,
      createdBy: createdBy ?? this.createdBy,
      totalDirPurch: totalDirPurch ?? this.totalDirPurch,
      notes: notes ?? this.notes,
      status: status ?? this.status,
      isInterface: isInterface ?? this.isInterface,
      details: details ?? this.details,
      attachment: attachment ?? this.attachment,
      approvedAmBy: approvedAmBy ?? this.approvedAmBy,
      approvedAmAt: approvedAmAt ?? this.approvedAmAt,
      approvedScmBy: approvedScmBy ?? this.approvedScmBy,
      approvedScmAt: approvedScmAt ?? this.approvedScmAt,
      approvedAccBy: approvedAccBy ?? this.approvedAccBy,
      approvedAccAt: approvedAccAt ?? this.approvedAccAt,
      rejectedById: rejectedById ?? this.rejectedById,
      rejectedAt: rejectedAt ?? this.rejectedAt,
    );
  }

  @override
  String toString() {
    return 'DirectPurchase{directPurchaseId: $directPurchaseId, purchaseStoreName: $purchaseStoreName, purchaseDate: $purchaseDate, status: $status}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is DirectPurchase &&
        other.directPurchaseId == directPurchaseId &&
        other.purchaseDate == purchaseDate &&
        other.purchaseStoreName == purchaseStoreName &&
        other.status == status;
  }

  @override
  int get hashCode {
    return directPurchaseId.hashCode ^
        purchaseDate.hashCode ^
        purchaseStoreName.hashCode ^
        status.hashCode;
  }

  double getTotalAmountAsDouble() {
    return NumberUtils.parseDouble(totalDirPurch);
  }

  String getFormattedTotalAmount() {
    return NumberUtils.formatCurrency(totalDirPurch);
  }

  String getFormattedPurchaseDate() {
    try {
      final date = DateTime.parse(purchaseDate);
      return DateFormat('dd MMM yyyy').format(date);
    } catch (e) {
      return purchaseDate;
    }
  }

  String calculateTotalFromDetails() {
    double total = 0;
    for (var detail in details) {
      total += detail.getItemTotalPriceAsDouble();
    }
    return total.toString();
  }

  // Helper methods untuk status
  bool get isPending => status == 'pending';
  bool get isApprovedAM => status == 'approved_am';
  bool get isApprovedSCM => status == 'approved_scm';
  bool get isApproved => status == 'approved';
  bool get isRejected => status == 'reject';
  bool get isDraft => status == 'draft';

  // Helper methods untuk approval
  bool get hasAreaManagerApproval => approvedAmBy != null;
  bool get hasSCMApproval => approvedScmBy != null;
  bool get hasAccountingApproval => approvedAccBy != null;

  // Helper methods untuk mendapatkan data dari model
  String getExpenseName() => expense?.expenseName ?? '';
  String getExpenseId() => expense?.expenseId ?? '';
  String getStoreName() => storeLocation?.storeName ?? '';
  String getStoreId() => storeLocation?.storeId ?? '';
  String getAttachmentUrl() => attachment?.attachmentUrl ?? '';
  String getAttachmentName() => attachment?.attachmentName ?? '';
}

// Model untuk Item
class Item {
  final String itemId;
  final String itemName;
  final String? description;
  final String? unit;
  final String? category;
  final bool isActive;

  Item({
    required this.itemId,
    required this.itemName,
    this.description,
    this.unit,
    this.category,
    this.isActive = true,
  });

  factory Item.fromJson(Map<String, dynamic> json) {
    return Item(
      itemId: json['item_id'] ?? '',
      itemName: json['item_name'] ?? '',
      description: json['description'],
      unit: json['unit'],
      category: json['category'],
      isActive: json['is_active'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'item_id': itemId,
      'item_name': itemName,
      'description': description,
      'unit': unit,
      'category': category,
      'is_active': isActive,
    };
  }
}

class DirectPurchaseDetail {
  final String? directPurchaseDetailId;
  final Item? item;
  final int quantity;
  final double itemPrice;
  final double itemTotalPrice;
  final String? purchaseProof;

  DirectPurchaseDetail({
    this.directPurchaseDetailId,
    this.item,
    required this.quantity,
    required this.itemPrice,
    required this.itemTotalPrice,
    this.purchaseProof,
  });

  factory DirectPurchaseDetail.fromJson(Map<String, dynamic> json) {
    return DirectPurchaseDetail(
      directPurchaseDetailId: json['direct_purchase_detail_id'],
      item: json['item'] != null ? Item.fromJson(json['item']) : null,
      quantity: json['quantity'] ?? 0,
      itemPrice: (json['item_price'] ?? 0).toDouble(),
      itemTotalPrice: (json['item_total_price'] ?? 0).toDouble(),
      purchaseProof: json['purchase_proof'],
    );
  }

  String getItemName() {
    return item?.itemName ?? '';
  }

  String getItemDescription() {
    return item?.description ?? '';
  }

  String getItemUnit() {
    return item?.unit ?? '';
  }

  double getItemTotalPriceAsDouble() {
    return itemTotalPrice;
  }

  String getFormattedItemTotalPrice() {
    return NumberUtils.formatCurrency(itemTotalPrice.toString());
  }

  String getFormattedItemPrice() {
    return NumberUtils.formatCurrency(itemPrice.toString());
  }

  String? getPurchaseProof() {
    return purchaseProof;
  }

  Map<String, dynamic> toJson() {
    return {
      'direct_purchase_detail_id': directPurchaseDetailId,
      'item': item?.toJson(),
      'quantity': quantity,
      'item_price': itemPrice,
      'item_total_price': itemTotalPrice,
    };
  }

  DirectPurchaseDetail copyWith({
    String? directPurchaseDetailId,
    Item? item,
    int? quantity,
    double? itemPrice,
    double? itemTotalPrice,
  }) {
    return DirectPurchaseDetail(
      directPurchaseDetailId:
          directPurchaseDetailId ?? this.directPurchaseDetailId,
      item: item ?? this.item,
      quantity: quantity ?? this.quantity,
      itemPrice: itemPrice ?? this.itemPrice,
      itemTotalPrice: itemTotalPrice ?? this.itemTotalPrice,
    );
  }

  @override
  String toString() {
    return 'DirectPurchaseDetail{directPurchaseDetailId: $directPurchaseDetailId, itemName: ${getItemName()}, quantity: $quantity, itemTotalPrice: $itemTotalPrice}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is DirectPurchaseDetail &&
        other.directPurchaseDetailId == directPurchaseDetailId &&
        other.quantity == quantity &&
        other.itemPrice == itemPrice &&
        other.itemTotalPrice == itemTotalPrice;
  }

  @override
  int get hashCode {
    return directPurchaseDetailId.hashCode ^
        quantity.hashCode ^
        itemPrice.hashCode ^
        itemTotalPrice.hashCode;
  }
}

// Model untuk Expense
class Expense {
  final String expenseId;
  final String expenseName;
  final String? description;
  final String? category;
  final bool isActive;

  Expense({
    required this.expenseId,
    required this.expenseName,
    this.description,
    this.category,
    this.isActive = true,
  });

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      expenseId: json['expense_id'] ?? '',
      expenseName: json['expense_name'] ?? '',
      description: json['description'],
      category: json['category'],
      isActive: json['is_active'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'expense_id': expenseId,
      'expense_name': expenseName,
      'description': description,
      'category': category,
      'is_active': isActive,
    };
  }
}

// Model untuk StoreLocation (untuk direct purchase)
class DirectPurchaseStoreLocation {
  final String storeId;
  final String storeName;
  final String? address;
  final String? city;
  final String? province;
  final bool isActive;

  DirectPurchaseStoreLocation({
    required this.storeId,
    required this.storeName,
    this.address,
    this.city,
    this.province,
    this.isActive = true,
  });

  factory DirectPurchaseStoreLocation.fromJson(Map<String, dynamic> json) {
    return DirectPurchaseStoreLocation(
      storeId: json['store_id'] ?? '',
      storeName: json['store_name'] ?? '',
      address: json['address'],
      city: json['city'],
      province: json['province'],
      isActive: json['is_active'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'store_id': storeId,
      'store_name': storeName,
      'address': address,
      'city': city,
      'province': province,
      'is_active': isActive,
    };
  }
}

// Model untuk Attachment
class Attachment {
  final String attachmentId;
  final String attachmentName;
  final String attachmentPath;
  final String attachmentUrl;
  final String? mimeType;
  final int? fileSize;
  final DateTime? createdAt;

  Attachment({
    required this.attachmentId,
    required this.attachmentName,
    required this.attachmentPath,
    required this.attachmentUrl,
    this.mimeType,
    this.fileSize,
    this.createdAt,
  });

  factory Attachment.fromJson(Map<String, dynamic> json) {
    return Attachment(
      attachmentId: json['attachment_id'] ?? '',
      attachmentName: json['attachment_name'] ?? '',
      attachmentPath: json['attachment_path'] ?? '',
      attachmentUrl: json['attachment_url'] ?? '',
      mimeType: json['mime_type'],
      fileSize: json['file_size'],
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'attachment_id': attachmentId,
      'attachment_name': attachmentName,
      'attachment_path': attachmentPath,
      'attachment_url': attachmentUrl,
      'mime_type': mimeType,
      'file_size': fileSize,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}

// Model untuk request create/update direct purchase
class DirectPurchaseRequest {
  final String purchaseStoreName;
  final String expenseId;
  final List<DirectPurchaseDetailRequest> details;
  final String? notes;

  DirectPurchaseRequest({
    required this.purchaseStoreName,
    required this.expenseId,
    required this.details,
    this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      'purchase_store_name': purchaseStoreName,
      'expense_id': expenseId,
      'details': details.map((detail) => detail.toJson()).toList(),
      if (notes != null) 'notes': notes,
    };
  }
}

// Model untuk request detail item
class DirectPurchaseDetailRequest {
  final String itemId;
  final int quantity;
  final double itemPrice;

  DirectPurchaseDetailRequest({
    required this.itemId,
    required this.quantity,
    required this.itemPrice,
  });

  Map<String, dynamic> toJson() {
    return {'item_id': itemId, 'quantity': quantity, 'item_price': itemPrice};
  }
}

// Model untuk response API
class DirectPurchaseResponse {
  final bool success;
  final String? message;
  final DirectPurchase? data;
  final Map<String, dynamic>? pagination;
  final int? statusCode;

  DirectPurchaseResponse({
    required this.success,
    this.message,
    this.data,
    this.pagination,
    this.statusCode,
  });

  factory DirectPurchaseResponse.fromJson(Map<String, dynamic> json) {
    return DirectPurchaseResponse(
      success: json['success'] ?? false,
      message: json['message'],
      data: json['data'] != null ? DirectPurchase.fromJson(json['data']) : null,
      pagination: json['pagination'],
      statusCode: json['statusCode'],
    );
  }

  factory DirectPurchaseResponse.error(String message, {int? statusCode}) {
    return DirectPurchaseResponse(
      success: false,
      message: message,
      statusCode: statusCode,
    );
  }

  factory DirectPurchaseResponse.success({
    String? message,
    DirectPurchase? data,
    Map<String, dynamic>? pagination,
  }) {
    return DirectPurchaseResponse(
      success: true,
      message: message,
      data: data,
      pagination: pagination,
    );
  }
}

// Model untuk list response
class DirectPurchaseListResponse {
  final bool success;
  final String? message;
  final List<DirectPurchase> data;
  final Map<String, dynamic>? pagination;
  final int? statusCode;

  DirectPurchaseListResponse({
    required this.success,
    this.message,
    required this.data,
    this.pagination,
    this.statusCode,
  });

  factory DirectPurchaseListResponse.fromJson(Map<String, dynamic> json) {
    return DirectPurchaseListResponse(
      success: json['success'] ?? false,
      message: json['message'],
      data:
          (json['data'] as List?)
              ?.map((item) => DirectPurchase.fromJson(item))
              .toList() ??
          [],
      pagination: json['pagination'],
      statusCode: json['statusCode'],
    );
  }

  factory DirectPurchaseListResponse.error(String message, {int? statusCode}) {
    return DirectPurchaseListResponse(
      success: false,
      message: message,
      data: [],
      statusCode: statusCode,
    );
  }

  factory DirectPurchaseListResponse.success({
    String? message,
    required List<DirectPurchase> data,
    Map<String, dynamic>? pagination,
  }) {
    return DirectPurchaseListResponse(
      success: true,
      message: message,
      data: data,
      pagination: pagination,
    );
  }
}
