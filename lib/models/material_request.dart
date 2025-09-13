import 'item.dart';
import 'user.dart';
import 'model_utils.dart';

class MaterialRequestDetail {
  final ItemModel item;
  final int quantity;

  MaterialRequestDetail({required this.item, required this.quantity});

  factory MaterialRequestDetail.fromJson(Map<String, dynamic> json) {
    return MaterialRequestDetail(
      item: ItemModel.fromJson(
        json['item'] is Map<String, dynamic> ? json['item'] : const {},
      ),
      quantity: ModelUtils.parseInt(json['quantity']) ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {'item': item.toJson(), 'quantity': quantity};
  }
}

class MaterialRequest {
  final String materialRequestId;
  final DateTime? requestedDate;
  final DateTime? dueDate;
  final String reason;
  final String status;
  final List<MaterialRequestDetail> details;
  final User? createdBy;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final User? approvedAreaManagerBy;
  final DateTime? approvedAmAt;
  final User? rejectedBy;
  final DateTime? rejectedAt;
  final String? rejectedReason;
  final bool isSubmission;

  MaterialRequest({
    required this.materialRequestId,
    required this.requestedDate,
    required this.dueDate,
    required this.reason,
    required this.status,
    required this.details,
    this.createdBy,
    this.createdAt,
    this.updatedAt,
    this.approvedAreaManagerBy,
    this.approvedAmAt,
    this.rejectedBy,
    this.rejectedAt,
    this.rejectedReason,
    this.isSubmission = false,
  });

  factory MaterialRequest.fromJson(Map<String, dynamic> json) {
    final createdByJson = json['createdBy'];
    final approvedAmJson = json['approved_AM_by_id'];
    final rejectedByJson = json['rejected_by_id'];

    return MaterialRequest(
      materialRequestId: json['material_request_id']?.toString() ?? '',
      requestedDate: ModelUtils.parseDate(json['requested_date']),
      dueDate: ModelUtils.parseDate(json['due_date']),
      reason: json['reason']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      details: (json['details'] is List)
          ? (json['details'] as List)
                .whereType<Map<String, dynamic>>()
                .map(MaterialRequestDetail.fromJson)
                .toList()
          : <MaterialRequestDetail>[],
      createdBy: createdByJson is Map<String, dynamic>
          ? User.fromJson(createdByJson)
          : null,
      createdAt: ModelUtils.parseDate(json['created_at']),
      updatedAt: ModelUtils.parseDate(json['updated_at']),
      approvedAreaManagerBy: approvedAmJson is Map<String, dynamic>
          ? User.fromJson(approvedAmJson)
          : null,
      approvedAmAt:
          ModelUtils.parseDate(json['approved_AM_at']) ??
          ModelUtils.parseDate(json['approved_am_at']),
      rejectedBy: rejectedByJson is Map<String, dynamic>
          ? User.fromJson(rejectedByJson)
          : null,
      rejectedAt: ModelUtils.parseDate(json['rejected_at']),
      rejectedReason: json['rejected_reason']?.toString(),
      isSubmission: ModelUtils.parseBool(json['isSubmission']) ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'material_request_id': materialRequestId,
      'requested_date': requestedDate?.toIso8601String(),
      'due_date': dueDate?.toIso8601String(),
      'reason': reason,
      'status': status,
      'details': details.map((e) => e.toJson()).toList(),
      if (createdBy != null) 'created_by_id': createdBy!.toJson(),
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      if (approvedAreaManagerBy != null)
        'approved_AM_by_id': approvedAreaManagerBy!.toJson(),
      'approved_AM_at': approvedAmAt?.toIso8601String(),
      if (rejectedBy != null) 'rejected_by_id': rejectedBy!.toJson(),
      'rejected_at': rejectedAt?.toIso8601String(),
      'rejected_reason': rejectedReason,
      'isSubmission': isSubmission,
    };
  }
}

class PaginatedMaterialRequestResponse {
  final List<MaterialRequest> data;
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;

  PaginatedMaterialRequestResponse({
    required this.data,
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
  });

  factory PaginatedMaterialRequestResponse.fromJson(Map<String, dynamic> json) {
    final list = json['data'];
    final pagination = json['pagination'] ?? {};

    return PaginatedMaterialRequestResponse(
      data: (list is List)
          ? list
                .whereType<Map<String, dynamic>>()
                .map(MaterialRequest.fromJson)
                .toList()
          : <MaterialRequest>[],
      currentPage: ModelUtils.parseInt(pagination['current_page']) ?? 1,
      lastPage: ModelUtils.parseInt(pagination['last_page']) ?? 1,
      perPage:
          ModelUtils.parseInt(pagination['per_page']) ??
          (list is List ? list.length : 0),
      total:
          ModelUtils.parseInt(pagination['total']) ??
          (list is List ? list.length : 0),
    );
  }
}
