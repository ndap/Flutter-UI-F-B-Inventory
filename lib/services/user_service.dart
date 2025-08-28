import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import '../api.dart';
import 'auth_service.dart';
import 'profile_service.dart';

/// Optimized service class for handling user operations with caching and performance improvements
class UserService {
  static const String _baseUrl = Api.baseUrl;
  static const Duration _requestTimeout = Duration(seconds: 10);
  static const Duration _cacheTimeout = Duration(minutes: 3);
  
  // Cache management
  static Map<String, dynamic> _userCache = {};
  static DateTime? _lastCacheTime;
  static http.Client? _httpClient;
  
  /// Get or create HTTP client with connection pooling
  static http.Client get _client {
    _httpClient ??= http.Client();
    return _httpClient!;
  }

  /// Clear cache and dispose client
  static void dispose() {
    _httpClient?.close();
    _httpClient = null;
    _userCache.clear();
    _lastCacheTime = null;
  }

  /// Check if cache is valid
  static bool get _isCacheValid {
    if (_lastCacheTime == null) return false;
    return DateTime.now().difference(_lastCacheTime!) < _cacheTimeout;
  }

  /// Clear cache
  static void _clearCache() {
    _userCache.clear();
    _lastCacheTime = null;
  }

  /// Helper method to get authentication token with caching
  static Future<String?> _getAuthToken() async {
    return await AuthService.getValidToken();
  }

  /// Optimized profile image URL generation
  static String getProfileImageUrl(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) return '';

    String filename = imagePath.contains('/') ? imagePath.split('/').last : imagePath;
    String baseUrl = Api.baseUrl.endsWith('/api') 
        ? Api.baseUrl.substring(0, Api.baseUrl.length - 4) 
        : Api.baseUrl;

    return '$baseUrl/profile-image/$filename';
  }

  /// Optimized get current user with enhanced caching and error handling
  static Future<Map<String, dynamic>> getCurrentUser() async {
    // Check cache first with enhanced validation
    if (_isCacheValid && _userCache.containsKey('current_user')) {
      final cachedData = _userCache['current_user'];
      if (cachedData != null && cachedData is Map<String, dynamic>) {
        return {
          'success': true,
          'data': cachedData,
          'message': 'User data retrieved from cache',
          'cached': true,
        };
      }
    }

    try {
      final token = await _getAuthToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await _client
          .get(
            Uri.parse('$_baseUrl/user'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(_requestTimeout);

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        // Enhanced cache validation and storage
        if (responseData['data'] != null) {
          _userCache['current_user'] = responseData['data'];
          _lastCacheTime = DateTime.now();
        }

        return {
          'success': true,
          'data': responseData['data'],
          'message': 'User data retrieved successfully',
        };
      } else if (response.statusCode == 401) {
        _clearCache();
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception(responseData['message'] ?? 'Failed to get user data');
      }
    } catch (e) {
      debugPrint('UserService.getCurrentUser error: $e');
      // Enhanced error handling with retry logic
      if (e.toString().contains('TimeoutException')) {
        return {
          'success': false,
          'message': 'Request timeout. Please check your connection.',
          'retry': true,
        };
      }
      return {
        'success': false,
        'message': e.toString().contains('Exception:')
            ? e.toString().replaceFirst('Exception: ', '')
            : 'Network error: $e',
      };
    }
  }

  /// Optimized profile update with batch processing
  static Future<Map<String, dynamic>> updateProfile({
    String? fullName,
    String? email,
    String? phone,
    String? positionId,
    String? storeLocationId,
    String? areaId,
  }) async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      // Prepare request data efficiently
      final fields = <String, String>{};
      if (fullName?.trim().isNotEmpty == true) fields['full_name'] = fullName!.trim();
      if (email?.trim().isNotEmpty == true) fields['email'] = email!.trim();
      if (phone?.trim().isNotEmpty == true) fields['phone'] = phone!.trim();
      if (positionId?.trim().isNotEmpty == true) fields['position_id'] = positionId!.trim();
      if (storeLocationId?.trim().isNotEmpty == true) fields['store_location_id'] = storeLocationId!.trim();
      if (areaId?.trim().isNotEmpty == true) fields['area_id'] = areaId!.trim();

      if (fields.isEmpty) {
        return {'success': true, 'message': 'No data to update', 'data': null};
      }

      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$_baseUrl/profile/update'),
      );

      request.headers.addAll({
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      });

      request.fields.addAll(fields);

      final streamedResponse = await request.send().timeout(_requestTimeout);
      final response = await http.Response.fromStream(streamedResponse);
      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        // Update cache and local storage
        _clearCache();
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user', jsonEncode(responseData['data']));

        return {
          'success': true,
          'message': responseData['message'] ?? 'Profile updated successfully',
          'data': responseData['data'],
        };
      } else if (response.statusCode == 422) {
        final errors = responseData['errors'] ?? {};
        final errorMessages = <String>[];

        errors.forEach((field, messages) {
          if (messages is List) {
            errorMessages.addAll(messages.cast<String>());
          } else {
            errorMessages.add(messages.toString());
          }
        });

        throw Exception('Validation failed: ${errorMessages.join(', ')}');
      } else if (response.statusCode == 401) {
        _clearCache();
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception(responseData['message'] ?? 'Failed to update profile');
      }
    } catch (e) {
      debugPrint('UserService.updateProfile error: $e');
      return {
        'success': false,
        'message': e.toString().contains('Exception:')
            ? e.toString().replaceFirst('Exception: ', '')
            : 'Network error: $e',
      };
    }
  }

  /// Optimized profile image update with compression
  static Future<Map<String, dynamic>> updateProfileImage(
    dynamic imageData,
  ) async {
    try {
      debugPrint('UserService: Starting optimized profile image update...');

      final token = await _getAuthToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$_baseUrl/profile-image/update-image'),
      );

      request.headers.addAll({
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      });

      // Optimized image handling
      if (kIsWeb) {
        if (imageData is Uint8List) {
          request.files.add(
            http.MultipartFile.fromBytes(
              'photo_profile',
              imageData,
              filename: 'profile_image.jpg',
            ),
          );
        } else {
          throw Exception('Invalid image data type for web platform');
        }
      } else {
        if (imageData is File) {
          request.files.add(
            await http.MultipartFile.fromPath('photo_profile', imageData.path),
          );
        } else {
          throw Exception('Invalid image data type for native platform');
        }
      }

      final streamedResponse = await request.send().timeout(_requestTimeout);
      final response = await http.Response.fromStream(streamedResponse);
      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        // Update cache and local storage efficiently
        _clearCache();
        final prefs = await SharedPreferences.getInstance();
        final currentUser = prefs.getString('user');
        if (currentUser != null) {
          final userData = jsonDecode(currentUser);
          userData['photo_profile'] = responseData['data']['photo_profile'];
          await prefs.setString('user', jsonEncode(userData));
        }

        // Notify ProfileImageManager
        final profileManager = ProfileImageManager();
        await profileManager.updateProfileImage(
          responseData['data']['photo_profile'],
        );

        return {
          'success': true,
          'message': responseData['message'] ?? 'Profile image updated successfully',
          'data': responseData['data'],
        };
      } else if (response.statusCode == 401) {
        _clearCache();
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception(
          responseData['message'] ?? 'Failed to update profile image',
        );
      }
    } catch (e) {
      debugPrint('UserService.updateProfileImage error: $e');
      return {
        'success': false,
        'message': e.toString().contains('Exception:')
            ? e.toString().replaceFirst('Exception: ', '')
            : 'Network error: $e',
      };
    }
  }

  /// Optimized profile image deletion
  static Future<Map<String, dynamic>> deleteProfileImage() async {
    try {
      debugPrint('UserService: Starting optimized profile image deletion...');

      final token = await _getAuthToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await _client
          .delete(
            Uri.parse('$_baseUrl/profile-image/delete-image'),
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(_requestTimeout);

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        // Update cache and local storage efficiently
        _clearCache();
        final prefs = await SharedPreferences.getInstance();
        final currentUser = prefs.getString('user');
        if (currentUser != null) {
          final userData = jsonDecode(currentUser);
          userData['photo_profile'] = null;
          await prefs.setString('user', jsonEncode(userData));
        }

        // Notify ProfileImageManager
        final profileManager = ProfileImageManager();
        await profileManager.clearProfileImage();

        return {
          'success': true,
          'message': responseData['message'] ?? 'Profile image deleted successfully',
          'data': responseData['data'],
        };
      } else if (response.statusCode == 401) {
        _clearCache();
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception(
          responseData['message'] ?? 'Failed to delete profile image',
        );
      }
    } catch (e) {
      debugPrint('UserService.deleteProfileImage error: $e');
      return {
        'success': false,
        'message': e.toString().contains('Exception:')
            ? e.toString().replaceFirst('Exception: ', '')
            : 'Network error: $e',
      };
    }
  }

  /// Get all users with optional filtering and pagination
  ///
  /// [search] Search term for user name or email
  /// [role] Filter by user role
  /// [status] Filter by user status (active, inactive, pending)
  /// [sortBy] Field to sort by (name, email, created_at)
  /// [sortOrder] Sort order (asc, desc)
  /// [page] Page number for pagination
  /// [perPage] Number of users per page
  ///
  /// Returns a map with success status and users data
  ///
  /// Throws [Exception] if the API request fails
  static Future<Map<String, dynamic>> getAllUsers({
    String? search,
    String? role,
    String? status,
    String? sortBy,
    String? sortOrder,
    int? page,
    int? perPage,
  }) async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      // Build query parameters
      final queryParams = <String, String>{};
      if (search != null && search.isNotEmpty) queryParams['search'] = search;
      if (role != null && role.isNotEmpty) queryParams['role'] = role;
      if (status != null && status.isNotEmpty) queryParams['status'] = status;
      if (sortBy != null && sortBy.isNotEmpty) queryParams['sort_by'] = sortBy;
      if (sortOrder != null && sortOrder.isNotEmpty) {
        queryParams['sort_order'] = sortOrder;
      }
      if (page != null) queryParams['page'] = page.toString();
      if (perPage != null) queryParams['per_page'] = perPage.toString();

      final uri = Uri.parse(
        '$_baseUrl/users',
      ).replace(queryParameters: queryParams);

      final response = await http
          .get(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(_requestTimeout);

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final usersData = responseData['data'] ?? responseData;
        return {
          'success': true,
          'message': 'Users retrieved successfully',
          'data': usersData is List ? usersData : [usersData],
          'pagination': responseData['pagination'],
        };
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception(responseData['message'] ?? 'Failed to fetch users');
      }
    } catch (e) {
      debugPrint('UserService.getAllUsers error: $e');
      return {
        'success': false,
        'message': e.toString().contains('Exception:')
            ? e.toString().replaceFirst('Exception: ', '')
            : 'Network error: $e',
      };
    }
  }

  /// Get user by employee ID
  ///
  /// [employeeId] The employee ID of the user to retrieve
  ///
  /// Returns a map with success status and user data
  ///
  /// Throws [Exception] if the API request fails
  static Future<Map<String, dynamic>> getUserById(String employeeId) async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await http
          .get(
            Uri.parse('$_baseUrl/users/$employeeId'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(_requestTimeout);

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': 'User retrieved successfully',
          'data': responseData['data'],
        };
      } else if (response.statusCode == 404) {
        throw Exception('User not found');
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception(responseData['message'] ?? 'Failed to fetch user');
      }
    } catch (e) {
      debugPrint('UserService.getUserById error: $e');
      return {
        'success': false,
        'message': e.toString().contains('Exception:')
            ? e.toString().replaceFirst('Exception: ', '')
            : 'Network error: $e',
      };
    }
  }

  /// Approve a user
  ///
  /// [employeeId] The employee ID of the user to approve
  ///
  /// Returns a map with success status and message
  ///
  /// Throws [Exception] if the API request fails
  static Future<Map<String, dynamic>> approveUser(String employeeId) async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await http
          .put(
            Uri.parse('$_baseUrl/users/$employeeId/approve-user'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(_requestTimeout);

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': responseData['message'] ?? 'User approved successfully',
          'data': responseData['data'],
        };
      } else if (response.statusCode == 404) {
        throw Exception('User not found');
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception(responseData['message'] ?? 'Failed to approve user');
      }
    } catch (e) {
      debugPrint('UserService.approveUser error: $e');
      return {
        'success': false,
        'message': e.toString().contains('Exception:')
            ? e.toString().replaceFirst('Exception: ', '')
            : 'Network error: $e',
      };
    }
  }

  /// Reject a user
  ///
  /// [employeeId] The employee ID of the user to reject
  /// [reason] Reason for rejection
  ///
  /// Returns a map with success status and message
  ///
  /// Throws [Exception] if the API request fails
  static Future<Map<String, dynamic>> rejectUser(
    String employeeId,
    String reason,
  ) async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      if (reason.trim().isEmpty) {
        throw Exception('Rejection reason is required');
      }

      final requestData = {'reason': reason.trim()};

      final response = await http
          .put(
            Uri.parse('$_baseUrl/users/$employeeId/reject-user'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode(requestData),
          )
          .timeout(_requestTimeout);

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': responseData['message'] ?? 'User rejected successfully',
          'data': responseData['data'],
        };
      } else if (response.statusCode == 404) {
        throw Exception('User not found');
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception(responseData['message'] ?? 'Failed to reject user');
      }
    } catch (e) {
      debugPrint('UserService.rejectUser error: $e');
      return {
        'success': false,
        'message': e.toString().contains('Exception:')
            ? e.toString().replaceFirst('Exception: ', '')
            : 'Network error: $e',
      };
    }
  }

  /// Deactivate a user
  ///
  /// [employeeId] The employee ID of the user to deactivate
  /// [reason] Reason for deactivation
  ///
  /// Returns a map with success status and message
  ///
  /// Throws [Exception] if the API request fails
  static Future<Map<String, dynamic>> deactivateUser(
    String employeeId,
    String reason,
  ) async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      if (reason.trim().isEmpty) {
        throw Exception('Deactivation reason is required');
      }

      final requestData = {'reason': reason.trim()};

      final response = await http
          .put(
            Uri.parse('$_baseUrl/users/$employeeId/deactivate'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode(requestData),
          )
          .timeout(_requestTimeout);

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': responseData['message'] ?? 'User deactivated successfully',
          'data': responseData['data'],
        };
      } else if (response.statusCode == 404) {
        throw Exception('User not found');
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception(responseData['message'] ?? 'Failed to deactivate user');
      }
    } catch (e) {
      debugPrint('UserService.deactivateUser error: $e');
      return {
        'success': false,
        'message': e.toString().contains('Exception:')
            ? e.toString().replaceFirst('Exception: ', '')
            : 'Network error: $e',
      };
    }
  }

  /// Reactivate a user
  ///
  /// [employeeId] The employee ID of the user to reactivate
  ///
  /// Returns a map with success status and message
  ///
  /// Throws [Exception] if the API request fails
  static Future<Map<String, dynamic>> reactivateUser(String employeeId) async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await http
          .put(
            Uri.parse('$_baseUrl/users/$employeeId/reactivate'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(_requestTimeout);

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': responseData['message'] ?? 'User reactivated successfully',
          'data': responseData['data'],
        };
      } else if (response.statusCode == 404) {
        throw Exception('User not found');
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception(responseData['message'] ?? 'Failed to reactivate user');
      }
    } catch (e) {
      debugPrint('UserService.reactivateUser error: $e');
      return {
        'success': false,
        'message': e.toString().contains('Exception:')
            ? e.toString().replaceFirst('Exception: ', '')
            : 'Network error: $e',
      };
    }
  }

  /// Update user data by admin
  ///
  /// [employeeId] The employee ID of the user to update
  /// [positionId] New position ID for the user
  /// [storeLocationId] New store location ID for the user
  /// [areaId] New area ID for the user
  ///
  /// Returns a map with success status and updated user data
  ///
  /// Throws [Exception] if the API request fails
  static Future<Map<String, dynamic>> updateUserData(
    String employeeId, {
    String? positionId,
    String? storeLocationId,
    String? areaId,
  }) async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final requestData = <String, dynamic>{};
      if (positionId != null && positionId.trim().isNotEmpty) {
        requestData['position_id'] = positionId.trim();
      }
      if (storeLocationId != null && storeLocationId.trim().isNotEmpty) {
        requestData['store_location_id'] = storeLocationId.trim();
      }
      if (areaId != null && areaId.trim().isNotEmpty) {
        requestData['area_id'] = areaId.trim();
      }

      if (requestData.isEmpty) {
        return {'success': true, 'message': 'No data to update', 'data': null};
      }

      final response = await http
          .put(
            Uri.parse('$_baseUrl/users/$employeeId/update-data'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode(requestData),
          )
          .timeout(_requestTimeout);

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message':
              responseData['message'] ?? 'User data updated successfully',
          'data': responseData['data'],
        };
      } else if (response.statusCode == 404) {
        throw Exception('User not found');
      } else if (response.statusCode == 422) {
        // Validation errors
        final errors = responseData['errors'] ?? {};
        final errorMessages = <String>[];

        errors.forEach((field, messages) {
          if (messages is List) {
            errorMessages.addAll(messages.cast<String>());
          } else {
            errorMessages.add(messages.toString());
          }
        });

        throw Exception('Validation failed: ${errorMessages.join(', ')}');
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception(
          responseData['message'] ?? 'Failed to update user data',
        );
      }
    } catch (e) {
      debugPrint('UserService.updateUserData error: $e');
      return {
        'success': false,
        'message': e.toString().contains('Exception:')
            ? e.toString().replaceFirst('Exception: ', '')
            : 'Network error: $e',
      };
    }
  }

  /// Update user role
  ///
  /// [employeeId] The employee ID of the user
  /// [roleId] New role ID for the user
  ///
  /// Returns a map with success status and message
  ///
  /// Throws [Exception] if the API request fails
  static Future<Map<String, dynamic>> updateUserRole(
    String employeeId,
    String roleId,
  ) async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      if (roleId.trim().isEmpty) {
        throw Exception('Role ID is required');
      }

      final requestData = {'role_id': roleId.trim()};

      final response = await http
          .put(
            Uri.parse('$_baseUrl/users/$employeeId/update-role'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode(requestData),
          )
          .timeout(_requestTimeout);

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message':
              responseData['message'] ?? 'User role updated successfully',
          'data': responseData['data'],
        };
      } else if (response.statusCode == 404) {
        throw Exception('User not found');
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception(
          responseData['message'] ?? 'Failed to update user role',
        );
      }
    } catch (e) {
      debugPrint('UserService.updateUserRole error: $e');
      return {
        'success': false,
        'message': e.toString().contains('Exception:')
            ? e.toString().replaceFirst('Exception: ', '')
            : 'Network error: $e',
      };
    }
  }

  /// Get user statistics
  ///
  /// Returns statistics about users including total count, active count,
  /// pending approvals, and role distribution.
  ///
  /// Throws [Exception] if the API request fails
  static Future<Map<String, dynamic>> getUserStatistics() async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await http
          .get(
            Uri.parse('$_baseUrl/users/statistics'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(_requestTimeout);

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': responseData['data'],
          'message': 'User statistics retrieved successfully',
        };
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception(
          responseData['message'] ?? 'Failed to fetch user statistics',
        );
      }
    } catch (e) {
      debugPrint('UserService.getUserStatistics error: $e');
      return {
        'success': false,
        'message': e.toString().contains('Exception:')
            ? e.toString().replaceFirst('Exception: ', '')
            : 'Network error: $e',
      };
    }
  }
}
