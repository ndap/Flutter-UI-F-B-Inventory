import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import '../../api.dart';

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
          await _saveToken(newToken);
          if (userData != null) {
            await _saveUserData(userData);
          }

          // Update SharedPreferences for backward compatibility
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('auth_token', newToken);
          if (userData != null) {
            await prefs.setString('user', jsonEncode(userData));
          }

          return true;
        }
      } else if (response.statusCode == 401) {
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

  // Registration method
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

      final requestData = {
        'employee_id': employeeId,
        'full_name': name,
        'email': email,
        'phone': phone,
        'position': position,
        'password': password,
        'password_confirmation': passwordConfirmation,
      };

      if (position == 'User Outlet' && storeLocation.isNotEmpty) {
        requestData['store_location'] = storeLocation;
      } else if (position == 'Area Manager' && area.isNotEmpty) {
        requestData['area'] = area;
      }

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
        return {
          'success': true,
          'message': 'Registration successful',
          'data': responseData,
        };
      } else {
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

  // Login method
  Future<Map<String, dynamic>> login({
    required String login,
    required String password,
    bool rememberMe = false,
  }) async {
    try {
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

      if (response.statusCode == 200) {
        final user = responseData['user'];
        final token = responseData['token'];
        final userStatus = responseData['user_status'] ?? 'approved';

        try {
          await _clearSecureStorage();
          await _saveToken(token);
          await _saveUserData(user);

          // Verify token was saved
          final savedToken = await _getToken();
          final savedUser = await _getUserData();

          if (savedToken == null) {
            throw Exception(
              'Failed to save authentication token to secure storage',
            );
          }

          if (savedUser == null) {
            throw Exception('Failed to save user data to secure storage');
          }

          // Save to SharedPreferences for backward compatibility
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('auth_token', token);
          await prefs.setString('user', jsonEncode(user));

          return {
            'success': true,
            'message': 'Login berhasil',
            'data': {'token': token, 'user': user},
            'user_status': userStatus,
          };
        } catch (storageError) {
          debugPrint('AuthService: Storage error: $storageError');
          return {
            'success': false,
            'message':
                'Failed to save authentication data: ${storageError.toString()}',
          };
        }
      } else if (response.statusCode == 403) {
        final userStatus = responseData['user_status'] ?? 'pending';
        return {
          'success': false,
          'message':
              responseData['message'] ??
              'Akun Anda masih menunggu persetujuan admin.',
          'user_status': userStatus,
        };
      } else {
        String errorMessage = 'Login gagal';
        if (responseData is Map<String, dynamic> &&
            responseData.containsKey('message')) {
          errorMessage = responseData['message'];
        }
        return {'success': false, 'message': errorMessage};
      }
    } catch (e) {
      debugPrint('Login error: $e');
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  // Token validation method
  static Future<bool> validateToken() async {
    try {
      final token = await _getAuthToken();

      if (token == null) {
        return false;
      }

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
        return true;
      } else if (response.statusCode == 401) {
        await _clearSecureStorage();
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('auth_token');
        await prefs.remove('user');
        return false;
      } else {
        return false;
      }
    } catch (e) {
      debugPrint('AuthService: Token validation error: $e');
      return false;
    }
  }

  // Get valid token with auto-refresh
  static Future<String?> getValidToken() async {
    try {
      final token = await _getAuthToken();

      if (token == null) {
        return null;
      }

      final isValid = await validateToken();
      if (isValid) {
        return token;
      } else {
        final refreshed = await _refreshToken();
        if (refreshed) {
          return await _getAuthToken();
        } else {
          return null;
        }
      }
    } catch (e) {
      debugPrint('AuthService: Error getting valid token: $e');
      return null;
    }
  }

  // Logout method
  Future<Map<String, dynamic>> logout() async {
    try {
      String? token = await _getToken();

      if (token == null) {
        final prefs = await SharedPreferences.getInstance();
        token = prefs.getString('auth_token');
      }

      if (token != null) {
        try {
          await http
              .delete(
                Uri.parse('${Api.baseUrl}/profile/logout'),
                headers: {
                  'Content-Type': 'application/json',
                  'Accept': 'application/json',
                  'Authorization': 'Bearer $token',
                },
              )
              .timeout(const Duration(seconds: 30));
        } catch (e) {
          debugPrint('Logout API call failed: $e');
        }
      }

      // Always clear local data
      await _clearSecureStorage();
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('auth_token');
      await prefs.remove('user');

      return {'success': true, 'message': 'Logout successful'};
    } catch (e) {
      debugPrint('Logout error: $e');

      // Always clear local data even if there's an error
      try {
        await _clearSecureStorage();
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('auth_token');
        await prefs.remove('user');
      } catch (prefError) {
        debugPrint('Error clearing preferences: $prefError');
      }

      return {'success': true, 'message': 'Logout successful (local)'};
    }
  }

  // Helper untuk mendapatkan token dari secure storage dengan fallback ke SharedPreferences
  static Future<String?> _getAuthToken() async {
    try {
      String? token = await _getToken();

      if (token != null) {
        return token;
      }

      final prefs = await SharedPreferences.getInstance();
      token = prefs.getString('auth_token');

      if (token != null) {
        await _saveToken(token);
      }

      return token;
    } catch (e) {
      debugPrint('AuthService: Error getting token: $e');
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('auth_token');
    }
  }

  // Check if user is logged in
  static Future<bool> isLoggedIn() async {
    final token = await _getAuthToken();
    return token != null;
  }

  // Get current user from secure storage with fallback to SharedPreferences
  Future<Map<String, dynamic>?> getCurrentUser() async {
    try {
      Map<String, dynamic>? userData = await _getUserData();

      if (userData != null) {
        return userData;
      }

      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString('user');

      if (userJson != null) {
        userData = jsonDecode(userJson);
        if (userData != null) {
          await _saveUserData(userData);
        }
        return userData;
      }

      return null;
    } catch (e) {
      debugPrint('Get Current User Error: $e');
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

  // Get user data from API
  Future<Map<String, dynamic>> getUser() async {
    try {
      final token = await _getAuthToken();

      if (token == null) {
        return {'success': false, 'message': 'No authentication token found'};
      }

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

  // Get positions from API
  Future<List<String>> getPositions() async {
    try {
      final response = await http
          .get(
            Uri.parse('${Api.baseUrl}/positions'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data is List) {
          return data
              .map((position) => position['position_name'] as String)
              .toList();
        } else if (data is Map<String, dynamic> && data.containsKey('data')) {
          final positions = data['data'] as List;
          return positions
              .map((position) => position['position_name'] as String)
              .toList();
        }
      }
      return [];
    } catch (e) {
      debugPrint('Get positions error: $e');
      return [];
    }
  }

  // Get areas from API
  Future<List<String>> getAreas() async {
    try {
      final response = await http
          .get(
            Uri.parse('${Api.baseUrl}/areas'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data is List) {
          return data.map((area) => area['area_name'] as String).toList();
        } else if (data is Map<String, dynamic> && data.containsKey('data')) {
          final areas = data['data'] as List;
          return areas.map((area) => area['area_name'] as String).toList();
        }
      }
      return [];
    } catch (e) {
      debugPrint('Get areas error: $e');
      return [];
    }
  }

  // Get store locations from API
  Future<List<String>> getStoreLocations() async {
    try {
      final response = await http
          .get(
            Uri.parse('${Api.baseUrl}/store-locations'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data is List) {
          return data.map((store) => store['store_name'] as String).toList();
        } else if (data is Map<String, dynamic> && data.containsKey('data')) {
          final stores = data['data'] as List;
          return stores.map((store) => store['store_name'] as String).toList();
        }
      }
      return [];
    } catch (e) {
      debugPrint('Get store locations error: $e');
      return [];
    }
  }
}
