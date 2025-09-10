import 'item.dart';
import 'user.dart';

class MaterialRequestDetail {
  final ItemModel item;
  final int quantity;

  MaterialRequestDetail({required this.item, required this.quantity});

  factory MaterialRequestDetail.fromJson(Map<String, dynamic> json) {
    return MaterialRequestDetail(
      item: ItemModel.fromJson(
        json['item'] is Map<String, dynamic> ? json['item'] : const {},
      ),
      quantity: _parseInt(json['quantity']) ?? 0,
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
    print('DEBUG: MaterialRequest.fromJson - Raw JSON: $json');

    // Backend mengirim createdBy, bukan created_by_id
    final createdByJson = json['createdBy'];
    final approvedAmJson = json['approved_AM_by_id'];
    final rejectedByJson = json['rejected_by_id'];

    print('DEBUG: createdBy type: ${createdByJson.runtimeType}');
    print('DEBUG: createdBy value: $createdByJson');

    return MaterialRequest(
      materialRequestId: json['material_request_id']?.toString() ?? '',
      requestedDate: _parseDate(json['requested_date']),
      dueDate: _parseDate(json['due_date']),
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
      createdAt: _parseDate(json['created_at']),
      updatedAt: _parseDate(json['updated_at']),
      approvedAreaManagerBy: approvedAmJson is Map<String, dynamic>
          ? User.fromJson(approvedAmJson)
          : null,
      approvedAmAt:
          _parseDate(json['approved_AM_at']) ??
          _parseDate(json['approved_am_at']),
      rejectedBy: rejectedByJson is Map<String, dynamic>
          ? User.fromJson(rejectedByJson)
          : null,
      rejectedAt: _parseDate(json['rejected_at']),
      rejectedReason: json['rejected_reason']?.toString(),
      isSubmission: _parseBool(json['isSubmission']) ?? false,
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
      currentPage: _parseInt(pagination['current_page']) ?? 1,
      lastPage: _parseInt(pagination['last_page']) ?? 1,
      perPage:
          _parseInt(pagination['per_page']) ?? (list is List ? list.length : 0),
      total: _parseInt(pagination['total']) ?? (list is List ? list.length : 0),
    );
  }
}

int? _parseInt(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  if (v is double) return v.toInt();
  return int.tryParse(v.toString());
}

DateTime? _parseDate(dynamic v) {
  if (v == null) return null;
  try {
    return DateTime.parse(v.toString());
  } catch (_) {
    return null;
  }
}

bool? _parseBool(dynamic v) {
  if (v == null) return null;
  if (v is bool) return v;
  final s = v.toString().toLowerCase();
  if (s == '1' || s == 'true') return true;
  if (s == '0' || s == 'false') return false;
  return null;
}
