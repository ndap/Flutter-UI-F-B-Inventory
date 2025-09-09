import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../utils/http_client_optimizer.dart';
import '../api.dart';

/// Optimized Material Request Service dengan performance improvements
class OptimizedMaterialRequestService {
  static const String _baseUrl = Api.baseUrl;

  // Cache untuk material requests
  static List<Map<String, dynamic>>? _requestsCache;
  static DateTime? _lastCacheTime;
  static const Duration _cacheTTL = Duration(minutes: 5);

  /// Get all material requests dengan optimasi caching
  static Future<Map<String, dynamic>> getAllMaterialRequests({
    int page = 1,
    int limit = 20,
    String? status,
    String? search,
    String? dateFrom,
    String? dateTo,
  }) async {
    try {
      // Check cache first (only for first page without filters)
      if (page == 1 &&
          status == null &&
          search == null &&
          dateFrom == null &&
          dateTo == null) {
        if (_isCacheValid()) {
          return {
            'success': true,
            'data': _requestsCache,
            'message': 'Material requests retrieved from cache',
            'cached': true,
          };
        }
      }

      // Build query parameters
      final queryParams = <String, String>{
        'page': page.toString(),
        'limit': limit.toString(),
      };

      if (status != null && status.isNotEmpty) {
        queryParams['status'] = status;
      }
      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }
      if (dateFrom != null && dateFrom.isNotEmpty) {
        queryParams['date_from'] = dateFrom;
      }
      if (dateTo != null && dateTo.isNotEmpty) {
        queryParams['date_to'] = dateTo;
      }

      final queryString = queryParams.entries
          .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
          .join('&');

      final response = await HttpClientOptimizer.makeRequest(
        'GET',
        '/material-requests?$queryString',
        requireAuth: true,
        enableDeduplication: true,
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);

        // Update cache for first page without filters
        if (page == 1 &&
            status == null &&
            search == null &&
            dateFrom == null &&
            dateTo == null) {
          _requestsCache = List<Map<String, dynamic>>.from(
            responseData['data'] ?? [],
          );
          _lastCacheTime = DateTime.now();
        }

        return {
          'success': true,
          'data': responseData['data'],
          'pagination': responseData['pagination'],
          'message': 'Material requests retrieved successfully',
          'cached': false,
        };
      } else {
        return {
          'success': false,
          'message': 'Failed to get material requests',
          'status_code': response.statusCode,
        };
      }
    } catch (e) {
      debugPrint(
        'OptimizedMaterialRequestService.getAllMaterialRequests error: $e',
      );

      // Return cached data if available
      if (_requestsCache != null && page == 1) {
        return {
          'success': true,
          'data': _requestsCache,
          'message': 'Material requests retrieved from cache (fallback)',
          'cached': true,
          'warning': 'Using cached data due to network error',
        };
      }

      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  /// Get material request by ID dengan optimasi
  static Future<Map<String, dynamic>> getMaterialRequestById(String id) async {
    try {
      final response = await HttpClientOptimizer.makeRequest(
        'GET',
        '/material-requests/$id',
        requireAuth: true,
        enableDeduplication: true,
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        return {
          'success': true,
          'data': responseData['data'],
          'message': 'Material request retrieved successfully',
        };
      } else {
        return {
          'success': false,
          'message': 'Failed to get material request',
          'status_code': response.statusCode,
        };
      }
    } catch (e) {
      debugPrint(
        'OptimizedMaterialRequestService.getMaterialRequestById error: $e',
      );
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  /// Create material request dengan optimasi
  static Future<Map<String, dynamic>> createMaterialRequest({
    required Map<String, dynamic> requestData,
  }) async {
    try {
      final response = await HttpClientOptimizer.makeRequest(
        'POST',
        '/material-requests/add',
        body: jsonEncode(requestData),
        requireAuth: true,
        enableDeduplication: false, // Don't deduplicate create requests
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = jsonDecode(response.body);

        // Clear cache to force refresh
        clearCache();

        return {
          'success': true,
          'data': responseData['data'],
          'message': 'Material request created successfully',
        };
      } else {
        final responseData = jsonDecode(response.body);
        return {
          'success': false,
          'message':
              responseData['message'] ?? 'Failed to create material request',
          'status_code': response.statusCode,
        };
      }
    } catch (e) {
      debugPrint(
        'OptimizedMaterialRequestService.createMaterialRequest error: $e',
      );
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  /// Update material request dengan optimasi
  static Future<Map<String, dynamic>> updateMaterialRequest({
    required String id,
    required Map<String, dynamic> requestData,
  }) async {
    try {
      final response = await HttpClientOptimizer.makeRequest(
        'PUT',
        '/material-requests/$id/update',
        body: jsonEncode(requestData),
        requireAuth: true,
        enableDeduplication: false,
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);

        // Clear cache to force refresh
        clearCache();

        return {
          'success': true,
          'data': responseData['data'],
          'message': 'Material request updated successfully',
        };
      } else {
        final responseData = jsonDecode(response.body);
        return {
          'success': false,
          'message':
              responseData['message'] ?? 'Failed to update material request',
          'status_code': response.statusCode,
        };
      }
    } catch (e) {
      debugPrint(
        'OptimizedMaterialRequestService.updateMaterialRequest error: $e',
      );
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  /// Approve material request (Area Manager) dengan optimasi
  static Future<Map<String, dynamic>> approveByAreaManager({
    required String id,
    String? notes,
  }) async {
    try {
      final response = await HttpClientOptimizer.makeRequest(
        'PUT',
        '/material-requests/$id/approve-area-manager',
        body: jsonEncode({if (notes != null) 'notes': notes}),
        requireAuth: true,
        enableDeduplication: false,
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);

        // Clear cache to force refresh
        clearCache();

        return {
          'success': true,
          'data': responseData['data'],
          'message': 'Material request approved by Area Manager',
        };
      } else {
        final responseData = jsonDecode(response.body);
        return {
          'success': false,
          'message':
              responseData['message'] ?? 'Failed to approve material request',
          'status_code': response.statusCode,
        };
      }
    } catch (e) {
      debugPrint(
        'OptimizedMaterialRequestService.approveByAreaManager error: $e',
      );
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  /// Reject material request dengan optimasi
  static Future<Map<String, dynamic>> rejectMaterialRequest({
    required String id,
    required String reason,
  }) async {
    try {
      final response = await HttpClientOptimizer.makeRequest(
        'PUT',
        '/material-requests/$id/reject',
        body: jsonEncode({'rejected_reason': reason}),
        requireAuth: true,
        enableDeduplication: false,
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);

        // Clear cache to force refresh
        clearCache();

        return {
          'success': true,
          'data': responseData['data'],
          'message': 'Material request rejected',
        };
      } else {
        final responseData = jsonDecode(response.body);
        return {
          'success': false,
          'message':
              responseData['message'] ?? 'Failed to reject material request',
          'status_code': response.statusCode,
        };
      }
    } catch (e) {
      debugPrint(
        'OptimizedMaterialRequestService.rejectMaterialRequest error: $e',
      );
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  /// Get material request statistics dengan optimasi
  static Future<Map<String, dynamic>> getMaterialRequestStats() async {
    try {
      final response = await HttpClientOptimizer.makeRequest(
        'GET',
        '/material-requests/stats',
        requireAuth: true,
        enableDeduplication: true,
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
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
      debugPrint(
        'OptimizedMaterialRequestService.getMaterialRequestStats error: $e',
      );
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  /// Clear cache
  static void clearCache() {
    _requestsCache = null;
    _lastCacheTime = null;
  }

  /// Check if cache is valid
  static bool _isCacheValid() {
    if (_requestsCache == null || _lastCacheTime == null) return false;
    return DateTime.now().difference(_lastCacheTime!) < _cacheTTL;
  }

  /// Get cache info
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

  /// Preload material requests
  static Future<void> preloadMaterialRequests() async {
    try {
      await getAllMaterialRequests();
    } catch (e) {
      debugPrint(
        'OptimizedMaterialRequestService.preloadMaterialRequests error: $e',
      );
    }
  }

  /// Batch operations untuk multiple requests
  static Future<Map<String, dynamic>> batchApprove({
    required List<String> requestIds,
    String? notes,
  }) async {
    try {
      final results = <Map<String, dynamic>>[];
      int successCount = 0;
      int failureCount = 0;

      for (final id in requestIds) {
        try {
          final result = await approveByAreaManager(id: id, notes: notes);
          results.add({
            'id': id,
            'success': result['success'],
            'message': result['message'],
          });

          if (result['success']) {
            successCount++;
          } else {
            failureCount++;
          }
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
      debugPrint('OptimizedMaterialRequestService.batchApprove error: $e');
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }
}
