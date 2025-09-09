import 'dart:convert';

import 'package:http/http.dart' as http;

import '../api.dart';
import '../models/material_request.dart';

class MaterialRequestService {
  final String token;

  MaterialRequestService(this.token);

  Map<String, String> get _headers => {
    ...Api.getAuthHeaders(token),
    ...Api.getJsonHeaders(),
  };

  Uri _url(String path, [Map<String, dynamic>? query]) {
    final uri = Uri.parse('${Api.baseUrl}/material-requests$path');
    if (query == null || query.isEmpty) return uri;
    return uri.replace(
      queryParameters: {
        ...uri.queryParameters,
        ...query.map((key, value) => MapEntry(key, value?.toString() ?? '')),
      },
    );
  }

  // GET /api/material-requests?search=&start_date=&end_date=&status=&sort_by=&sort_order=&per_page=
  Future<PaginatedMaterialRequestResponse> getList({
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

    final response = await http.get(_url('/', query), headers: _headers);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        'Gagal memuat material requests: ${response.statusCode} ${response.body}',
      );
    }
    final jsonMap = json.decode(response.body) as Map<String, dynamic>;
    return PaginatedMaterialRequestResponse.fromJson(jsonMap);
  }

  // GET /api/material-requests/{id}
  Future<MaterialRequest> getDetail(String id) async {
    final response = await http.get(_url('/$id'), headers: _headers);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        'Gagal memuat detail material request: ${response.statusCode} ${response.body}',
      );
    }
    final jsonMap = json.decode(response.body) as Map<String, dynamic>;
    final data = jsonMap['data'] is Map<String, dynamic>
        ? jsonMap['data']
        : <String, dynamic>{};
    return MaterialRequest.fromJson(Map<String, dynamic>.from(data));
  }

  // POST /api/material-requests/add
  Future<MaterialRequest> create({
    required DateTime requestedDate,
    required DateTime dueDate,
    required String reason,
    required List<Map<String, dynamic>> details, // {item_id, quantity}
  }) async {
    final body = json.encode({
      'requested_date': requestedDate.toIso8601String(),
      'due_date': dueDate.toIso8601String(),
      'reason': reason,
      'details': details,
    });

    final response = await http.post(
      _url('/add'),
      headers: _headers,
      body: body,
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        'Gagal membuat material request: ${response.statusCode} ${response.body}',
      );
    }
    final jsonMap = json.decode(response.body) as Map<String, dynamic>;
    final data = jsonMap['data'] is Map<String, dynamic>
        ? jsonMap['data']
        : <String, dynamic>{};
    return MaterialRequest.fromJson(Map<String, dynamic>.from(data));
  }

  // PUT /api/material-requests/{id}/update
  Future<MaterialRequest> update({
    required String id,
    DateTime? requestedDate,
    DateTime? dueDate,
    String? reason,
    required List<Map<String, dynamic>> details, // full replace
  }) async {
    final payload = <String, dynamic>{
      if (requestedDate != null)
        'requested_date': requestedDate.toIso8601String(),
      if (dueDate != null) 'due_date': dueDate.toIso8601String(),
      if (reason != null) 'reason': reason,
      'details': details,
    };

    final response = await http.put(
      _url('/$id/update'),
      headers: _headers,
      body: json.encode(payload),
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        'Gagal mengubah material request: ${response.statusCode} ${response.body}',
      );
    }
    final jsonMap = json.decode(response.body) as Map<String, dynamic>;
    final data = jsonMap['data'] is Map<String, dynamic>
        ? jsonMap['data']
        : <String, dynamic>{};
    return MaterialRequest.fromJson(Map<String, dynamic>.from(data));
  }

  // DELETE /api/material-requests/{id}/delete
  Future<void> delete(String id) async {
    final response = await http.delete(_url('/$id/delete'), headers: _headers);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        'Gagal menghapus material request: ${response.statusCode} ${response.body}',
      );
    }
  }

  // PUT /api/material-requests/{id}/approve-area-manager
  Future<MaterialRequest> approveAreaManager(String id) async {
    final response = await http.put(
      _url('/$id/approve-area-manager'),
      headers: _headers,
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        'Gagal approve material request: ${response.statusCode} ${response.body}',
      );
    }
    final jsonMap = json.decode(response.body) as Map<String, dynamic>;
    final data = jsonMap['data'] is Map<String, dynamic>
        ? jsonMap['data']
        : <String, dynamic>{};
    return MaterialRequest.fromJson(Map<String, dynamic>.from(data));
  }

  // PUT /api/material-requests/{id}/reject { rejected_reason }
  Future<MaterialRequest> reject(
    String id, {
    required String rejectedReason,
  }) async {
    final body = json.encode({'rejected_reason': rejectedReason});
    final response = await http.put(
      _url('/$id/reject'),
      headers: _headers,
      body: body,
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        'Gagal reject material request: ${response.statusCode} ${response.body}',
      );
    }
    final jsonMap = json.decode(response.body) as Map<String, dynamic>;
    final data = jsonMap['data'] is Map<String, dynamic>
        ? jsonMap['data']
        : <String, dynamic>{};
    return MaterialRequest.fromJson(Map<String, dynamic>.from(data));
  }
}
