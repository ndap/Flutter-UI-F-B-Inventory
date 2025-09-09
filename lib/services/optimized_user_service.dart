import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../utils/http_client_optimizer.dart';
import '../api.dart';

/// Optimized User Service dengan performance improvements
class OptimizedUserService {
  static const String _baseUrl = Api.baseUrl;

  // Cache untuk user data
  static Map<String, dynamic>? _userCache;
  static DateTime? _lastCacheTime;
  static const Duration _cacheTTL = Duration(minutes: 10);

  /// Get current user dengan optimasi caching dan error handling
  static Future<Map<String, dynamic>> getCurrentUser() async {
    try {
      // Check cache first
      if (_isCacheValid()) {
        return {
          'success': true,
          'data': _userCache,
          'message': 'User data retrieved from cache',
          'cached': true,
        };
      }

      // Make optimized HTTP request
      final response = await HttpClientOptimizer.makeRequest(
        'GET',
        '/user',
        requireAuth: true,
        enableDeduplication: true,
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);

        // Update cache
        if (responseData['data'] != null) {
          _userCache = responseData['data'];
          _lastCacheTime = DateTime.now();
        }

        return {
          'success': true,
          'data': responseData['data'],
          'message': 'User data retrieved successfully',
          'cached': false,
        };
      } else {
        return {
          'success': false,
          'message': 'Failed to get user data',
          'status_code': response.statusCode,
        };
      }
    } catch (e) {
      debugPrint('OptimizedUserService.getCurrentUser error: $e');

      // Return cached data if available
      if (_userCache != null) {
        return {
          'success': true,
          'data': _userCache,
          'message': 'User data retrieved from cache (fallback)',
          'cached': true,
          'warning': 'Using cached data due to network error',
        };
      }

      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  /// Update user profile dengan optimasi
  static Future<Map<String, dynamic>> updateProfile({
    required Map<String, dynamic> profileData,
  }) async {
    try {
      final response = await HttpClientOptimizer.makeRequest(
        'POST',
        '/profile/update',
        body: jsonEncode(profileData),
        requireAuth: true,
        enableDeduplication: false, // Don't deduplicate update requests
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);

        // Update cache dengan data baru
        if (responseData['data'] != null) {
          _userCache = responseData['data'];
          _lastCacheTime = DateTime.now();
        }

        return {
          'success': true,
          'data': responseData['data'],
          'message': 'Profile updated successfully',
        };
      } else {
        return {
          'success': false,
          'message': 'Failed to update profile',
          'status_code': response.statusCode,
        };
      }
    } catch (e) {
      debugPrint('OptimizedUserService.updateProfile error: $e');
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  /// Change password dengan optimasi
  static Future<Map<String, dynamic>> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    try {
      if (newPassword != confirmPassword) {
        return {
          'success': false,
          'message': 'New password and confirmation do not match',
        };
      }

      if (newPassword.length < 6) {
        return {
          'success': false,
          'message': 'New password must be at least 6 characters',
        };
      }

      final response = await HttpClientOptimizer.makeRequest(
        'PUT',
        '/profile/change-password',
        body: jsonEncode({
          'current_password': currentPassword,
          'new_password': newPassword,
          'new_password_confirmation': confirmPassword,
        }),
        requireAuth: true,
        enableDeduplication: false,
      );

      if (response.statusCode == 200) {
        return {'success': true, 'message': 'Password changed successfully'};
      } else {
        final responseData = jsonDecode(response.body);
        return {
          'success': false,
          'message': responseData['message'] ?? 'Failed to change password',
          'status_code': response.statusCode,
        };
      }
    } catch (e) {
      debugPrint('OptimizedUserService.changePassword error: $e');
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  /// Get user by ID dengan optimasi
  static Future<Map<String, dynamic>> getUserById(String employeeId) async {
    try {
      final response = await HttpClientOptimizer.makeRequest(
        'GET',
        '/users/$employeeId',
        requireAuth: true,
        enableDeduplication: true,
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        return {
          'success': true,
          'data': responseData['data'],
          'message': 'User data retrieved successfully',
        };
      } else {
        return {
          'success': false,
          'message': 'Failed to get user data',
          'status_code': response.statusCode,
        };
      }
    } catch (e) {
      debugPrint('OptimizedUserService.getUserById error: $e');
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  /// Approve user dengan optimasi
  static Future<Map<String, dynamic>> approveUser(String employeeId) async {
    try {
      final response = await HttpClientOptimizer.makeRequest(
        'PUT',
        '/users/$employeeId/approve-user',
        requireAuth: true,
        enableDeduplication: false,
      );

      if (response.statusCode == 200) {
        return {'success': true, 'message': 'User approved successfully'};
      } else {
        final responseData = jsonDecode(response.body);
        return {
          'success': false,
          'message': responseData['message'] ?? 'Failed to approve user',
          'status_code': response.statusCode,
        };
      }
    } catch (e) {
      debugPrint('OptimizedUserService.approveUser error: $e');
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  /// Deactivate user dengan optimasi
  static Future<Map<String, dynamic>> deactivateUser(String employeeId) async {
    try {
      final response = await HttpClientOptimizer.makeRequest(
        'PUT',
        '/users/$employeeId/deactivate',
        requireAuth: true,
        enableDeduplication: false,
      );

      if (response.statusCode == 200) {
        return {'success': true, 'message': 'User deactivated successfully'};
      } else {
        final responseData = jsonDecode(response.body);
        return {
          'success': false,
          'message': responseData['message'] ?? 'Failed to deactivate user',
          'status_code': response.statusCode,
        };
      }
    } catch (e) {
      debugPrint('OptimizedUserService.deactivateUser error: $e');
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  /// Reactivate user dengan optimasi
  static Future<Map<String, dynamic>> reactivateUser(String employeeId) async {
    try {
      final response = await HttpClientOptimizer.makeRequest(
        'PUT',
        '/users/$employeeId/reactivate',
        requireAuth: true,
        enableDeduplication: false,
      );

      if (response.statusCode == 200) {
        return {'success': true, 'message': 'User reactivated successfully'};
      } else {
        final responseData = jsonDecode(response.body);
        return {
          'success': false,
          'message': responseData['message'] ?? 'Failed to reactivate user',
          'status_code': response.statusCode,
        };
      }
    } catch (e) {
      debugPrint('OptimizedUserService.reactivateUser error: $e');
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  /// Get all users dengan optimasi dan pagination
  static Future<Map<String, dynamic>> getAllUsers({
    int page = 1,
    int limit = 20,
    String? search,
  }) async {
    try {
      final queryParams = <String, String>{
        'page': page.toString(),
        'limit': limit.toString(),
      };

      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }

      final queryString = queryParams.entries
          .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
          .join('&');

      final response = await HttpClientOptimizer.makeRequest(
        'GET',
        '/users?$queryString',
        requireAuth: true,
        enableDeduplication: true,
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        return {
          'success': true,
          'data': responseData['data'],
          'pagination': responseData['pagination'],
          'message': 'Users retrieved successfully',
        };
      } else {
        return {
          'success': false,
          'message': 'Failed to get users',
          'status_code': response.statusCode,
        };
      }
    } catch (e) {
      debugPrint('OptimizedUserService.getAllUsers error: $e');
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  /// Clear cache
  static void clearCache() {
    _userCache = null;
    _lastCacheTime = null;
  }

  /// Check if cache is valid
  static bool _isCacheValid() {
    if (_userCache == null || _lastCacheTime == null) return false;
    return DateTime.now().difference(_lastCacheTime!) < _cacheTTL;
  }

  /// Get cache info
  static Map<String, dynamic> getCacheInfo() {
    return {
      'has_cache': _userCache != null,
      'cache_time': _lastCacheTime?.toIso8601String(),
      'cache_valid': _isCacheValid(),
      'cache_age_minutes': _lastCacheTime != null
          ? DateTime.now().difference(_lastCacheTime!).inMinutes
          : null,
    };
  }

  /// Preload user data
  static Future<void> preloadUserData() async {
    try {
      await getCurrentUser();
    } catch (e) {
      debugPrint('OptimizedUserService.preloadUserData error: $e');
    }
  }
}
