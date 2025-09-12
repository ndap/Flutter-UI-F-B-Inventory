import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import '../api.dart';
import 'authService/auth_service.dart';
import 'profile_service.dart';
import '../utils/image_utils.dart';
import '../models/change_password.dart';

class UserService {
  static const String _baseUrl = Api.baseUrl;
  static const Duration _requestTimeout = Duration(seconds: 10);
  static const Duration _cacheTimeout = Duration(minutes: 3);

  static final Map<String, dynamic> _userCache = {};
  static DateTime? _lastCacheTime;
  static http.Client? _httpClient;

  static http.Client get _client {
    _httpClient ??= http.Client();
    return _httpClient!;
  }

  static void dispose() {
    _httpClient?.close();
    _httpClient = null;
    _userCache.clear();
    _lastCacheTime = null;
  }

  static bool get _isCacheValid {
    if (_lastCacheTime == null) return false;
    return DateTime.now().difference(_lastCacheTime!) < _cacheTimeout;
  }

  static void _clearCache() {
    _userCache.clear();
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

  static Future<Map<String, dynamic>> updateProfileImage(
    dynamic imageData,
  ) async {
    try {
      debugPrint('UserService: Starting optimized profile image update...');

      // Validate image data size before upload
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
      debugPrint('UserService.updateProfileImage error: $e');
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
      debugPrint('UserService.deleteProfileImage error: $e');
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
      final token = await AuthService.getValidToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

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
      debugPrint('UserService.approveUser error: $e');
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
      debugPrint('UserService.rejectUser error: $e');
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
      final token = await _getAuthToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await http
          .put(
            Uri.parse('$_baseUrl/users/$employeeId/deactivate'),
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
          'message': responseData['message'] ?? 'User deactivated successfully',
          'data': responseData['data'],
        };
      } else if (response.statusCode == 404) {
        throw Exception('User tidak ditemukan');
      } else if (response.statusCode == 401) {
        throw Exception('Sesi login telah berakhir. Silakan login kembali.');
      } else if (response.statusCode == 403) {
        throw Exception(
          responseData['message'] ??
              'Anda tidak memiliki permission untuk deactivate user',
        );
      } else if (response.statusCode == 400) {
        throw Exception(
          responseData['message'] ?? 'Data tidak valid untuk deactivate user',
        );
      } else if (response.statusCode == 500) {
        throw Exception(
          responseData['message'] ??
              'Terjadi kesalahan server saat deactivate user',
        );
      } else {
        throw Exception(
          responseData['message'] ??
              'Gagal deactivate user. Status code: ${response.statusCode}',
        );
      }
    } catch (e) {
      debugPrint('UserService.deactivateUser error: $e');
      return {
        'success': false,
        'message': e.toString().contains('Exception:')
            ? e.toString().replaceFirst('Exception: ', '')
            : 'Kesalahan jaringan: $e',
      };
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
      debugPrint('UserService.updateUserData error: $e');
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
      debugPrint('UserService.updateUserRole error: $e');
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
        throw Exception('User tidak ditemukan');
      } else if (response.statusCode == 401) {
        throw Exception('Sesi login telah berakhir. Silakan login kembali.');
      } else if (response.statusCode == 403) {
        throw Exception(
          responseData['message'] ??
              'Anda tidak memiliki permission untuk reactivate user',
        );
      } else if (response.statusCode == 400) {
        throw Exception(
          responseData['message'] ?? 'Data tidak valid untuk reactivate user',
        );
      } else if (response.statusCode == 500) {
        throw Exception(
          responseData['message'] ??
              'Terjadi kesalahan server saat reactivate user',
        );
      } else {
        throw Exception(
          responseData['message'] ??
              'Gagal reactivate user. Status code: ${response.statusCode}',
        );
      }
    } catch (e) {
      debugPrint('UserService.reactivateUser error: $e');
      return {
        'success': false,
        'message': e.toString().contains('Exception:')
            ? e.toString().replaceFirst('Exception: ', '')
            : 'Kesalahan jaringan: $e',
      };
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
      debugPrint('UserService.getUserStatistics error: $e');
      return {
        'success': false,
        'message': e.toString().contains('Exception:')
            ? e.toString().replaceFirst('Exception: ', '')
            : 'Network error: $e',
      };
    }
  }

  /// Change user password
  static Future<Map<String, dynamic>> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    try {
      debugPrint('UserService: Starting password change...');

      final token = await _getAuthToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      // Create request object
      final request = ChangePasswordRequest(
        currentPassword: currentPassword,
        newPassword: newPassword,
        confirmPassword: confirmPassword,
      );

      final response = await _client
          .put(
            Uri.parse('$_baseUrl/profile/change-password'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode(request.toJson()),
          )
          .timeout(_requestTimeout);

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': responseData['message'] ?? 'Password berhasil diubah',
          'data': responseData,
        };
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

        return {
          'success': false,
          'message': 'Validation failed: ${errorMessages.join(', ')}',
          'errors': errors,
        };
      } else if (response.statusCode == 401) {
        _clearCache();
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception(responseData['message'] ?? 'Failed to change password');
      }
    } catch (e) {
      debugPrint('UserService.changePassword error: $e');
      return {
        'success': false,
        'message': e.toString().contains('Exception:')
            ? e.toString().replaceFirst('Exception: ', '')
            : 'Network error: $e',
      };
    }
  }
}
