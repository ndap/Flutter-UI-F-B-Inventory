class MaterialRequest {
  final int id;
  final String requestNumber;
  final String requestedDate;
  final String dueDate;
  final String? reason;
  final String status;
  final String createdAt;
  final String updatedAt;
  final List<MaterialRequestDetail> details;
  final UserInfo? createdBy;
  final UserInfo? approvedAreaManagerBy;
  final UserInfo? rejectedBy;
  final String? approvedAt;
  final String? rejectedAt;
  final String? rejectedReason;
  final int isSubmission;

  MaterialRequest({
    required this.id,
    required this.requestNumber,
    required this.requestedDate,
    required this.dueDate,
    this.reason,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    required this.details,
    this.createdBy,
    this.approvedAreaManagerBy,
    this.rejectedBy,
    this.approvedAt,
    this.rejectedAt,
    this.rejectedReason,
    this.isSubmission = 0,
  });

  factory MaterialRequest.fromJson(Map<String, dynamic> json) {
    return MaterialRequest(
      id: json['material_request_id'] is int
          ? json['material_request_id']
          : int.tryParse(json['material_request_id'].toString()) ?? 0,
      requestNumber: json['material_request_id']?.toString() ?? '',
      requestedDate: json['requested_date']?.toString() ?? '',
      dueDate: json['due_date']?.toString() ?? '',
      reason: json['reason']?.toString(),
      status: json['status']?.toString() ?? '',
      createdAt: json['created_at']?.toString() ?? '',
      updatedAt: json['updated_at']?.toString() ?? '',
      details: (json['details'] as List<dynamic>? ?? [])
          .map((detail) => MaterialRequestDetail.fromJson(detail))
          .toList(),
      createdBy: json['created_by_id'] != null
          ? UserInfo.fromJson(json['created_by_id'])
          : null,
      approvedAreaManagerBy: json['approved_AM_by_id'] != null
          ? UserInfo.fromJson(json['approved_AM_by_id'])
          : null,
      rejectedBy: json['rejected_by_id'] != null
          ? UserInfo.fromJson(json['rejected_by_id'])
          : null,
      approvedAt: json['approved_AM_at']?.toString(),
      rejectedAt: json['rejected_at']?.toString(),
      rejectedReason: json['rejected_reason']?.toString(),
      isSubmission: json['isSubmission'] is int
          ? json['isSubmission']
          : (json['isSubmission'] == true ? 1 : 0),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'material_request_id': id,
      'requested_date': requestedDate,
      'due_date': dueDate,
      'reason': reason,
      'status': status,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'details': details.map((detail) => detail.toJson()).toList(),
      'created_by_id': createdBy?.toJson(),
      'approved_AM_by_id': approvedAreaManagerBy?.toJson(),
      'rejected_by_id': rejectedBy?.toJson(),
      'approved_AM_at': approvedAt,
      'rejected_at': rejectedAt,
      'rejected_reason': rejectedReason,
      'isSubmission': isSubmission,
    };
  }

  /// Helper method to check if this is a submission
  bool get isSubmissionBool => isSubmission == 1;

  /// Helper method to set submission status
  int setSubmissionStatus(bool value) => value ? 1 : 0;
}

class MaterialRequestDetail {
  final ItemInfo item;
  final int quantity;

  MaterialRequestDetail({required this.item, required this.quantity});

  factory MaterialRequestDetail.fromJson(Map<String, dynamic> json) {
    return MaterialRequestDetail(
      item: ItemInfo.fromJson(json['item']),
      quantity: json['quantity'] is int
          ? json['quantity']
          : int.tryParse(json['quantity'].toString()) ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {'item': item.toJson(), 'quantity': quantity};
  }
}

class ItemInfo {
  final int id;
  final String itemCode;
  final String itemName;
  final String? uom;
  final String? transactionType;

  ItemInfo({
    required this.id,
    required this.itemCode,
    required this.itemName,
    this.uom,
    this.transactionType,
  });

  factory ItemInfo.fromJson(Map<String, dynamic> json) {
    return ItemInfo(
      id: json['item_id'] is int
          ? json['item_id']
          : int.tryParse(json['item_id'].toString()) ?? 0,
      itemCode: json['item_code']?.toString() ?? '',
      itemName: json['item_name']?.toString() ?? '',
      uom: json['uom']?.toString(),
      transactionType: json['transaction_type']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'item_id': id,
      'item_code': itemCode,
      'item_name': itemName,
      'uom': uom,
      'transaction_type': transactionType,
    };
  }
}

class UserInfo {
  final int id;
  final String fullName;
  final String? email;

  UserInfo({required this.id, required this.fullName, this.email});

  factory UserInfo.fromJson(Map<String, dynamic> json) {
    return UserInfo(
      id: json['employee_id'] is int
          ? json['employee_id']
          : int.tryParse(json['employee_id'].toString()) ?? 0,
      fullName: json['full_name']?.toString() ?? '',
      email: json['email']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'employee_id': id, 'full_name': fullName, 'email': email};
  }
}
