import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import '../api.dart';
import 'Profile_service.dart';

class UserService {
  // Helper untuk mendapatkan token dari SharedPreferences
  static Future<String?> _getAuthToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  // Helper untuk mendapatkan URL profile image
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

  // Fungsi dari dafa: Mendapatkan user yang sedang login
  static Future<Map<String, dynamic>> getCurrentUser() async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        return {'success': false, 'message': 'No auth token found'};
      }

      final response = await http.get(
        Uri.parse('${Api.baseUrl}/user'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': responseData['data'],
        };
      } else {
        return {
          'success': false,
          'message': responseData['message'] ?? 'Failed to get user data',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: $e',
      };
    }
  }

  // Fungsi dari dafa: Update profile user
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
        return {'success': false, 'message': 'No auth token found'};
      }

      var request = http.MultipartRequest(
        'POST',
        Uri.parse('${Api.baseUrl}/profile/update'),
      );

      request.headers.addAll({
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      });

      // Add text fields
      if (fullName != null) {
        request.fields['full_name'] = fullName;
      }
      if (email != null) {
        request.fields['email'] = email;
      }
      if (phone != null) {
        request.fields['phone'] = phone;
      }
      if (positionId != null) {
        request.fields['position_id'] = positionId;
      }
      if (storeLocationId != null) {
        request.fields['store_location_id'] = storeLocationId;
      }
      if (areaId != null) {
        request.fields['area_id'] = areaId;
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        // Update local storage
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user', jsonEncode(responseData['data']));

        return {
          'success': true,
          'message': responseData['message'],
          'data': responseData['data'],
        };
      } else {
        return {
          'success': false,
          'message': responseData['message'] ?? 'Failed to update profile',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: $e',
      };
    }
  }

  // Method untuk update profile image
  static Future<Map<String, dynamic>> updateProfileImage(dynamic imageData) async {
    try {
      print('UserService: Starting profile image update...');
      print('UserService: Platform: ${kIsWeb ? "Web" : "Native"}');
      print('UserService: Image data type: ${imageData.runtimeType}');
      
      final token = await _getAuthToken();
      if (token == null) {
        print('UserService: No auth token found');
        return {'success': false, 'message': 'No auth token found'};
      }

      var request = http.MultipartRequest(
        'POST',
        Uri.parse('${Api.baseUrl}/profile-image/update-image'),
      );

      request.headers.addAll({
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      });

      // Handle different platforms
      if (kIsWeb) {
        // Web platform - use Uint8List
        if (imageData is Uint8List) {
          print('UserService: Adding Uint8List image for web platform');
          request.files.add(
            http.MultipartFile.fromBytes(
              'photo_profile',
              imageData,
              filename: 'profile_image.jpg',
            ),
          );
        } else {
          print('UserService: Invalid image data type for web: ${imageData.runtimeType}');
          return {
            'success': false,
            'message': 'Invalid image data for web platform',
          };
        }
      } else {
        // Native platform - use File
        if (imageData is File) {
          print('UserService: Adding File image for native platform');
          request.files.add(
            await http.MultipartFile.fromPath(
              'photo_profile',
              imageData.path,
            ),
          );
        } else {
          print('UserService: Invalid image data type for native: ${imageData.runtimeType}');
          return {
            'success': false,
            'message': 'Invalid image data for native platform',
          };
        }
      }

      print('UserService: Sending request to: ${request.url}');
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      final responseData = jsonDecode(response.body);
      
      print('UserService: Response status: ${response.statusCode}');
      print('UserService: Response body: $responseData');

      if (response.statusCode == 200) {
        // Update local storage with new profile image URL
        final prefs = await SharedPreferences.getInstance();
        final currentUser = prefs.getString('user');
        if (currentUser != null) {
          final userData = jsonDecode(currentUser);
          userData['photo_profile'] = responseData['data']['photo_profile'];
          await prefs.setString('user', jsonEncode(userData));
          print('UserService: Local storage updated');
        }

        // Notify ProfileImageManager untuk update semua komponen
        final profileManager = ProfileImageManager();
        await profileManager.updateProfileImage(responseData['data']['photo_profile']);
        print('UserService: ProfileImageManager notified');

        return {
          'success': true,
          'message': responseData['message'] ?? 'Profile image updated successfully',
          'data': responseData['data'],
        };
      } else {
        print('UserService: Request failed with status: ${response.statusCode}');
        return {
          'success': false,
          'message': responseData['message'] ?? 'Failed to update profile image',
        };
      }
    } catch (e) {
      print('UserService: Exception occurred: $e');
      return {
        'success': false,
        'message': 'Network error: $e',
      };
    }
  }

  // Method untuk delete profile image
  static Future<Map<String, dynamic>> deleteProfileImage() async {
    try {
      print('UserService: Starting profile image deletion...');
      
      final token = await _getAuthToken();
      if (token == null) {
        print('UserService: No auth token found');
        return {'success': false, 'message': 'No auth token found'};
      }

      final response = await http.delete(
        Uri.parse('${Api.baseUrl}/profile-image/delete-image'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final responseData = jsonDecode(response.body);
      
      print('UserService: Delete response status: ${response.statusCode}');
      print('UserService: Delete response body: $responseData');

      if (response.statusCode == 200) {
        // Update local storage
        final prefs = await SharedPreferences.getInstance();
        final currentUser = prefs.getString('user');
        if (currentUser != null) {
          final userData = jsonDecode(currentUser);
          userData['photo_profile'] = null;
          await prefs.setString('user', jsonEncode(userData));
          print('UserService: Local storage updated after deletion');
        }

        // Notify ProfileImageManager untuk update semua komponen
        final profileManager = ProfileImageManager();
        await profileManager.clearProfileImage();
        print('UserService: ProfileImageManager notified for deletion');

        return {
          'success': true,
          'message': responseData['message'] ?? 'Profile image deleted successfully',
          'data': responseData['data'],
        };
      } else {
        return {
          'success': false,
          'message': responseData['message'] ?? 'Failed to delete profile image',
        };
      }
    } catch (e) {
      print('UserService: Exception during deletion: $e');
      return {
        'success': false,
        'message': 'Network error: $e',
      };
    }
  }

  // Fungsi dari main: Mendapatkan semua user
  static Future<Map<String, dynamic>> getAllUsers() async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        return {
          'success': false,
          'message': 'No authentication token found',
        };
      }

      final response = await http.get(
        Uri.parse('${Api.baseUrl}/users'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 30));

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final usersData = responseData['data'] ?? responseData;
        return {
          'success': true,
          'message': 'Users retrieved successfully',
          'data': usersData is List ? usersData : [usersData],
        };
      } else {
        return {
          'success': false,
          'message': responseData['message'] ?? 'Failed to fetch users',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
      };
    }
  }

  // Fungsi dari main: Approve user
  static Future<Map<String, dynamic>> approveUser(String employeeId) async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        return {
          'success': false,
          'message': 'No authentication token found',
        };
      }

      final response = await http.put(
        Uri.parse('${Api.baseUrl}/users/$employeeId/approve-user'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 30));

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': responseData['message'] ?? 'User approved successfully',
          'data': responseData['data'],
        };
      } else {
        return {
          'success': false,
          'message': responseData['message'] ?? 'Failed to approve user',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
      };
    }
  }

  // Fungsi dari main: Mendapatkan user berdasarkan employee ID
  static Future<Map<String, dynamic>> getUserById(String employeeId) async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        return {
          'success': false,
          'message': 'No authentication token found',
        };
      }

      final response = await http.get(
        Uri.parse('${Api.baseUrl}/users/$employeeId'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 30));

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': 'User retrieved successfully',
          'data': responseData['data'],
        };
      } else {
        return {
          'success': false,
          'message': responseData['message'] ?? 'Failed to fetch user',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
      };
    }
  }
}