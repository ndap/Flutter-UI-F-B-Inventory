import 'user.dart';
import 'material_request.dart';

class MRSumTrans {
  final String mrSumTransId;
  final String materialRequestId;
  final String materialRequestSumId;
  final MaterialRequest? materialRequest;

  MRSumTrans({
    required this.mrSumTransId,
    required this.materialRequestId,
    required this.materialRequestSumId,
    this.materialRequest,
  });

  factory MRSumTrans.fromJson(Map<String, dynamic> json) {
    return MRSumTrans(
      mrSumTransId: json['mr_sum_trans_id']?.toString() ?? '',
      materialRequestId: json['material_request_id']?.toString() ?? '',
      materialRequestSumId: json['material_request_sum_id']?.toString() ?? '',
      materialRequest: json['material_request'] is Map<String, dynamic>
          ? MaterialRequest.fromJson(json['material_request'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'mr_sum_trans_id': mrSumTransId,
      'material_request_id': materialRequestId,
      'material_request_sum_id': materialRequestSumId,
      if (materialRequest != null)
        'material_request': materialRequest!.toJson(),
    };
  }
}

class MaterialRequestSummary {
  final String materialRequestSumId;
  final String status;
  final User? approvedProcBy;
  final DateTime? approvedProcAt;
  final User? rejectedProcBy;
  final DateTime? rejectedProcAt;
  final String? rejectedRemarks;
  final User? createdBy;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<MRSumTrans> materialRequestSumTrans;

  MaterialRequestSummary({
    required this.materialRequestSumId,
    required this.status,
    this.approvedProcBy,
    this.approvedProcAt,
    this.rejectedProcBy,
    this.rejectedProcAt,
    this.rejectedRemarks,
    this.createdBy,
    this.createdAt,
    this.updatedAt,
    required this.materialRequestSumTrans,
  });

  factory MaterialRequestSummary.fromJson(Map<String, dynamic> json) {
    print('DEBUG: MaterialRequestSummary.fromJson - Raw JSON: $json');

    // Debug createdBy (backend sends this field name)
    print('DEBUG: createdBy type: ${json['createdBy'].runtimeType}');
    print('DEBUG: createdBy value: ${json['createdBy']}');

    // Debug approvedBy (backend sends this field name)
    print('DEBUG: approvedBy type: ${json['approvedBy'].runtimeType}');
    print('DEBUG: approvedBy value: ${json['approvedBy']}');

    // Debug rejectedBy (backend sends this field name)
    print('DEBUG: rejectedBy type: ${json['rejectedBy'].runtimeType}');
    print('DEBUG: rejectedBy value: ${json['rejectedBy']}');

    return MaterialRequestSummary(
      materialRequestSumId: json['material_request_sum_id']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      approvedProcBy: json['approvedBy'] is Map<String, dynamic>
          ? User.fromJson(json['approvedBy'])
          : null,
      approvedProcAt: _parseDate(json['approvedAt']),
      rejectedProcBy: json['rejectedBy'] is Map<String, dynamic>
          ? User.fromJson(json['rejectedBy'])
          : null,
      rejectedProcAt: _parseDate(json['rejectedAt']),
      rejectedRemarks: json['rejectedRemarks']?.toString(),
      createdBy: json['createdBy'] is Map<String, dynamic>
          ? User.fromJson(json['createdBy'])
          : null,
      createdAt: _parseDate(json['created_at']),
      updatedAt: _parseDate(json['updated_at']),
      materialRequestSumTrans: (json['material_request_sum_trans'] is List)
          ? (json['material_request_sum_trans'] as List)
                .whereType<Map<String, dynamic>>()
                .map(MRSumTrans.fromJson)
                .toList()
          : <MRSumTrans>[],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'material_request_sum_id': materialRequestSumId,
      'status': status,
      if (approvedProcBy != null)
        'approved_proc_by_id': approvedProcBy!.toJson(),
      'approved_proc_at': approvedProcAt?.toIso8601String(),
      if (rejectedProcBy != null)
        'rejected_proc_by_id': rejectedProcBy!.toJson(),
      'rejected_proc_at': rejectedProcAt?.toIso8601String(),
      'rejected_remarks': rejectedRemarks,
      if (createdBy != null) 'created_by_id': createdBy!.toJson(),
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'material_request_sum_trans': materialRequestSumTrans
          .map((e) => e.toJson())
          .toList(),
    };
  }

  // Helper methods
  bool get isPending => status.toLowerCase() == 'pending';
  bool get isApproved => status.toLowerCase() == 'approved proc';
  bool get isRejected => status.toLowerCase() == 'rejected';

  int get totalMaterialRequests => materialRequestSumTrans.length;
}

class PaginatedMaterialRequestSummaryResponse {
  final List<MaterialRequestSummary> data;
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;

  PaginatedMaterialRequestSummaryResponse({
    required this.data,
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
  });

  factory PaginatedMaterialRequestSummaryResponse.fromJson(
    Map<String, dynamic> json,
  ) {
    final list = json['data'];
    final pagination = json['pagination'] ?? {};

    return PaginatedMaterialRequestSummaryResponse(
      data: (list is List)
          ? list
                .whereType<Map<String, dynamic>>()
                .map(MaterialRequestSummary.fromJson)
                .toList()
          : <MaterialRequestSummary>[],
      currentPage: _parseInt(pagination['current_page']) ?? 1,
      lastPage: _parseInt(pagination['last_page']) ?? 1,
      perPage:
          _parseInt(pagination['per_page']) ?? (list is List ? list.length : 0),
      total: _parseInt(pagination['total']) ?? (list is List ? list.length : 0),
    );
  }
}

// Helper functions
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
