import 'dart:io';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import '../api.dart';
import 'user_service.dart';

class AuthService {
  static const String baseUrl = Api.baseUrl;

  // Secure storage instance
  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  // Storage keys
  static const String _tokenKey = 'auth_token';
  static const String _userDataKey = 'user_data';

  // Secure storage helper methods
  static Future<void> _saveToken(String token) async {
    await _secureStorage.write(key: _tokenKey, value: token);
  }

  static Future<String?> _getToken() async {
    return await _secureStorage.read(key: _tokenKey);
  }

  static Future<void> _saveUserData(Map<String, dynamic> userData) async {
    await _secureStorage.write(key: _userDataKey, value: jsonEncode(userData));
  }

  static Future<Map<String, dynamic>?> _getUserData() async {
    final userDataString = await _secureStorage.read(key: _userDataKey);
    if (userDataString != null) {
      return jsonDecode(userDataString);
    }
    return null;
  }

  static Future<void> _clearSecureStorage() async {
    await _secureStorage.delete(key: _tokenKey);
    await _secureStorage.delete(key: _userDataKey);
  }

  // Method untuk refresh token
  static Future<bool> _refreshToken() async {
    try {
      final currentToken = await _getToken();
      if (currentToken == null) {
        debugPrint('AuthService: No token to refresh');
        return false;
      }

      debugPrint('AuthService: Attempting token refresh...');
      final response = await http
          .post(
            Uri.parse('${Api.baseUrl}/auth/refresh'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $currentToken',
            },
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        final newToken = responseData['token'];
        final userData = responseData['user'];

        if (newToken != null) {
          // Save new token and user data
          await _saveToken(newToken);
          if (userData != null) {
            await _saveUserData(userData);
          }

          // Also update SharedPreferences for backward compatibility
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('auth_token', newToken);
          if (userData != null) {
            await prefs.setString('user', jsonEncode(userData));
          }

          debugPrint('AuthService: Token refreshed successfully');
          return true;
        }
      } else if (response.statusCode == 401) {
        debugPrint('AuthService: Refresh token expired, clearing storage');
        await _clearSecureStorage();
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('auth_token');
        await prefs.remove('user');
      }

      return false;
    } catch (e) {
      debugPrint('AuthService: Token refresh error: $e');
      return false;
    }
  }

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

        // Save to secure storage with validation
        SharedPreferences? prefs;
        try {
          // Clear existing data first
          await _clearSecureStorage();

          // Save new data to secure storage
          await _saveToken(token);
          await _saveUserData(user);

          // Verify token was saved
          final savedToken = await _getToken();
          final savedUser = await _getUserData();

          debugPrint(
            'AuthService: Token saved successfully: ${savedToken != null}',
          );
          debugPrint(
            'AuthService: User data saved successfully: ${savedUser != null}',
          );

          if (savedToken == null) {
            debugPrint('AuthService: ERROR - Token not saved properly!');
            throw Exception(
              'Failed to save authentication token to secure storage',
            );
          }

          if (savedUser == null) {
            debugPrint('AuthService: ERROR - User data not saved properly!');
            throw Exception('Failed to save user data to secure storage');
          }

          // Also save to SharedPreferences for backward compatibility
          prefs = await SharedPreferences.getInstance();
          await prefs.setString('auth_token', token);
          await prefs.setString('user', jsonEncode(user));
        } catch (storageError) {
          debugPrint('AuthService: Storage error: $storageError');
          return {
            'success': false,
            'message':
                'Failed to save authentication data: ${storageError.toString()}',
          };
        }

        // Debug logging only if prefs is available
        debugPrint(
          'DEBUG AuthService: SharedPreferences keys after save: ${prefs.getKeys()}',
        );

        // Additional verification - try to retrieve immediately
        final immediateToken = prefs.getString('auth_token');
        if (immediateToken == null) {
          debugPrint(
            'DEBUG AuthService: CRITICAL ERROR - Token disappeared after save!',
          );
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

  // Method untuk memvalidasi token menggunakan secure storage
  static Future<bool> validateToken() async {
    try {
      final token = await _getAuthToken();

      if (token == null) {
        debugPrint('AuthService: No token to validate');
        return false;
      }

      debugPrint('AuthService: Validating token...');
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

      if (response.statusCode == 200) {
        debugPrint('AuthService: Token is valid');
        return true;
      } else if (response.statusCode == 401) {
        debugPrint('AuthService: Token is invalid, clearing all storage...');
        await _clearSecureStorage();
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('auth_token');
        await prefs.remove('user');
        return false;
      } else {
        debugPrint(
          'AuthService: Token validation failed with status: ${response.statusCode}',
        );
        return false;
      }
    } catch (e) {
      debugPrint('AuthService: Token validation error: $e');
      return false;
    }
  }

  // Method untuk mendapatkan token yang valid dengan auto-refresh
  static Future<String?> getValidToken() async {
    try {
      final token = await _getAuthToken();

      if (token == null) {
        debugPrint('AuthService: No token found');
        return null;
      }

      // Validasi token dengan server
      final isValid = await validateToken();
      if (isValid) {
        return token;
      } else {
        debugPrint('AuthService: Token invalid, attempting refresh...');
        // Attempt to refresh token
        final refreshed = await _refreshToken();
        if (refreshed) {
          final newToken = await _getAuthToken();
          debugPrint('AuthService: Token refreshed successfully');
          return newToken;
        } else {
          debugPrint(
            'AuthService: Token refresh failed, user needs to login again',
          );
          return null;
        }
      }
    } catch (e) {
      debugPrint('AuthService: Error getting valid token: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>> logout() async {
    try {
      // Get token from secure storage first
      String? token = await _getToken();

      // Fallback to SharedPreferences if not found in secure storage
      if (token == null) {
        final prefs = await SharedPreferences.getInstance();
        token = prefs.getString('auth_token');
      }

      if (token == null) {
        // If no token, just clear all local data
        await _clearSecureStorage();
        final prefs = await SharedPreferences.getInstance();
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

      // Always remove local data from both storages regardless of API response
      await _clearSecureStorage();
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('auth_token');
      await prefs.remove('user');

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': responseData['message'] ?? 'Logout successful',
        };
      } else {
        // Even if API fails, we still consider logout successful locally
        return {'success': true, 'message': 'Logout successful (local)'};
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
      return {'success': true, 'message': 'Logout successful (local)'};
    }
  }

  // Helper untuk mendapatkan token dari secure storage dengan fallback ke SharedPreferences
  static Future<String?> _getAuthToken() async {
    try {
      // Try to get token from secure storage first
      String? token = await _getToken();

      if (token != null) {
        return token;
      }

      // Fallback to SharedPreferences for backward compatibility
      final prefs = await SharedPreferences.getInstance();
      token = prefs.getString('auth_token');

      // If found in SharedPreferences, migrate to secure storage
      if (token != null) {
        await _saveToken(token);
        debugPrint(
          'AuthService: Migrated token from SharedPreferences to secure storage',
        );
      }

      return token;
    } catch (e) {
      debugPrint('AuthService: Error getting token: $e');
      // Fallback to SharedPreferences if secure storage fails
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('auth_token');
    }
  }

  // Method untuk check apakah user sudah login
  static Future<bool> isLoggedIn() async {
    final token = await _getAuthToken();
    return token != null;
  }

  // Get current user from secure storage with fallback to SharedPreferences
  Future<Map<String, dynamic>?> getCurrentUser() async {
    try {
      // Try to get user data from secure storage first
      Map<String, dynamic>? userData = await _getUserData();

      if (userData != null) {
        return userData;
      }

      // Fallback to SharedPreferences for backward compatibility
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString('user');

      if (userJson != null) {
        userData = jsonDecode(userJson);
        // Migrate to secure storage
        if (userData != null) {
          await _saveUserData(userData);
          debugPrint(
            'AuthService: Migrated user data from SharedPreferences to secure storage',
          );
        }
        return userData;
      }

      return null;
    } catch (e) {
      debugPrint('Get Current User Error: $e');
      // Fallback to SharedPreferences if secure storage fails
      try {
        final prefs = await SharedPreferences.getInstance();
        final userJson = prefs.getString('user');
        if (userJson != null) {
          return jsonDecode(userJson);
        }
      } catch (fallbackError) {
        debugPrint('Fallback getCurrentUser error: $fallbackError');
      }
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

  // Method untuk mendapatkan data user dari API menggunakan secure storage
  Future<Map<String, dynamic>> getUser() async {
    try {
      final token = await _getAuthToken();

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
