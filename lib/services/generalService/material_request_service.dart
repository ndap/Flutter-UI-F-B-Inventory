import 'dart:convert';

import '../../config/api.dart';
import '../../models/material_request.dart';
import '../../utils/http_client_optimizer.dart';

class MaterialRequestService {
  final String token;

  MaterialRequestService(this.token);

  static List<Map<String, dynamic>>? _requestsCache;
  static DateTime? _lastCacheTime;
  static const Duration _cacheTTL = Duration(minutes: 5);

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

  static bool _isCacheValid() {
    if (_requestsCache == null || _lastCacheTime == null) return false;
    return DateTime.now().difference(_lastCacheTime!) < _cacheTTL;
  }

  static void clearCache() {
    _requestsCache = null;
    _lastCacheTime = null;
  }

  static Map<String, dynamic> getCacheInfo() {
    return {
      'has_cache': _requestsCache != null,
      'cache_time': _lastCacheTime?.toIso8601String(),
      'cache_valid': _isCacheValid(),
      'cache_age_minutes': _lastCacheTime != null
          ? DateTime.now().difference(_lastCacheTime!).inMinutes
          : null,
      'cached_items_count': _requestsCache?.length ?? 0,
    };
  }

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
    try {
      if (page == null || page == 1) {
        if (status == null &&
            search == null &&
            startDate == null &&
            endDate == null) {
          if (_isCacheValid()) {
            final cachedData = _requestsCache!;
            return PaginatedMaterialRequestResponse(
              data: cachedData
                  .map((item) => MaterialRequest.fromJson(item))
                  .toList(),
              currentPage: 1,
              lastPage: 1,
              perPage: perPage,
              total: cachedData.length,
            );
          }
        }
      }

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

      final response = await HttpClientOptimizer.makeRequest(
        'GET',
        '/material-requests?${Uri(queryParameters: query.map((k, v) => MapEntry(k, v.toString()))).query}',
        requireAuth: true,
        enableDeduplication: true,
      );

      if (response.statusCode == 200) {
        final jsonMap = json.decode(response.body) as Map<String, dynamic>;

        if (page == null || page == 1) {
          if (status == null &&
              search == null &&
              startDate == null &&
              endDate == null) {
            _requestsCache = List<Map<String, dynamic>>.from(
              jsonMap['data'] ?? [],
            );
            _lastCacheTime = DateTime.now();
          }
        }

        return PaginatedMaterialRequestResponse.fromJson(jsonMap);
      } else {
        throw Exception(
          'Gagal memuat material requests: ${response.statusCode} ${response.body}',
        );
      }
    } catch (e) {
      if (_requestsCache != null && (page == null || page == 1)) {
        final cachedData = _requestsCache!;
        return PaginatedMaterialRequestResponse(
          data: cachedData
              .map((item) => MaterialRequest.fromJson(item))
              .toList(),
          currentPage: 1,
          lastPage: 1,
          perPage: perPage,
          total: cachedData.length,
        );
      }

      rethrow;
    }
  }

  Future<MaterialRequest> getDetail(String id) async {
    try {
      final response = await HttpClientOptimizer.makeRequest(
        'GET',
        '/material-requests/$id',
        requireAuth: true,
        enableDeduplication: true,
      );

      if (response.statusCode == 200) {
        final jsonMap = json.decode(response.body) as Map<String, dynamic>;
        final data = jsonMap['data'] is Map<String, dynamic>
            ? jsonMap['data']
            : <String, dynamic>{};
        return MaterialRequest.fromJson(Map<String, dynamic>.from(data));
      } else {
        throw Exception(
          'Gagal memuat detail material request: ${response.statusCode} ${response.body}',
        );
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<MaterialRequest> create({
    required DateTime requestedDate,
    required DateTime dueDate,
    required String reason,
    required List<Map<String, dynamic>> details,
  }) async {
    try {
      final body = json.encode({
        'requested_date': requestedDate.toIso8601String(),
        'due_date': dueDate.toIso8601String(),
        'reason': reason,
        'details': details,
      });

      final response = await HttpClientOptimizer.makeRequest(
        'POST',
        '/material-requests/add',
        body: body,
        requireAuth: true,
        enableDeduplication: false,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final jsonMap = json.decode(response.body) as Map<String, dynamic>;
        final data = jsonMap['data'] is Map<String, dynamic>
            ? jsonMap['data']
            : <String, dynamic>{};

        clearCache();

        return MaterialRequest.fromJson(Map<String, dynamic>.from(data));
      } else {
        throw Exception(
          'Gagal membuat material request: ${response.statusCode} ${response.body}',
        );
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<MaterialRequest> update({
    required String id,
    DateTime? requestedDate,
    DateTime? dueDate,
    String? reason,
    required List<Map<String, dynamic>> details,
  }) async {
    try {
      final payload = <String, dynamic>{
        if (requestedDate != null)
          'requested_date': requestedDate.toIso8601String(),
        if (dueDate != null) 'due_date': dueDate.toIso8601String(),
        if (reason != null) 'reason': reason,
        'details': details,
      };

      final response = await HttpClientOptimizer.makeRequest(
        'PUT',
        '/material-requests/$id/update',
        body: json.encode(payload),
        requireAuth: true,
        enableDeduplication: false,
      );

      if (response.statusCode == 200) {
        final jsonMap = json.decode(response.body) as Map<String, dynamic>;
        final data = jsonMap['data'] is Map<String, dynamic>
            ? jsonMap['data']
            : <String, dynamic>{};

        clearCache();

        return MaterialRequest.fromJson(Map<String, dynamic>.from(data));
      } else {
        throw Exception(
          'Gagal mengubah material request: ${response.statusCode} ${response.body}',
        );
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<MaterialRequest> approveAreaManager(String id, {String? notes}) async {
    try {
      final response = await HttpClientOptimizer.makeRequest(
        'PUT',
        '/material-requests/$id/approve-area-manager',
        body: json.encode({if (notes != null) 'notes': notes}),
        requireAuth: true,
        enableDeduplication: false,
      );

      if (response.statusCode == 200) {
        final jsonMap = json.decode(response.body) as Map<String, dynamic>;
        final data = jsonMap['data'] is Map<String, dynamic>
            ? jsonMap['data']
            : <String, dynamic>{};

        clearCache();

        return MaterialRequest.fromJson(Map<String, dynamic>.from(data));
      } else {
        throw Exception(
          'Gagal approve material request: ${response.statusCode} ${response.body}',
        );
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<MaterialRequest> reject(
    String id, {
    required String rejectedReason,
  }) async {
    try {
      final body = json.encode({'rejected_reason': rejectedReason});
      final response = await HttpClientOptimizer.makeRequest(
        'PUT',
        '/material-requests/$id/reject',
        body: body,
        requireAuth: true,
        enableDeduplication: false,
      );

      if (response.statusCode == 200) {
        final jsonMap = json.decode(response.body) as Map<String, dynamic>;
        final data = jsonMap['data'] is Map<String, dynamic>
            ? jsonMap['data']
            : <String, dynamic>{};

        clearCache();

        return MaterialRequest.fromJson(Map<String, dynamic>.from(data));
      } else {
        throw Exception(
          'Gagal reject material request: ${response.statusCode} ${response.body}',
        );
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getMaterialRequestStats() async {
    try {
      final response = await HttpClientOptimizer.makeRequest(
        'GET',
        '/material-requests/stats',
        requireAuth: true,
        enableDeduplication: true,
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        return {
          'success': true,
          'data': responseData['data'],
          'message': 'Material request statistics retrieved successfully',
        };
      } else {
        return {
          'success': false,
          'message': 'Failed to get material request statistics',
          'status_code': response.statusCode,
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  Future<void> preloadMaterialRequests() async {
    try {
      await getList();
    } catch (e) {
      print('Error preloading material requests: $e');
    }
  }

  Future<Map<String, dynamic>> batchApprove({
    required List<String> requestIds,
    String? notes,
  }) async {
    try {
      final results = <Map<String, dynamic>>[];
      int successCount = 0;
      int failureCount = 0;

      for (final id in requestIds) {
        try {
          await approveAreaManager(id, notes: notes);
          results.add({
            'id': id,
            'success': true,
            'message': 'Material request approved successfully',
          });
          successCount++;
        } catch (e) {
          results.add({
            'id': id,
            'success': false,
            'message': 'Error: ${e.toString()}',
          });
          failureCount++;
        }
      }

      return {
        'success': failureCount == 0,
        'data': results,
        'summary': {
          'total': requestIds.length,
          'successful': successCount,
          'failed': failureCount,
        },
        'message':
            'Batch approval completed: $successCount successful, $failureCount failed',
      };
    } catch (e) {
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }
}
