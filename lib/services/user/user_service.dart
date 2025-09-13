import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import '../../config/api.dart';
import 'auth_service.dart';
import 'profile_service.dart';
import '../../utils/image_utils.dart';
import '../../utils/http_client_optimizer.dart';

class UserService {
  static const String _baseUrl = Api.baseUrl;
  static const Duration _requestTimeout = Duration(seconds: 10);
  static const Duration _cacheTimeout = Duration(minutes: 10);

  static Map<String, dynamic>? _userCache;
  static DateTime? _lastCacheTime;
  static http.Client? _httpClient;

  static http.Client get _client {
    _httpClient ??= http.Client();
    return _httpClient!;
  }

  static void dispose() {
    _httpClient?.close();
    _httpClient = null;
    _userCache = null;
    _lastCacheTime = null;
  }

  static bool get _isCacheValid {
    if (_userCache == null || _lastCacheTime == null) return false;
    return DateTime.now().difference(_lastCacheTime!) < _cacheTimeout;
  }

  static void _clearCache() {
    _userCache = null;
    _lastCacheTime = null;
  }

  static Future<String?> _getAuthToken() async {
    return await AuthService.getValidToken();
  }

  static String getProfileImageUrl(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) return '';

    String filename = imagePath.contains('/')
        ? imagePath.split('/').last
        : imagePath;
    String baseUrl = Api.baseUrl.endsWith('/api')
        ? Api.baseUrl.substring(0, Api.baseUrl.length - 4)
        : Api.baseUrl;

    return '$baseUrl/profile-image/$filename';
  }

  static Future<Map<String, dynamic>> getCurrentUser() async {
    try {
      if (_isCacheValid) {
        return {
          'success': true,
          'data': _userCache,
          'message': 'User data retrieved from cache',
          'cached': true,
        };
      }

      final response = await HttpClientOptimizer.makeRequest(
        'GET',
        '/user',
        requireAuth: true,
        enableDeduplication: true,
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);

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

      final fields = <String, String>{};
      if (fullName?.trim().isNotEmpty == true) {
        fields['full_name'] = fullName!.trim();
      }
      if (email?.trim().isNotEmpty == true) fields['email'] = email!.trim();
      if (phone?.trim().isNotEmpty == true) fields['phone'] = phone!.trim();
      if (positionId?.trim().isNotEmpty == true) {
        fields['position_id'] = positionId!.trim();
      }
      if (storeLocationId?.trim().isNotEmpty == true) {
        fields['store_location_id'] = storeLocationId!.trim();
      }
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
        if (responseData['data'] != null) {
          _userCache = responseData['data'];
          _lastCacheTime = DateTime.now();
        }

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
      return {
        'success': false,
        'message': e.toString().contains('Exception:')
            ? e.toString().replaceFirst('Exception: ', '')
            : 'Network error: $e',
      };
    }
  }

  static Future<Map<String, dynamic>> updateProfileImage(
    dynamic imageData,
  ) async {
    try {
      int imageSize = 0;
      if (kIsWeb && imageData is Uint8List) {
        imageSize = imageData.length;
      } else if (!kIsWeb && imageData is File) {
        imageSize = await imageData.length();
      }

      if (imageSize > 0 && !ImageUtils.isValidFileSize(imageSize)) {
        return {
          'success': false,
          'message':
              'File size too large. Maximum allowed: ${ImageUtils.getFileSizeString(ImageUtils.maxFileSizeBytes)}',
        };
      }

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
        _clearCache();
        final prefs = await SharedPreferences.getInstance();
        final currentUser = prefs.getString('user');
        if (currentUser != null) {
          final userData = jsonDecode(currentUser);
          userData['photo_profile'] = responseData['data']['photo_profile'];
          await prefs.setString('user', jsonEncode(userData));
        }

        final profileManager = ProfileImageManager();
        await profileManager.updateProfileImage(
          responseData['data']['photo_profile'],
        );

        return {
          'success': true,
          'message':
              responseData['message'] ?? 'Profile image updated successfully',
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
      return {
        'success': false,
        'message': e.toString().contains('Exception:')
            ? e.toString().replaceFirst('Exception: ', '')
            : 'Network error: $e',
      };
    }
  }

  static Future<Map<String, dynamic>> deleteProfileImage() async {
    try {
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
        _clearCache();
        final prefs = await SharedPreferences.getInstance();
        final currentUser = prefs.getString('user');
        if (currentUser != null) {
          final userData = jsonDecode(currentUser);
          userData['photo_profile'] = null;
          await prefs.setString('user', jsonEncode(userData));
        }

        final profileManager = ProfileImageManager();
        await profileManager.clearProfileImage();

        return {
          'success': true,
          'message':
              responseData['message'] ?? 'Profile image deleted successfully',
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
      return {
        'success': false,
        'message': e.toString().contains('Exception:')
            ? e.toString().replaceFirst('Exception: ', '')
            : 'Network error: $e',
      };
    }
  }

  static Future<Map<String, dynamic>> getAllUsers({
    String? search,
    String? role,
    String? status,
    String? sortBy,
    String? sortOrder,
    int? page,
    int? perPage,
    int? isActive,
  }) async {
    try {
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
      if (isActive != null) queryParams['isActive'] = isActive.toString();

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
        final usersData = responseData['data'] ?? responseData;
        return {
          'success': true,
          'data': usersData is List ? usersData : [usersData],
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
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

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
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  static Future<Map<String, dynamic>> approveUser(
    String employeeId, {
    String? positionId,
    String? areaId,
    String? storeLocationId,
  }) async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final Map<String, dynamic> body = {};
      if (positionId != null && positionId.trim().isNotEmpty) {
        body['position_id'] = positionId.trim();
      }
      if (areaId != null && areaId.trim().isNotEmpty) {
        body['area_id'] = areaId.trim();
      }
      if (storeLocationId != null && storeLocationId.trim().isNotEmpty) {
        body['store_location_id'] = storeLocationId.trim();
      }

      final response = await http
          .put(
            Uri.parse('$_baseUrl/users/$employeeId/approve-user'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode(body),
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
        throw Exception('User tidak ditemukan');
      } else if (response.statusCode == 401) {
        throw Exception('Sesi login telah berakhir. Silakan login kembali.');
      } else if (response.statusCode == 403) {
        throw Exception(
          responseData['message'] ??
              'Anda tidak memiliki permission untuk approve user',
        );
      } else if (response.statusCode == 400) {
        throw Exception(
          responseData['message'] ?? 'Data tidak valid untuk approve user',
        );
      } else if (response.statusCode == 422) {
        throw Exception(
          responseData['message'] ?? 'Data yang dikirim tidak valid',
        );
      } else if (response.statusCode == 500) {
        throw Exception(
          responseData['message'] ??
              'Terjadi kesalahan server saat approve user',
        );
      } else {
        throw Exception(
          responseData['message'] ??
              'Gagal approve user. Status code: ${response.statusCode}',
        );
      }
    } catch (e) {
      return {
        'success': false,
        'message': e.toString().contains('Exception:')
            ? e.toString().replaceFirst('Exception: ', '')
            : 'Kesalahan jaringan: $e',
      };
    }
  }

  static Future<Map<String, dynamic>> rejectUser(String employeeId) async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await http
          .delete(
            Uri.parse('$_baseUrl/users/$employeeId/reject'),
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
      return {
        'success': false,
        'message': e.toString().contains('Exception:')
            ? e.toString().replaceFirst('Exception: ', '')
            : 'Network error: $e',
      };
    }
  }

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
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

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
      return {
        'success': false,
        'message': e.toString().contains('Exception:')
            ? e.toString().replaceFirst('Exception: ', '')
            : 'Network error: $e',
      };
    }
  }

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
      return {
        'success': false,
        'message': e.toString().contains('Exception:')
            ? e.toString().replaceFirst('Exception: ', '')
            : 'Network error: $e',
      };
    }
  }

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
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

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
      return {
        'success': false,
        'message': e.toString().contains('Exception:')
            ? e.toString().replaceFirst('Exception: ', '')
            : 'Network error: $e',
      };
    }
  }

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
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  static void clearCache() {
    _userCache = null;
    _lastCacheTime = null;
  }

  static Map<String, dynamic> getCacheInfo() {
    return {
      'has_cache': _userCache != null,
      'cache_time': _lastCacheTime?.toIso8601String(),
      'cache_valid': _isCacheValid,
      'cache_age_minutes': _lastCacheTime != null
          ? DateTime.now().difference(_lastCacheTime!).inMinutes
          : null,
    };
  }

  static Future<void> preloadUserData() async {
    try {
      await getCurrentUser();
    } catch (e) {
      print('Error preloading user data: $e');
    }
  }
}
