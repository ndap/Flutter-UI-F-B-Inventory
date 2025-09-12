import 'item.dart';
import 'expense.dart';
import 'store_location.dart';

class DirectPurchaseDetailItem {
  final String directPurchaseDetailId;
  final String itemId;
  final int quantity;
  final double itemPrice;
  final double itemTotalPrice;
  final ItemModel? item;

  DirectPurchaseDetailItem({
    required this.directPurchaseDetailId,
    required this.itemId,
    required this.quantity,
    required this.itemPrice,
    required this.itemTotalPrice,
    this.item,
  });

  factory DirectPurchaseDetailItem.fromJson(Map<String, dynamic> json) {
    return DirectPurchaseDetailItem(
      directPurchaseDetailId:
          json['direct_purchase_detail_id']?.toString() ?? '',
      itemId: json['item_id']?.toString() ?? '',
      quantity: _toInt(json['quantity']),
      itemPrice: _toDouble(json['item_price']),
      itemTotalPrice: _toDouble(json['item_total_price']),
      item: json['item'] is Map<String, dynamic>
          ? ItemModel.fromJson(json['item'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'direct_purchase_detail_id': directPurchaseDetailId,
      'item_id': itemId,
      'quantity': quantity,
      'item_price': itemPrice,
      'item_total_price': itemTotalPrice,
      if (item != null) 'item': item!.toJson(),
    };
  }

  // Helpers untuk UI
  String getItemName() {
    if (item != null && item!.itemName.isNotEmpty) return item!.itemName;
    return itemId;
  }

  String getItemDescription() {
    // Tidak ada deskripsi di API; return empty string agar UI aman
    return '';
  }

  String getItemUnit() {
    if (item != null && (item!.uomName?.isNotEmpty == true)) {
      return item!.uomName!;
    }
    return '';
  }

  // Get UoM for direct purchase transaction type
  String getItemUnitForDirectPurchase() {
    if (item == null) return '';

    // Debug: Print item data
    print('DEBUG: Item data for ${item!.itemName}:');
    print('  - uomTypeTrans: ${item!.uomTypeTrans?.length ?? 0} items');
    if (item!.uomTypeTrans != null) {
      for (int i = 0; i < item!.uomTypeTrans!.length; i++) {
        final config = item!.uomTypeTrans![i];
        print(
          '  - Config $i: transactionTypeId=${config.transactionTypeId}, uomName=${config.uom?.uomName}',
        );
      }
    }
    print('  - Legacy uomName: ${item!.uomName}');

    // Try to get UoM for direct purchase transaction type
    // Common transaction type IDs for direct purchase
    final directPurchaseTypes = ['direct_purchase', 'purchase', 'direct_purch'];

    for (String typeId in directPurchaseTypes) {
      final uomName = item!.getUomNameForTransactionType(typeId);
      if (uomName != null && uomName.isNotEmpty) {
        print('  - Found UoM for $typeId: $uomName');
        return uomName;
      }
    }

    // Fallback to first available UoM
    if (item!.uomTypeTrans != null && item!.uomTypeTrans!.isNotEmpty) {
      final firstUom = item!.uomTypeTrans!.first.uom?.uomName ?? '';
      print('  - Using first available UoM: $firstUom');
      return firstUom;
    }

    // Final fallback to legacy uomName
    final legacyUom = item!.uomName ?? '';
    print('  - Using legacy UoM: $legacyUom');
    return legacyUom;
  }

  String getFormattedItemPrice() {
    return _formatCurrency(itemPrice);
  }

  String? getPurchaseProof() {
    // Bukti per item tidak tersedia di API; null-kan agar UI menyembunyikan tombol
    return null;
  }

  String? get purchaseProof => null;
}

class DirectPurchaseAttachment {
  final String? attachmentId;
  final String? attachmentName;
  final String? attachmentUrl;
  final String? attachmentPath;

  DirectPurchaseAttachment({
    this.attachmentId,
    this.attachmentName,
    this.attachmentUrl,
    this.attachmentPath,
  });

  factory DirectPurchaseAttachment.fromJson(Map<String, dynamic> json) {
    return DirectPurchaseAttachment(
      attachmentId: json['attachment_id']?.toString(),
      attachmentName: json['attachment_name']?.toString(),
      attachmentUrl: json['attachment_url']?.toString(),
      attachmentPath: json['attachment_path']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (attachmentId != null) 'attachment_id': attachmentId,
      if (attachmentName != null) 'attachment_name': attachmentName,
      if (attachmentUrl != null) 'attachment_url': attachmentUrl,
      if (attachmentPath != null) 'attachment_path': attachmentPath,
    };
  }
}

class DirectPurchase {
  final String? directPurchaseId;
  final String purchaseDate;
  final String purchaseStoreName;
  final ExpenseModel? expense;
  final StoreLocation? storeLocation;
  final String? createdBy;
  final double totalDirectPurchase;
  final String? notes;
  final String status;
  final bool? isInterface;
  final List<DirectPurchaseDetailItem> details;
  final List<DirectPurchaseAttachment> attachments;
  final String? approvedAmBy;
  final String? approvedAmAt;
  final String? approvedScmBy;
  final String? approvedScmAt;
  final String? approvedAccBy;
  final String? approvedAccAt;
  final String? rejectedById;
  final String? rejectedAt;
  final String? rejectedReason;
  final String? rejectedByName;

  DirectPurchase({
    required this.directPurchaseId,
    required this.purchaseDate,
    required this.purchaseStoreName,
    required this.expense,
    required this.storeLocation,
    required this.createdBy,
    required this.totalDirectPurchase,
    required this.notes,
    required this.status,
    required this.isInterface,
    required this.details,
    required this.attachments,
    required this.approvedAmBy,
    required this.approvedAmAt,
    required this.approvedScmBy,
    required this.approvedScmAt,
    required this.approvedAccBy,
    required this.approvedAccAt,
    required this.rejectedById,
    required this.rejectedAt,
    required this.rejectedReason,
    required this.rejectedByName,
  });

  bool get isPending =>
      status == 'pending' ||
      status == 'approved_am' ||
      status == 'approved_scm';
  bool get isApproved => status == 'approved';
  bool get isRejected => status == 'reject' || status == 'rejected';

  factory DirectPurchase.fromJson(Map<String, dynamic> json) {
    final detailsJson = json['details'] ?? json['directPurchaseDetail'];

    // Handle multiple attachments from backend
    List<DirectPurchaseAttachment> attachments = [];

    // Try to get attachments from different possible structures
    dynamic attachmentsJson = json['attachments'];
    if (attachmentsJson == null) {
      // Fallback to single attachment for backward compatibility
      dynamic attachmentJson = json['attachment'];
      if (attachmentJson != null) {
        if (attachmentJson is List) {
          attachments = attachmentJson
              .whereType<Map<String, dynamic>>()
              .map((e) => DirectPurchaseAttachment.fromJson(e))
              .toList();
        } else if (attachmentJson is Map<String, dynamic>) {
          attachments = [DirectPurchaseAttachment.fromJson(attachmentJson)];
        }
      } else {
        // Try to get from dirAttachTrans structure
        final dirAttachCamel = json['dirAttachTrans'];
        final dirAttachSnake = json['dir_attach_trans'];

        if (dirAttachCamel is List) {
          attachments = dirAttachCamel
              .whereType<Map<String, dynamic>>()
              .map(
                (e) => DirectPurchaseAttachment.fromJson(e['attachment'] ?? e),
              )
              .toList();
        } else if (dirAttachSnake is List) {
          attachments = dirAttachSnake
              .whereType<Map<String, dynamic>>()
              .map(
                (e) => DirectPurchaseAttachment.fromJson(e['attachment'] ?? e),
              )
              .toList();
        }
      }
    } else if (attachmentsJson is List) {
      attachments = attachmentsJson
          .whereType<Map<String, dynamic>>()
          .map((e) => DirectPurchaseAttachment.fromJson(e))
          .toList();
    }
    return DirectPurchase(
      directPurchaseId: json['direct_purchase_id']?.toString(),
      purchaseDate: json['purchase_date']?.toString() ?? '',
      purchaseStoreName: json['purchase_store_name']?.toString() ?? '',
      expense: json['expense'] is Map<String, dynamic>
          ? ExpenseModel.fromJson(json['expense'] as Map<String, dynamic>)
          : null,
      storeLocation: json['store_location'] is Map<String, dynamic>
          ? StoreLocation.fromJson(
              json['store_location'] as Map<String, dynamic>,
            )
          : null,
      createdBy: json['created_by']?.toString(),
      totalDirectPurchase: _toDouble(json['total_dir_purch']),
      notes: json['notes']?.toString(),
      status: json['status']?.toString() ?? 'pending',
      isInterface: json['isInterface'] == true || json['isInterface'] == 1,
      details: (detailsJson is List)
          ? detailsJson
                .whereType<Map<String, dynamic>>()
                .map((e) => DirectPurchaseDetailItem.fromJson(e))
                .toList()
          : <DirectPurchaseDetailItem>[],
      attachments: attachments,
      approvedAmBy: json['approved_am_by']?.toString(),
      approvedAmAt: json['approved_am_at']?.toString(),
      approvedScmBy: json['approved_scm_by']?.toString(),
      approvedScmAt: json['approved_scm_at']?.toString(),
      approvedAccBy: json['approved_acc_by']?.toString(),
      approvedAccAt: json['approved_acc_at']?.toString(),
      rejectedById: json['rejected_by_id']?.toString(),
      rejectedAt: json['rejected_at']?.toString(),
      rejectedReason: json['rejected_reason']?.toString(),
      rejectedByName: json['rejected_by_name']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (directPurchaseId != null) 'direct_purchase_id': directPurchaseId,
      'purchase_date': purchaseDate,
      'purchase_store_name': purchaseStoreName,
      if (expense != null) 'expense': expense!.toJson(),
      if (storeLocation != null) 'store_location': storeLocation!.toJson(),
      if (createdBy != null) 'created_by': createdBy,
      'total_dir_purch': totalDirectPurchase,
      if (notes != null) 'notes': notes,
      'status': status,
      if (isInterface != null) 'isInterface': isInterface,
      'details': details.map((e) => e.toJson()).toList(),
      'attachments': attachments.map((e) => e.toJson()).toList(),
      if (approvedAmBy != null) 'approved_am_by': approvedAmBy,
      if (approvedAmAt != null) 'approved_am_at': approvedAmAt,
      if (approvedScmBy != null) 'approved_scm_by': approvedScmBy,
      if (approvedScmAt != null) 'approved_scm_at': approvedScmAt,
      if (approvedAccBy != null) 'approved_acc_by': approvedAccBy,
      if (approvedAccAt != null) 'approved_acc_at': approvedAccAt,
      if (rejectedById != null) 'rejected_by_id': rejectedById,
      if (rejectedAt != null) 'rejected_at': rejectedAt,
      if (rejectedReason != null) 'rejected_reason': rejectedReason,
      if (rejectedByName != null) 'rejected_by_name': rejectedByName,
    };
  }

  // Helpers untuk UI
  String getFormattedTotalAmount() {
    return _formatCurrency(totalDirectPurchase);
  }

  bool get hasAreaManagerApproval =>
      approvedAmBy != null || approvedAmAt != null;
  bool get hasSCMApproval => approvedScmBy != null || approvedScmAt != null;
  bool get hasAccountingApproval =>
      approvedAccBy != null || approvedAccAt != null;
}

class DirectPurchaseListResponse {
  final List<DirectPurchase> data;
  final Pagination? pagination;
  final bool success;
  final String? message;

  DirectPurchaseListResponse({
    required this.data,
    required this.pagination,
    required this.success,
    this.message,
  });

  factory DirectPurchaseListResponse.fromJson(Map<String, dynamic> json) {
    final listJson = json['data'];
    return DirectPurchaseListResponse(
      data: (listJson is List)
          ? listJson
                .whereType<Map<String, dynamic>>()
                .map((e) => DirectPurchase.fromJson(e))
                .toList()
          : <DirectPurchase>[],
      pagination: json['pagination'] is Map<String, dynamic>
          ? Pagination.fromJson(json['pagination'])
          : null,
      success: true,
      message: json['message']?.toString(),
    );
  }
}

class Pagination {
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;

  Pagination({
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) {
    return Pagination(
      currentPage: _toInt(json['current_page']),
      lastPage: _toInt(json['last_page']),
      perPage: _toInt(json['per_page']),
      total: _toInt(json['total']),
    );
  }
}

int _toInt(dynamic value) {
  if (value is int) return value;
  if (value is String) return int.tryParse(value) ?? 0;
  if (value is double) return value.toInt();
  return 0;
}

double _toDouble(dynamic value) {
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0.0;
  return 0.0;
}

String _formatCurrency(num value) {
  // Format sederhana tanpa dependency tambahan, gunakan format rupiah dasar
  final intVal = value.round();
  final str = intVal.toString();
  final buffer = StringBuffer();
  for (int i = 0; i < str.length; i++) {
    final idxFromEnd = str.length - i;
    buffer.write(str[i]);
    if (idxFromEnd > 1 && idxFromEnd % 3 == 1) buffer.write('.');
  }
  return 'Rp $buffer';
}
