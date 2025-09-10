import 'dart:convert';

import 'package:http/http.dart' as http;

import '../api.dart';
import '../models/material_request_summary.dart';
import '../models/material_request.dart';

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

  // GET /api/material-request-sum?search=&status=&start_date=&end_date=&sort_by=&sort_order=&per_page=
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
    final query = <String, dynamic>{
      if (search != null && search.isNotEmpty) 'search': search,
      if (status != null && status.isNotEmpty) 'status': status,
      if (startDate != null && startDate.isNotEmpty) 'start_date': startDate,
      if (endDate != null && endDate.isNotEmpty) 'end_date': endDate,
      if (createdById != null && createdById.isNotEmpty)
        'created_by_id': createdById,
      if (approvedProcById != null && approvedProcById.isNotEmpty)
        'approved_proc_by_id': approvedProcById,
      if (rejectedProcById != null && rejectedProcById.isNotEmpty)
        'rejected_proc_by_id': rejectedProcById,
      if (approvedStartDate != null && approvedStartDate.isNotEmpty)
        'approved_start_date': approvedStartDate,
      if (approvedEndDate != null && approvedEndDate.isNotEmpty)
        'approved_end_date': approvedEndDate,
      if (rejectedStartDate != null && rejectedStartDate.isNotEmpty)
        'rejected_start_date': rejectedStartDate,
      if (rejectedEndDate != null && rejectedEndDate.isNotEmpty)
        'rejected_end_date': rejectedEndDate,
      'sort_by': sortBy,
      'sort_order': sortOrder,
      'per_page': perPage.toString(),
      if (page != null) 'page': page.toString(),
    };

    final response = await http.get(_url('/', query), headers: _headers);
    print(
      'DEBUG: Material Request Summary API Response Status: ${response.statusCode}',
    );
    print(
      'DEBUG: Material Request Summary API Response Body: ${response.body}',
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        'Gagal memuat material request summaries: ${response.statusCode} ${response.body}',
      );
    }
    final jsonMap = json.decode(response.body) as Map<String, dynamic>;
    return PaginatedMaterialRequestSummaryResponse.fromJson(jsonMap);
  }

  // GET /api/material-request-sum/{id}
  Future<MaterialRequestSummary> getDetail(String id) async {
    final response = await http.get(_url('/$id'), headers: _headers);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        'Gagal memuat detail material request summary: ${response.statusCode} ${response.body}',
      );
    }
    final jsonMap = json.decode(response.body) as Map<String, dynamic>;
    final data = jsonMap['data'] is Map<String, dynamic>
        ? jsonMap['data']
        : <String, dynamic>{};
    return MaterialRequestSummary.fromJson(Map<String, dynamic>.from(data));
  }

  // POST /api/material-request-sum/add
  Future<MaterialRequestSummary> create({
    required List<String>
    materialRequestIds, // Array of material request IDs to summarize
  }) async {
    final body = json.encode({'sum': materialRequestIds});

    final response = await http.post(
      _url('/add'),
      headers: _headers,
      body: body,
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        'Gagal membuat material request summary: ${response.statusCode} ${response.body}',
      );
    }
    final jsonMap = json.decode(response.body) as Map<String, dynamic>;
    final data = jsonMap['data'] is Map<String, dynamic>
        ? jsonMap['data']
        : <String, dynamic>{};
    return MaterialRequestSummary.fromJson(Map<String, dynamic>.from(data));
  }

  // PUT /api/material-request-sum/{id}/update
  Future<MaterialRequestSummary> update({
    required String id,
    required List<String>
    materialRequestIds, // Full replace of material request IDs
  }) async {
    final body = json.encode({'sum': materialRequestIds});

    final response = await http.put(
      _url('/$id/update'),
      headers: _headers,
      body: body,
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        'Gagal mengubah material request summary: ${response.statusCode} ${response.body}',
      );
    }
    final jsonMap = json.decode(response.body) as Map<String, dynamic>;
    final data = jsonMap['data'] is Map<String, dynamic>
        ? jsonMap['data']
        : <String, dynamic>{};
    return MaterialRequestSummary.fromJson(Map<String, dynamic>.from(data));
  }

  // DELETE /api/material-request-sum/{id}/delete
  Future<void> delete(String id) async {
    final response = await http.delete(_url('/$id/delete'), headers: _headers);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        'Gagal menghapus material request summary: ${response.statusCode} ${response.body}',
      );
    }
  }

  // PUT /api/material-request-sum/{id}/approve-proc
  Future<MaterialRequestSummary> approveProc(String id) async {
    final response = await http.put(
      _url('/$id/approve-proc'),
      headers: _headers,
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        'Gagal approve material request summary: ${response.statusCode} ${response.body}',
      );
    }
    final jsonMap = json.decode(response.body) as Map<String, dynamic>;
    final data = jsonMap['data'] is Map<String, dynamic>
        ? jsonMap['data']
        : <String, dynamic>{};
    return MaterialRequestSummary.fromJson(Map<String, dynamic>.from(data));
  }

  // PUT /api/material-request-sum/{id}/reject-proc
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
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        'Gagal reject material request summary: ${response.statusCode} ${response.body}',
      );
    }
    final jsonMap = json.decode(response.body) as Map<String, dynamic>;
    final data = jsonMap['data'] is Map<String, dynamic>
        ? jsonMap['data']
        : <String, dynamic>{};
    return MaterialRequestSummary.fromJson(Map<String, dynamic>.from(data));
  }

  // GET /api/material-request-sum/available-material-requests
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
      if (search != null && search.isNotEmpty) 'search': search,
      if (startDate != null && startDate.isNotEmpty) 'start_date': startDate,
      if (endDate != null && endDate.isNotEmpty) 'end_date': endDate,
      if (status != null && status.isNotEmpty) 'status': status,
      'sort_by': sortBy,
      'sort_order': sortOrder,
      'per_page': perPage.toString(),
      if (page != null) 'page': page.toString(),
    };

    final url = _url('/available-material-requests', query);
    print('DEBUG: Calling URL: $url');
    print('DEBUG: Headers: $_headers');

    final response = await http.get(url, headers: _headers);
    print('DEBUG: Response status: ${response.statusCode}');
    print('DEBUG: Response body: ${response.body}');

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        'Gagal memuat available material requests: ${response.statusCode} ${response.body}',
      );
    }
    final jsonMap = json.decode(response.body) as Map<String, dynamic>;

    // Backend returns data in Laravel pagination format
    if (jsonMap.containsKey('data') && jsonMap.containsKey('pagination')) {
      return PaginatedMaterialRequestResponse.fromJson(jsonMap);
    } else {
      // Fallback for direct array response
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
