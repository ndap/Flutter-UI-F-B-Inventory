import 'dart:convert';
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import '../../api.dart';

class AuthService {
  static const String baseUrl = Api.baseUrl;

  // Performance optimization constants
  static const Duration _defaultTimeout = Duration(seconds: 15);
  static const Duration _quickTimeout = Duration(seconds: 8);
  static const Duration _longTimeout = Duration(seconds: 30);

  // Concurrent request management
  static final Map<String, Completer<String?>> _tokenRefreshCompleters = {};
  static final Map<String, Completer<bool>> _validationCompleters = {};

  // Token cache with TTL
  static String? _cachedToken;
  static DateTime? _tokenCacheTime;
  static const Duration _tokenCacheTTL = Duration(minutes: 5);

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

  // Optimized token cache management
  static void _updateTokenCache(String token) {
    _cachedToken = token;
    _tokenCacheTime = DateTime.now();
  }

  static void _clearTokenCache() {
    _cachedToken = null;
    _tokenCacheTime = null;
  }

  static bool _isTokenCacheValid() {
    if (_cachedToken == null || _tokenCacheTime == null) return false;
    return DateTime.now().difference(_tokenCacheTime!) < _tokenCacheTTL;
  }

  // Secure storage helper methods with caching
  static Future<void> _saveToken(String token) async {
    await _secureStorage.write(key: _tokenKey, value: token);
    _updateTokenCache(token);
  }

  static Future<String?> _getToken() async {
    // Return cached token if valid
    if (_isTokenCacheValid()) {
      return _cachedToken;
    }

    // Get from storage and update cache
    final token = await _secureStorage.read(key: _tokenKey);
    if (token != null) {
      _updateTokenCache(token);
    }
    return token;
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

  // Optimized refresh token with concurrent request handling
  static Future<bool> _refreshToken() async {
    const refreshKey = 'refresh_token';

    // Check if refresh is already in progress
    if (_tokenRefreshCompleters.containsKey(refreshKey)) {
      final completer = _tokenRefreshCompleters[refreshKey]!;
      final result = await completer.future;
      return result != null;
    }

    // Create new completer for this refresh operation
    final completer = Completer<String?>();
    _tokenRefreshCompleters[refreshKey] = completer;

    try {
      final currentToken = await _getToken();
      if (currentToken == null) {
        debugPrint('AuthService: No token to refresh');
        completer.complete(null);
        _tokenRefreshCompleters.remove(refreshKey);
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
          .timeout(_quickTimeout);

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

          completer.complete(newToken);
          _tokenRefreshCompleters.remove(refreshKey);
          return true;
        }
      } else if (response.statusCode == 401) {
        await _clearSecureStorage();
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('auth_token');
        await prefs.remove('user');
        _clearTokenCache();
      }

      completer.complete(null);
      _tokenRefreshCompleters.remove(refreshKey);
      return false;
    } catch (e) {
      debugPrint('AuthService: Token refresh error: $e');
      completer.complete(null);
      _tokenRefreshCompleters.remove(refreshKey);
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
          .timeout(_longTimeout);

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

  // Optimized token validation with concurrent request handling
  static Future<bool> validateToken() async {
    const validationKey = 'validate_token';

    // Check if validation is already in progress
    if (_validationCompleters.containsKey(validationKey)) {
      final completer = _validationCompleters[validationKey]!;
      return await completer.future;
    }

    // Create new completer for this validation operation
    final completer = Completer<bool>();
    _validationCompleters[validationKey] = completer;

    try {
      final token = await _getAuthToken();

      if (token == null) {
        completer.complete(false);
        _validationCompleters.remove(validationKey);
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
          .timeout(_quickTimeout);

      bool isValid = false;
      if (response.statusCode == 200) {
        isValid = true;
      } else if (response.statusCode == 401) {
        await _clearSecureStorage();
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('auth_token');
        await prefs.remove('user');
        _clearTokenCache();
        isValid = false;
      } else {
        isValid = false;
      }

      completer.complete(isValid);
      _validationCompleters.remove(validationKey);
      return isValid;
    } catch (e) {
      debugPrint('AuthService: Token validation error: $e');
      completer.complete(false);
      _validationCompleters.remove(validationKey);
      return false;
    }
  }

  // Optimized get valid token with smart caching and auto-refresh
  static Future<String?> getValidToken() async {
    try {
      // Return cached token if still valid
      if (_isTokenCacheValid() && _cachedToken != null) {
        return _cachedToken;
      }

      final token = await _getAuthToken();
      if (token == null) {
        return null;
      }

      // Quick validation check
      final isValid = await validateToken();
      if (isValid) {
        return token;
      } else {
        // Try to refresh token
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

  // Fast token getter for immediate use (no validation)
  static Future<String?> getTokenFast() async {
    if (_isTokenCacheValid() && _cachedToken != null) {
      return _cachedToken;
    }
    return await _getAuthToken();
  }

  // Batch token operations for better performance
  static Future<Map<String, dynamic>> getTokenAndUserData() async {
    try {
      final token = await getValidToken();
      if (token == null) {
        return {'success': false, 'message': 'No valid token'};
      }

      final userData = await _getUserData();
      if (userData == null) {
        return {'success': false, 'message': 'No user data'};
      }

      return {'success': true, 'token': token, 'user': userData};
    } catch (e) {
      debugPrint('AuthService: Error getting token and user data: $e');
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  // Optimized logout method with cleanup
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
              .timeout(_defaultTimeout);
        } catch (e) {
          debugPrint('Logout API call failed: $e');
        }
      }

      // Clear all local data and caches
      await _performCompleteCleanup();

      return {'success': true, 'message': 'Logout successful'};
    } catch (e) {
      debugPrint('Logout error: $e');

      // Always clear local data even if there's an error
      await _performCompleteCleanup();

      return {'success': true, 'message': 'Logout successful (local)'};
    }
  }

  // Complete cleanup method
  static Future<void> _performCompleteCleanup() async {
    try {
      // Clear secure storage
      await _clearSecureStorage();

      // Clear token cache
      _clearTokenCache();

      // Clear concurrent request completers
      _tokenRefreshCompleters.clear();
      _validationCompleters.clear();

      // Clear SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('auth_token');
      await prefs.remove('user');
    } catch (e) {
      debugPrint('Error during cleanup: $e');
    }
  }

  // Optimized HTTP client with automatic token handling
  static Future<http.Response> makeAuthenticatedRequest(
    String method,
    String endpoint, {
    Map<String, String>? headers,
    Object? body,
    Duration? timeout,
  }) async {
    final token = await getValidToken();
    if (token == null) {
      throw Exception('No valid authentication token available');
    }

    final requestHeaders = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
      ...?headers,
    };

    final uri = Uri.parse('${Api.baseUrl}$endpoint');
    final requestTimeout = timeout ?? _defaultTimeout;

    switch (method.toUpperCase()) {
      case 'GET':
        return await http
            .get(uri, headers: requestHeaders)
            .timeout(requestTimeout);
      case 'POST':
        return await http
            .post(uri, headers: requestHeaders, body: body)
            .timeout(requestTimeout);
      case 'PUT':
        return await http
            .put(uri, headers: requestHeaders, body: body)
            .timeout(requestTimeout);
      case 'DELETE':
        return await http
            .delete(uri, headers: requestHeaders)
            .timeout(requestTimeout);
      default:
        throw Exception('Unsupported HTTP method: $method');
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

  // Check if user is logged in (optimized)
  static Future<bool> isLoggedIn() async {
    // Fast check using cache first
    if (_isTokenCacheValid() && _cachedToken != null) {
      return true;
    }

    final token = await _getAuthToken();
    return token != null;
  }

  // Preload token for better performance
  static Future<void> preloadToken() async {
    try {
      await _getAuthToken();
    } catch (e) {
      debugPrint('AuthService: Error preloading token: $e');
    }
  }

  // Performance monitoring methods
  static Future<Map<String, dynamic>> getPerformanceMetrics() async {
    final startTime = DateTime.now();

    try {
      final token = await _getAuthToken();
      final tokenTime = DateTime.now().difference(startTime);

      final validationStart = DateTime.now();
      final isValid = await validateToken();
      final validationTime = DateTime.now().difference(validationStart);

      return {
        'token_retrieval_time_ms': tokenTime.inMilliseconds,
        'token_validation_time_ms': validationTime.inMilliseconds,
        'total_time_ms': DateTime.now().difference(startTime).inMilliseconds,
        'token_exists': token != null,
        'token_valid': isValid,
        'cache_hit': _isTokenCacheValid(),
      };
    } catch (e) {
      return {
        'error': e.toString(),
        'total_time_ms': DateTime.now().difference(startTime).inMilliseconds,
      };
    }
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

  // Optimized get user data from API
  Future<Map<String, dynamic>> getUser() async {
    try {
      final response = await makeAuthenticatedRequest('GET', '/user');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        return {
          'success': true,
          'message': 'User data retrieved successfully',
          'data': responseData,
        };
      } else if (response.statusCode == 401) {
        // Token expired, try to refresh
        final refreshed = await _refreshToken();
        if (refreshed) {
          // Retry with new token
          final retryResponse = await makeAuthenticatedRequest('GET', '/user');
          if (retryResponse.statusCode == 200) {
            final responseData = jsonDecode(retryResponse.body);
            return {
              'success': true,
              'message': 'User data retrieved successfully (after refresh)',
              'data': responseData,
            };
          }
        }
        return {'success': false, 'message': 'Authentication failed'};
      } else {
        return {'success': false, 'message': 'Failed to get user data'};
      }
    } catch (e) {
      debugPrint('Get user error: $e');
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  // Smart timeout configuration based on network conditions
  static Duration getOptimalTimeout(String operation) {
    switch (operation) {
      case 'login':
      case 'register':
        return _longTimeout; // 30 seconds for auth operations
      case 'refresh':
      case 'validate':
        return _quickTimeout; // 8 seconds for quick operations
      case 'user_data':
      case 'profile':
        return _defaultTimeout; // 15 seconds for data operations
      default:
        return _defaultTimeout;
    }
  }

  // Optimized get positions from API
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
          .timeout(getOptimalTimeout('user_data'));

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

  // Optimized get areas from API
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
          .timeout(getOptimalTimeout('user_data'));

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

  // Optimized get store locations from API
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
          .timeout(getOptimalTimeout('user_data'));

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
