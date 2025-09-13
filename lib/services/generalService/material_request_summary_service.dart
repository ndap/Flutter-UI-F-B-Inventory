import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../config/api.dart';
import '../../models/material_request_summary.dart';
import '../../models/material_request.dart';

class MaterialRequestSummaryService {
  final String token;

  MaterialRequestSummaryService(this.token);

  Map<String, String> get _headers => {
    ...Api.getAuthHeaders(token),
    ...Api.getJsonHeaders(),
  };

  Uri _url(String path, [Map<String, dynamic>? query]) {
    final uri = Uri.parse('${Api.baseUrl}/material-request-sum$path');
    if (query == null || query.isEmpty) return uri;
    return uri.replace(
      queryParameters: {
        ...uri.queryParameters,
        ...query.map((key, value) => MapEntry(key, value?.toString() ?? '')),
      },
    );
  }

  void _handleResponse(http.Response response, String operation) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        'Gagal $operation: ${response.statusCode} ${response.body}',
      );
    }
  }

  Map<String, dynamic> _parseJsonResponse(http.Response response) {
    final jsonMap = json.decode(response.body) as Map<String, dynamic>;
    return jsonMap['data'] is Map<String, dynamic>
        ? jsonMap['data'] as Map<String, dynamic>
        : <String, dynamic>{};
  }

  Map<String, dynamic> _buildQueryParams({
    String? search,
    String? status,
    String? startDate,
    String? endDate,
    String? createdById,
    String? approvedProcById,
    String? rejectedProcById,
    String? approvedStartDate,
    String? approvedEndDate,
    String? rejectedStartDate,
    String? rejectedEndDate,
    String sortBy = 'created_at',
    String sortOrder = 'desc',
    int perPage = 15,
    int? page,
  }) {
    return <String, dynamic>{
      if (search?.isNotEmpty == true) 'search': search,
      if (status?.isNotEmpty == true) 'status': status,
      if (startDate?.isNotEmpty == true) 'start_date': startDate,
      if (endDate?.isNotEmpty == true) 'end_date': endDate,
      if (createdById?.isNotEmpty == true) 'created_by_id': createdById,
      if (approvedProcById?.isNotEmpty == true)
        'approved_proc_by_id': approvedProcById,
      if (rejectedProcById?.isNotEmpty == true)
        'rejected_proc_by_id': rejectedProcById,
      if (approvedStartDate?.isNotEmpty == true)
        'approved_start_date': approvedStartDate,
      if (approvedEndDate?.isNotEmpty == true)
        'approved_end_date': approvedEndDate,
      if (rejectedStartDate?.isNotEmpty == true)
        'rejected_start_date': rejectedStartDate,
      if (rejectedEndDate?.isNotEmpty == true)
        'rejected_end_date': rejectedEndDate,
      'sort_by': sortBy,
      'sort_order': sortOrder,
      'per_page': perPage.toString(),
      if (page != null) 'page': page.toString(),
    };
  }

  Future<PaginatedMaterialRequestSummaryResponse> getList({
    String? search,
    String? status,
    String? startDate,
    String? endDate,
    String? createdById,
    String? approvedProcById,
    String? rejectedProcById,
    String? approvedStartDate,
    String? approvedEndDate,
    String? rejectedStartDate,
    String? rejectedEndDate,
    String sortBy = 'created_at',
    String sortOrder = 'desc',
    int perPage = 15,
    int? page,
  }) async {
    final query = _buildQueryParams(
      search: search,
      status: status,
      startDate: startDate,
      endDate: endDate,
      createdById: createdById,
      approvedProcById: approvedProcById,
      rejectedProcById: rejectedProcById,
      approvedStartDate: approvedStartDate,
      approvedEndDate: approvedEndDate,
      rejectedStartDate: rejectedStartDate,
      rejectedEndDate: rejectedEndDate,
      sortBy: sortBy,
      sortOrder: sortOrder,
      perPage: perPage,
      page: page,
    );

    final response = await http.get(_url('/', query), headers: _headers);
    _handleResponse(response, 'memuat material request summaries');

    final jsonMap = json.decode(response.body) as Map<String, dynamic>;
    return PaginatedMaterialRequestSummaryResponse.fromJson(jsonMap);
  }

  Future<MaterialRequestSummary> getDetail(String id) async {
    final response = await http.get(_url('/$id'), headers: _headers);
    _handleResponse(response, 'memuat detail material request summary');

    final data = _parseJsonResponse(response);
    return MaterialRequestSummary.fromJson(data);
  }

  Future<MaterialRequestSummary> create({
    required List<String> materialRequestIds,
  }) async {
    final body = json.encode({'sum': materialRequestIds});

    final response = await http.post(
      _url('/add'),
      headers: _headers,
      body: body,
    );
    _handleResponse(response, 'membuat material request summary');

    final data = _parseJsonResponse(response);
    return MaterialRequestSummary.fromJson(data);
  }

  Future<MaterialRequestSummary> update({
    required String id,
    required List<String> materialRequestIds,
  }) async {
    final body = json.encode({'sum': materialRequestIds});

    final response = await http.put(
      _url('/$id/update'),
      headers: _headers,
      body: body,
    );
    _handleResponse(response, 'mengubah material request summary');

    final data = _parseJsonResponse(response);
    return MaterialRequestSummary.fromJson(data);
  }

  Future<void> delete(String id) async {
    final response = await http.delete(_url('/$id/delete'), headers: _headers);
    _handleResponse(response, 'menghapus material request summary');
  }

  Future<MaterialRequestSummary> approveProc(String id) async {
    final response = await http.put(
      _url('/$id/approve-proc'),
      headers: _headers,
    );
    _handleResponse(response, 'approve material request summary');

    final data = _parseJsonResponse(response);
    return MaterialRequestSummary.fromJson(data);
  }

  Future<MaterialRequestSummary> rejectProc(
    String id, {
    required String rejectedRemarks,
  }) async {
    final body = json.encode({'rejected_remarks': rejectedRemarks});
    final response = await http.put(
      _url('/$id/reject-proc'),
      headers: _headers,
      body: body,
    );
    _handleResponse(response, 'reject material request summary');

    final data = _parseJsonResponse(response);
    return MaterialRequestSummary.fromJson(data);
  }

  Future<PaginatedMaterialRequestResponse> getAvailableMaterialRequests({
    String? search,
    String? startDate,
    String? endDate,
    String? status,
    String sortBy = 'created_at',
    String sortOrder = 'desc',
    int perPage = 15,
    int? page,
  }) async {
    final query = <String, dynamic>{
      if (search?.isNotEmpty == true) 'search': search,
      if (startDate?.isNotEmpty == true) 'start_date': startDate,
      if (endDate?.isNotEmpty == true) 'end_date': endDate,
      if (status?.isNotEmpty == true) 'status': status,
      'sort_by': sortBy,
      'sort_order': sortOrder,
      'per_page': perPage.toString(),
      if (page != null) 'page': page.toString(),
    };

    final response = await http.get(
      _url('/available-material-requests', query),
      headers: _headers,
    );
    _handleResponse(response, 'memuat available material requests');

    final jsonMap = json.decode(response.body) as Map<String, dynamic>;

    if (jsonMap.containsKey('data') && jsonMap.containsKey('pagination')) {
      return PaginatedMaterialRequestResponse.fromJson(jsonMap);
    } else {
      final data = jsonMap['data'] ?? jsonMap;
      return PaginatedMaterialRequestResponse.fromJson({
        'data': data,
        'pagination': {
          'current_page': 1,
          'last_page': 1,
          'per_page': perPage,
          'total': data is List ? data.length : 0,
        },
      });
    }
  }
}
