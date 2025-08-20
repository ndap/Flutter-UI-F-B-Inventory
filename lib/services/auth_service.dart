import 'dart:io';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import '../api.dart';
import 'user_service.dart';

class AuthService {
  Future<Map<String, dynamic>> register({
    required String employeeId,
    required String name,
    required String email,
    required String phone,
    required String storeLocation,
    required String area,
    required String position,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      // Validation
      if (password != passwordConfirmation) {
        return {
          'success': false,
          'message': 'Password confirmation does not match',
        };
      }

      if (password.length < 6) {
        return {
          'success': false,
          'message': 'Password must be at least 6 characters',
        };
      }

      // Prepare request data
      final requestData = {
        'employee_id': employeeId,
        'full_name': name,
        'email': email,
        'phone': phone,
        'position': position,
        'password': password,
        'password_confirmation': passwordConfirmation,
      };

      // Add store_location and area based on position
      if (position == 'User Outlet' && storeLocation.isNotEmpty) {
        requestData['store_location'] = storeLocation;
      } else if (position == 'Area Manager' && area.isNotEmpty) {
        requestData['area'] = area;
      }

      // Make API request
      final response = await http
          .post(
            Uri.parse('${Api.baseUrl}/register'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(requestData),
          )
          .timeout(const Duration(seconds: 30));

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        // Registration successful
        return {
          'success': true,
          'message': 'Registration successful',
          'data': responseData,
        };
      } else {
        // Registration failed
        String errorMessage = 'Registration failed';
        if (responseData is Map<String, dynamic>) {
          if (responseData.containsKey('message')) {
            errorMessage = responseData['message'];
          } else if (responseData.containsKey('errors')) {
            final errors = responseData['errors'] as Map<String, dynamic>;
            errorMessage = errors.values.first.toString();
          }
        }

        return {'success': false, 'message': errorMessage};
      }
    } catch (e) {
      debugPrint('Register error: $e');
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  Future<Map<String, dynamic>> login({
    required String login, // Changed from email to login to match your API
    required String password,
    bool rememberMe = false,
  }) async {
    try {
      debugPrint('Attempting login with: $login');

      final response = await http
          .post(
            Uri.parse('${Api.baseUrl}/login'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({
              'login': login,
              'password': password,
              'remember': rememberMe,
            }),
          )
          .timeout(const Duration(seconds: 30));

      final responseData = jsonDecode(response.body);
      debugPrint('Login response status: ${response.statusCode}');
      debugPrint('Login response body: $responseData');

      if (response.statusCode == 200) {
        // Login successful
        final user = responseData['user'];
        final token = responseData['token'];
        final userStatus = responseData['user_status'] ?? 'approved';

        // Save to SharedPreferences dengan validasi
        final prefs = await SharedPreferences.getInstance();
        
        // Clear existing data first
        await prefs.remove('auth_token');
        await prefs.remove('user');
        
        // Save new data
        final tokenSaved = await prefs.setString('auth_token', token);
        final userSaved = await prefs.setString('user', jsonEncode(user));
        
        // Force commit to storage
        await prefs.reload();
        
        // Verify token was saved
        final savedToken = prefs.getString('auth_token');
        final savedUser = prefs.getString('user');
        
        print('DEBUG AuthService: Token save operation: $tokenSaved');
        print('DEBUG AuthService: User save operation: $userSaved');
        print('DEBUG AuthService: Token saved successfully: ${savedToken != null}');
        print('DEBUG AuthService: User data saved successfully: ${savedUser != null}');
        
        if (savedToken != null) {
          print('DEBUG AuthService: Saved token preview: ${savedToken.substring(0, savedToken.length > 20 ? 20 : savedToken.length)}...');
          print('DEBUG AuthService: Token matches original: ${savedToken == token}');
        } else {
          print('DEBUG AuthService: ERROR - Token not saved properly!');
          throw Exception('Failed to save authentication token');
        }
        
        print('DEBUG AuthService: SharedPreferences keys after save: ${prefs.getKeys()}');
        
        // Additional verification - try to retrieve immediately
        final immediateToken = prefs.getString('auth_token');
        if (immediateToken == null) {
          print('DEBUG AuthService: CRITICAL ERROR - Token disappeared after save!');
          throw Exception('Token storage failed - SharedPreferences issue');
        }

        return {
          'success': true,
          'message': 'Login berhasil',
          'data': {'token': token, 'user': user},
          'user_status': userStatus,
        };
      } else if (response.statusCode == 403) {
        // User exists but not approved
        final userStatus = responseData['user_status'] ?? 'pending';

        return {
          'success': false,
          'message':
              responseData['message'] ??
              'Akun Anda masih menunggu persetujuan admin.',
          'user_status': userStatus,
        };
      } else {
        // Login failed
        String errorMessage = 'Login gagal';
        if (responseData is Map<String, dynamic>) {
          if (responseData.containsKey('message')) {
            errorMessage = responseData['message'];
          }
        }

        return {'success': false, 'message': errorMessage};
      }
    } catch (e) {
      debugPrint('Login error: $e');
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  // Method untuk memvalidasi token
  static Future<bool> validateToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      
      if (token == null) {
        print('DEBUG AuthService: No token to validate');
        return false;
      }
      
      print('DEBUG AuthService: Validating token...');
      final response = await http.get(
        Uri.parse('${Api.baseUrl}/user'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(Duration(seconds: 10));
      
      if (response.statusCode == 200) {
        print('DEBUG AuthService: Token is valid');
        return true;
      } else if (response.statusCode == 401) {
        print('DEBUG AuthService: Token is invalid, clearing...');
        await prefs.remove('auth_token');
        await prefs.remove('user');
        return false;
      } else {
        print('DEBUG AuthService: Token validation failed with status: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      print('DEBUG AuthService: Token validation error: $e');
      return false;
    }
  }
  
  // Method untuk mendapatkan token yang valid (dengan auto-refresh jika perlu)
  static Future<String?> getValidToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      
      if (token == null) {
        print('DEBUG AuthService: No token available');
        return null;
      }
      
      // Validasi token
      final isValid = await validateToken();
      if (isValid) {
        return token;
      } else {
        print('DEBUG AuthService: Token invalid, user needs to login again');
        return null;
      }
    } catch (e) {
      print('DEBUG AuthService: Error getting valid token: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token == null) {
        // If no token, just clear local data
        await prefs.remove('auth_token');
        await prefs.remove('user');
        return {'success': true, 'message': 'Logout successful'};
      }

      debugPrint('Attempting logout with token: ${token.substring(0, 10)}...');

      // Make API request to logout endpoint
      final response = await http
          .delete(
            Uri.parse('${Api.baseUrl}/profile/logout'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 30));

      final responseData = jsonDecode(response.body);
      debugPrint('Logout response status: ${response.statusCode}');
      debugPrint('Logout response body: $responseData');

      // Always remove local data regardless of API response
      await prefs.remove('auth_token');
      await prefs.remove('user');

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': responseData['message'] ?? 'Logout successful'
        };
      } else {
        // Even if API fails, we still consider logout successful locally
        return {
          'success': true,
          'message': 'Logout successful (local)'
        };
      }
    } catch (e) {
      debugPrint('Logout error: $e');
      
      // Always clear local data even if API call fails
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('auth_token');
        await prefs.remove('user');
      } catch (prefError) {
        debugPrint('Error clearing preferences: $prefError');
      }
      
      // Return success even if API fails, as local logout is what matters most
      return {
        'success': true,
        'message': 'Logout successful (local)'
      };
    }
  }

  // Helper untuk mendapatkan token dari SharedPreferences
  static Future<String?> _getAuthToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  // Method untuk check apakah user sudah login
  static Future<bool> isLoggedIn() async {
    final token = await _getAuthToken();
    return token != null;
  }

  // Get current user
  Future<Map<String, dynamic>?> getCurrentUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString('user');

      if (userJson != null) {
        return jsonDecode(userJson);
      }

      return null;
    } catch (e) {
      debugPrint('Get Current User Error: $e');
      return null;
    }
  }

  // Method untuk forgot password
  Future<Map<String, dynamic>> forgotPassword({required String email}) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 1000));

    // Dummy validation
    if (!email.contains('@')) {
      return {
        'success': false,
        'message': 'Please enter a valid email address',
      };
    }

    return {
      'success': true,
      'message': 'Reset password link sent to your email',
    };
  }

  // Method untuk verify token
  Future<Map<String, dynamic>> verifyToken({
    required String email,
    required String token,
  }) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 1000));

    // Dummy validation
    if (token.length < 6) {
      return {'success': false, 'message': 'Invalid or expired token'};
    }

    return {
      'success': true,
      'message': 'Token verified successfully',
      'data': {'email': email, 'token': token},
    };
  }

  // Method untuk reset password
  Future<Map<String, dynamic>> resetPassword({
    required String email,
    required String token,
    required String password,
    required String passwordConfirmation,
  }) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 1000));

    // Dummy validation
    if (password != passwordConfirmation) {
      return {
        'success': false,
        'message': 'Password confirmation does not match',
      };
    }

    if (password.length < 6) {
      return {
        'success': false,
        'message': 'Password must be at least 6 characters',
      };
    }

    return {'success': true, 'message': 'Password has been reset successfully'};
  }

  // todo = Method untuk update profile
  Future<Map<String, dynamic>> updateProfile({
    required String name,
    required String email,
    required String phone,
    required String position,
    required String outletName,
  }) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 1000));

    final allowedPositions = [
      'user_outlet',
      'administrator',
      'superadmin',
      'accounting',
      'area manager',
      'supply change management',
    ];

    if (!allowedPositions.contains(position.toLowerCase())) {
      return {'success': false, 'message': 'Posisi tidak valid'};
    }

    if (outletName.isEmpty) {
      return {'success': false, 'message': 'Outlet tidak ditemukan'};
    }

    // Dummy successful update
    final updatedUser = {
      'id': 1,
      'employee_id': 'EMP001',
      'name': name,
      'email': email,
      'phone': phone,
      'position': position,
      'outlet_name': outletName,
      'profile_picture': null,
    };

    // Save to SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user', jsonEncode(updatedUser));

    return {'success': true, 'data': updatedUser};
  }

  // Method untuk change password
  Future<Map<String, dynamic>> changePassword({
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  }) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 1000));

    // Dummy validation
    if (currentPassword != 'password123') {
      return {'success': false, 'message': 'Current password is incorrect'};
    }

    if (password != passwordConfirmation) {
      return {
        'success': false,
        'message': 'Password confirmation does not match',
      };
    }

    if (password.length < 6) {
      return {
        'success': false,
        'message': 'Password must be at least 6 characters',
      };
    }

    return {'success': true, 'message': 'Password changed successfully'};
  }

  // Method untuk update profile picture
  Future<Map<String, dynamic>> updateProfilePicture(File imageFile) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 2000));

    // Dummy successful update
    final updatedUser = {
      'id': 1,
      'employee_id': 'EMP001',
      'name': 'John Doe',
      'email': 'john@example.com',
      'phone': '+6281234567890',
      'position': 'user_outlet',
      'outlet_name': 'Mono',
      'profile_picture': 'dummy_profile_picture.jpg',
    };

    // Save to SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user', jsonEncode(updatedUser));

    return {'success': true, 'data': updatedUser};
  }

  Future<Map<String, dynamic>> getProfile() async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 500));

    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString('user');

    if (userJson != null) {
      final user = jsonDecode(userJson);
      return {'success': true, 'data': user};
    }

    return {'success': false, 'message': 'No profile data found'};
  }

  // Method untuk mendapatkan data user dari API
  Future<Map<String, dynamic>> getUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token == null) {
        return {'success': false, 'message': 'No authentication token found'};
      }

      debugPrint('Fetching user data from API...');
      final response = await http
          .get(
            Uri.parse('${Api.baseUrl}/user'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 10));

      debugPrint('Get user response status: ${response.statusCode}');
      debugPrint('Get user response body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        return {
          'success': true,
          'message': 'User data retrieved successfully',
          'data': responseData,
        };
      } else {
        return {'success': false, 'message': 'Failed to get user data'};
      }
    } catch (e) {
      debugPrint('Get user error: $e');
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  // Method untuk mengambil data positions dari API
  Future<List<String>> getPositions() async {
    try {
      debugPrint('Fetching positions from: ${Api.baseUrl}/positions');
      final response = await http
          .get(
            Uri.parse('${Api.baseUrl}/positions'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 10));

      debugPrint('Positions response status: ${response.statusCode}');
      debugPrint('Positions response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        debugPrint('Positions parsed data: $data');

        if (data is List) {
          // Format: [{"position_id": 1, "position_name": "User Outlet"}, ...]
          final positionNames = data
              .map((position) => position['position_name'] as String)
              .toList();
          debugPrint('Extracted position names (direct array): $positionNames');
          return positionNames;
        } else if (data is Map<String, dynamic> && data.containsKey('data')) {
          // Format: {"data": [{"position_id": 1, "position_name": "User Outlet"}, ...]}
          final positions = data['data'] as List;
          final positionNames = positions
              .map((position) => position['position_name'] as String)
              .toList();
          debugPrint('Extracted position names (from data): $positionNames');
          return positionNames;
        } else {
          debugPrint('Unexpected data format: ${data.runtimeType}');
          debugPrint('Data content: $data');
        }
      } else {
        debugPrint('API returned status code: ${response.statusCode}');
        debugPrint('Response body: ${response.body}');
      }
      debugPrint('No positions data found or invalid response');
      // Return empty array jika API tidak tersedia
      return [];
    } catch (e) {
      debugPrint('Get positions error: $e');
      // Return empty array jika terjadi error
      return [];
    }
  }

  // Method untuk mengambil data areas dari API
  Future<List<String>> getAreas() async {
    try {
      debugPrint('Fetching areas from: ${Api.baseUrl}/areas');
      final response = await http
          .get(
            Uri.parse('${Api.baseUrl}/areas'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 10));

      debugPrint('Areas response status: ${response.statusCode}');
      debugPrint('Areas response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        debugPrint('Areas parsed data: $data');

        if (data is List) {
          // Format: [{"area_id": "AREA-001", "area_name": "Jakarta"}, ...]
          final areaNames = data
              .map((area) => area['area_name'] as String)
              .toList();
          debugPrint('Extracted area names (direct array): $areaNames');
          return areaNames;
        } else if (data is Map<String, dynamic> && data.containsKey('data')) {
          // Format: {"data": [{"area_id": "AREA-001", "area_name": "Jakarta"}, ...]}
          final areas = data['data'] as List;
          final areaNames = areas
              .map((area) => area['area_name'] as String)
              .toList();
          debugPrint('Extracted area names (from data): $areaNames');
          return areaNames;
        } else {
          debugPrint('Unexpected data format: ${data.runtimeType}');
        }
      } else {
        debugPrint('API returned status code: ${response.statusCode}');
      }
      debugPrint('No areas data found or invalid response');
      // Return empty array jika API tidak tersedia
      return [];
    } catch (e) {
      debugPrint('Get areas error: $e');
      // Return empty array jika terjadi error
      return [];
    }
  }

  // Method untuk mengambil data store locations dari API
  Future<List<String>> getStoreLocations() async {
    try {
      debugPrint(
        'Fetching store locations from: ${Api.baseUrl}/store-locations',
      );
      final response = await http
          .get(
            Uri.parse('${Api.baseUrl}/store-locations'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 10));

      debugPrint('Store locations response status: ${response.statusCode}');
      debugPrint('Store locations response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        debugPrint('Store locations parsed data: $data');

        if (data is List) {
          // Format: [{"store_location_id": "STL-001", "store_name": "Haus Jakarta 1"}, ...]
          final storeNames = data
              .map((store) => store['store_name'] as String)
              .toList();
          debugPrint('Extracted store names (direct array): $storeNames');
          return storeNames;
        } else if (data is Map<String, dynamic> && data.containsKey('data')) {
          // Format: {"data": [{"store_location_id": "STL-001", "store_name": "Haus Jakarta 1"}, ...]}
          final stores = data['data'] as List;
          final storeNames = stores
              .map((store) => store['store_name'] as String)
              .toList();
          debugPrint('Extracted store names (from data): $storeNames');
          return storeNames;
        } else {
          debugPrint('Unexpected data format: ${data.runtimeType}');
        }
      } else {
        debugPrint('API returned status code: ${response.statusCode}');
      }
      debugPrint('No store locations data found or invalid response');
      // Return empty array jika API tidak tersedia
      return [];
    } catch (e) {
      debugPrint('Get store locations error: $e');
      // Return empty array jika terjadi error
      return [];
    }
  }
}
