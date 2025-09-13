import 'dart:convert';
import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import '../../config/api.dart';

class AuthService {
  static const Duration _defaultTimeout = Duration(seconds: 15);
  static const Duration _quickTimeout = Duration(seconds: 8);
  static const Duration _longTimeout = Duration(seconds: 30);

  static final Map<String, Completer<String?>> _tokenRefreshCompleters = {};
  static final Map<String, Completer<bool>> _validationCompleters = {};

  static String? _cachedToken;
  static DateTime? _tokenCacheTime;
  static const Duration _tokenCacheTTL = Duration(minutes: 5);

  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  static const String _tokenKey = 'auth_token';
  static const String _userDataKey = 'user_data';

  static const Map<String, String> _defaultHeaders = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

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

  static Future<void> _saveToken(String token) async {
    await _secureStorage.write(key: _tokenKey, value: token);
    _updateTokenCache(token);
  }

  static Future<String?> _getToken() async {
    if (_isTokenCacheValid()) {
      return _cachedToken;
    }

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

  static Future<void> _clearAllStorage() async {
    await _clearSecureStorage();
    _clearTokenCache();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('user');
  }

  static Future<void> _saveToAllStorage(
    String token,
    Map<String, dynamic>? userData,
  ) async {
    await _saveToken(token);
    if (userData != null) {
      await _saveUserData(userData);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
    if (userData != null) {
      await prefs.setString('user', jsonEncode(userData));
    }
  }

  static Map<String, String> _getAuthHeaders(String token) {
    return {..._defaultHeaders, 'Authorization': 'Bearer $token'};
  }

  static Future<bool> _refreshToken() async {
    const refreshKey = 'refresh_token';

    if (_tokenRefreshCompleters.containsKey(refreshKey)) {
      final completer = _tokenRefreshCompleters[refreshKey]!;
      final result = await completer.future;
      return result != null;
    }

    final completer = Completer<String?>();
    _tokenRefreshCompleters[refreshKey] = completer;

    try {
      final currentToken = await _getToken();
      if (currentToken == null) {
        completer.complete(null);
        _tokenRefreshCompleters.remove(refreshKey);
        return false;
      }

      final response = await http
          .post(
            Uri.parse('${Api.baseUrl}/auth/refresh'),
            headers: _getAuthHeaders(currentToken),
          )
          .timeout(_quickTimeout);

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        final newToken = responseData['token'];
        final userData = responseData['user'];

        if (newToken != null) {
          await _saveToAllStorage(newToken, userData);
          completer.complete(newToken);
          _tokenRefreshCompleters.remove(refreshKey);
          return true;
        }
      } else if (response.statusCode == 401) {
        await _clearAllStorage();
      }

      completer.complete(null);
      _tokenRefreshCompleters.remove(refreshKey);
      return false;
    } catch (e) {
      completer.complete(null);
      _tokenRefreshCompleters.remove(refreshKey);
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
      if (password != passwordConfirmation) {
        return _createErrorResponse('Password confirmation does not match');
      }

      if (password.length < 6) {
        return _createErrorResponse('Password must be at least 6 characters');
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
            headers: _defaultHeaders,
            body: jsonEncode(requestData),
          )
          .timeout(_longTimeout);

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return _createSuccessResponse('Registration successful', responseData);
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
        return _createErrorResponse(errorMessage);
      }
    } catch (e) {
      return _createErrorResponse('Internet tidak stabil mohon coba lagi');
    }
  }

  Future<Map<String, dynamic>> login({
    required String login,
    required String password,
    bool rememberMe = false,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('${Api.baseUrl}/login'),
            headers: _defaultHeaders,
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
          await _saveToAllStorage(token, user);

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

          return {
            'success': true,
            'message': 'Login berhasil',
            'data': {'token': token, 'user': user},
            'user_status': userStatus,
          };
        } catch (storageError) {
          return _createErrorResponse('Internet tidak stabil mohon coba lagi');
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
        return _createErrorResponse(errorMessage);
      }
    } catch (e) {
      return _createErrorResponse('Internet tidak stabil mohon coba lagi');
    }
  }

  static Future<bool> validateToken() async {
    const validationKey = 'validate_token';

    if (_validationCompleters.containsKey(validationKey)) {
      final completer = _validationCompleters[validationKey]!;
      return await completer.future;
    }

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
            headers: _getAuthHeaders(token),
          )
          .timeout(_quickTimeout);

      bool isValid = false;
      if (response.statusCode == 200) {
        isValid = true;
      } else if (response.statusCode == 401) {
        await _clearAllStorage();
        isValid = false;
      } else {
        isValid = false;
      }

      completer.complete(isValid);
      _validationCompleters.remove(validationKey);
      return isValid;
    } catch (e) {
      completer.complete(false);
      _validationCompleters.remove(validationKey);
      return false;
    }
  }

  static Future<String?> getValidToken() async {
    try {
      if (_isTokenCacheValid() && _cachedToken != null) {
        return _cachedToken;
      }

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
      return null;
    }
  }

  static Future<String?> getTokenFast() async {
    if (_isTokenCacheValid() && _cachedToken != null) {
      return _cachedToken;
    }
    return await _getAuthToken();
  }

  static Future<Map<String, dynamic>> getTokenAndUserData() async {
    try {
      final token = await getValidToken();
      if (token == null) {
        return _createErrorResponse('No valid token');
      }

      final userData = await _getUserData();
      if (userData == null) {
        return _createErrorResponse('No user data');
      }

      return _createSuccessResponse('Token and user data retrieved', {
        'token': token,
        'user': userData,
      });
    } catch (e) {
      return _createErrorResponse('Internet tidak stabil mohon coba lagi');
    }
  }

  Future<Map<String, dynamic>> logout() async {
    try {
      final token = await _getAuthToken();

      if (token != null) {
        try {
          await http
              .delete(
                Uri.parse('${Api.baseUrl}/profile/logout'),
                headers: _getAuthHeaders(token),
              )
              .timeout(_defaultTimeout);
        } catch (e) {
          print('Error logging out: $e');
        }
      }

      await _performCompleteCleanup();
      return _createSuccessResponse('Logout successful');
    } catch (e) {
      await _performCompleteCleanup();
      return _createSuccessResponse('Logout successful (local)');
    }
  }

  static Future<void> _performCompleteCleanup() async {
    try {
      await _clearAllStorage();
      _tokenRefreshCompleters.clear();
      _validationCompleters.clear();
    } catch (e) {
      print('Error clearing complete cleanup: $e');
    }
  }

  static Map<String, dynamic> _createErrorResponse(
    String message, [
    String? details,
  ]) {
    return {
      'success': false,
      'message': message,
      if (details != null) 'details': details,
    };
  }

  static Map<String, dynamic> _createSuccessResponse(
    String message, [
    Map<String, dynamic>? data,
  ]) {
    return {
      'success': true,
      'message': message,
      if (data != null) 'data': data,
    };
  }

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

    final requestHeaders = {..._getAuthHeaders(token), ...?headers};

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
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('auth_token');
    }
  }

  static Future<bool> isLoggedIn() async {
    if (_isTokenCacheValid() && _cachedToken != null) {
      return true;
    }

    final token = await _getAuthToken();
    return token != null;
  }

  Future<Map<String, dynamic>?> getCurrentUser() async {
    try {
      Map<String, dynamic>? userData = await _getUserData();
      if (userData != null) return userData;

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
      try {
        final prefs = await SharedPreferences.getInstance();
        final userJson = prefs.getString('user');
        return userJson != null ? jsonDecode(userJson) : null;
      } catch (fallbackError) {
        return null;
      }
    }
  }

  Future<Map<String, dynamic>> getUser() async {
    try {
      final response = await makeAuthenticatedRequest('GET', '/user');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        return _createSuccessResponse(
          'User data retrieved successfully',
          responseData,
        );
      } else if (response.statusCode == 401) {
        final refreshed = await _refreshToken();
        if (refreshed) {
          final retryResponse = await makeAuthenticatedRequest('GET', '/user');
          if (retryResponse.statusCode == 200) {
            final responseData = jsonDecode(retryResponse.body);
            return _createSuccessResponse(
              'User data retrieved successfully (after refresh)',
              responseData,
            );
          }
        }
        return _createErrorResponse('Internet tidak stabil mohon coba lagi');
      } else {
        return _createErrorResponse('Internet tidak stabil mohon coba lagi');
      }
    } catch (e) {
      return _createErrorResponse('Internet tidak stabil mohon coba lagi');
    }
  }

  Future<List<String>> _fetchListData(
    String endpoint,
    String fieldName,
    String errorMessage,
  ) async {
    try {
      final response = await http
          .get(Uri.parse('${Api.baseUrl}$endpoint'), headers: _defaultHeaders)
          .timeout(_defaultTimeout);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data is List) {
          return data.map((item) => item[fieldName] as String).toList();
        } else if (data is Map<String, dynamic> && data.containsKey('data')) {
          final items = data['data'] as List;
          return items.map((item) => item[fieldName] as String).toList();
        }
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<List<String>> getPositions() async {
    return await _fetchListData(
      '/positions',
      'position_name',
      'Get positions error',
    );
  }

  Future<List<String>> getAreas() async {
    return await _fetchListData('/areas', 'area_name', 'Get areas error');
  }

  Future<List<String>> getStoreLocations() async {
    return await _fetchListData(
      '/store-locations',
      'store_name',
      'Get store locations error',
    );
  }
}
