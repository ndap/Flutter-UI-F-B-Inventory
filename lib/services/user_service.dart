import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import '../api.dart';
import 'auth_service.dart';
import 'profile_service.dart';

/// Service class for handling user operations
///
/// This service provides methods to manage users including
/// profile management, user CRUD operations, and authentication.
/// All methods include proper error handling and authentication.
class UserService {
  static const String _baseUrl = Api.baseUrl;

  /// Timeout duration for API requests
  static const Duration _requestTimeout = Duration(seconds: 30);

  /// Helper method to get authentication token
  static Future<String?> _getAuthToken() async {
    return await AuthService.getValidToken();
  }

  /// Helper method to get profile image URL
  ///
  /// [imagePath] The image path from the server
  ///
  /// Returns a complete URL for the profile image
  static String getProfileImageUrl(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) return '';

    // Extract filename from path
    String filename = imagePath;
    if (imagePath.contains('/')) {
      filename = imagePath.split('/').last;
    }

    // Use the profile-image endpoint for better security and caching
    String baseUrl = Api.baseUrl;
    if (baseUrl.endsWith('/api')) {
      baseUrl = baseUrl.substring(0, baseUrl.length - 4);
    }

    return '$baseUrl/profile-image/$filename';
  }

  /// Get current logged-in user data
  ///
  /// Returns a map with success status and user data
  ///
  /// Throws [Exception] if the API request fails
  static Future<Map<String, dynamic>> getCurrentUser() async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await http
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
        return {
          'success': true,
          'data': responseData['data'],
          'message': 'User data retrieved successfully',
        };
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception(responseData['message'] ?? 'Failed to get user data');
      }
    } catch (e) {
      debugPrint('UserService.getCurrentUser error: $e');
      return {
        'success': false,
        'message': e.toString().contains('Exception:')
            ? e.toString().replaceFirst('Exception: ', '')
            : 'Network error: $e',
      };
    }
  }

  /// Update user profile information
  ///
  /// [fullName] User's full name
  /// [email] User's email address
  /// [phone] User's phone number
  /// [positionId] User's position ID
  /// [storeLocationId] User's store location ID
  /// [areaId] User's area ID
  ///
  /// Returns a map with success status and updated user data
  ///
  /// Throws [Exception] if the API request fails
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

      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$_baseUrl/profile/update'),
      );

      request.headers.addAll({
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      });

      // Add text fields
      if (fullName != null && fullName.trim().isNotEmpty) {
        request.fields['full_name'] = fullName.trim();
      }
      if (email != null && email.trim().isNotEmpty) {
        request.fields['email'] = email.trim();
      }
      if (phone != null && phone.trim().isNotEmpty) {
        request.fields['phone'] = phone.trim();
      }
      if (positionId != null && positionId.trim().isNotEmpty) {
        request.fields['position_id'] = positionId.trim();
      }
      if (storeLocationId != null && storeLocationId.trim().isNotEmpty) {
        request.fields['store_location_id'] = storeLocationId.trim();
      }
      if (areaId != null && areaId.trim().isNotEmpty) {
        request.fields['area_id'] = areaId.trim();
      }

      final streamedResponse = await request.send().timeout(_requestTimeout);
      final response = await http.Response.fromStream(streamedResponse);
      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        // Update local storage
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user', jsonEncode(responseData['data']));

        return {
          'success': true,
          'message': responseData['message'] ?? 'Profile updated successfully',
          'data': responseData['data'],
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

        throw Exception('Validation failed: ${errorMessages.join(', ')}');
      } else if (response.statusCode == 401) {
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

  /// Update user profile image
  ///
  /// [imageData] Image data (File for native, Uint8List for web)
  ///
  /// Returns a map with success status and updated profile data
  ///
  /// Throws [Exception] if the API request fails
  static Future<Map<String, dynamic>> updateProfileImage(
    dynamic imageData,
  ) async {
    try {
      debugPrint('UserService: Starting profile image update...');
      debugPrint('UserService: Platform: ${kIsWeb ? "Web" : "Native"}');
      debugPrint('UserService: Image data type: ${imageData.runtimeType}');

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

      // Handle different platforms
      if (kIsWeb) {
        // Web platform - use Uint8List
        if (imageData is Uint8List) {
          debugPrint('UserService: Adding Uint8List image for web platform');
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
        // Native platform - use File
        if (imageData is File) {
          debugPrint('UserService: Adding File image for native platform');
          request.files.add(
            await http.MultipartFile.fromPath('photo_profile', imageData.path),
          );
        } else {
          throw Exception('Invalid image data type for native platform');
        }
      }

      debugPrint('UserService: Sending request to: ${request.url}');
      final streamedResponse = await request.send().timeout(_requestTimeout);
      final response = await http.Response.fromStream(streamedResponse);
      final responseData = jsonDecode(response.body);

      debugPrint('UserService: Response status: ${response.statusCode}');
      debugPrint('UserService: Response body: $responseData');

      if (response.statusCode == 200) {
        // Update local storage with new profile image URL
        final prefs = await SharedPreferences.getInstance();
        final currentUser = prefs.getString('user');
        if (currentUser != null) {
          final userData = jsonDecode(currentUser);
          // Update with the new photo_profile path from response
          userData['photo_profile'] = responseData['data']['photo_profile'];
          await prefs.setString('user', jsonEncode(userData));
          debugPrint('UserService: Local storage updated with photo_profile: ${responseData['data']['photo_profile']}');
        }

        // Notify ProfileImageManager to update all components
        final profileManager = ProfileImageManager();
        await profileManager.updateProfileImage(
          responseData['data']['photo_profile'],
        );
        debugPrint('UserService: ProfileImageManager notified with new image path');

        return {
          'success': true,
          'message':
              responseData['message'] ?? 'Profile image updated successfully',
          'data': responseData['data'],
        };
      } else if (response.statusCode == 401) {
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

  /// Delete user profile image
  ///
  /// Returns a map with success status and message
  ///
  /// Throws [Exception] if the API request fails
  static Future<Map<String, dynamic>> deleteProfileImage() async {
    try {
      debugPrint('UserService: Starting profile image deletion...');

      final token = await _getAuthToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await http
          .delete(
            Uri.parse('$_baseUrl/profile-image/delete-image'),
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(_requestTimeout);

      final responseData = jsonDecode(response.body);

      debugPrint('UserService: Delete response status: ${response.statusCode}');
      debugPrint('UserService: Delete response body: $responseData');

      if (response.statusCode == 200) {
        // Update local storage
        final prefs = await SharedPreferences.getInstance();
        final currentUser = prefs.getString('user');
        if (currentUser != null) {
          final userData = jsonDecode(currentUser);
          userData['photo_profile'] = null;
          await prefs.setString('user', jsonEncode(userData));
          debugPrint('UserService: Local storage updated after deletion');
        }

        // Notify ProfileImageManager to update all components
        final profileManager = ProfileImageManager();
        await profileManager.clearProfileImage();
        debugPrint('UserService: ProfileImageManager notified for deletion');

        return {
          'success': true,
          'message':
              responseData['message'] ?? 'Profile image deleted successfully',
          'data': responseData['data'],
        };
      } else if (response.statusCode == 401) {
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
