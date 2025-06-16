import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  // Base URL for your API
  final String baseUrl = 'http://192.168.1.19:8000/api'; // Add /api to match your API structure
  
  Future<Map<String, dynamic>> register({
    required String employeeId,
    required String name,
    required String email,
    required String phone,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'employee_id': employeeId,
          'name': name,
          'email': email,
          'phone': phone,
          'password': password,
          'password_confirmation': passwordConfirmation,
        }),
      );

      final responseData = jsonDecode(response.body);
      
      // Debug print untuk melihat respons dari server
      print('Register Response: ${response.body}');
      
      if (response.statusCode == 201 || response.statusCode == 200) {
        if (responseData['success'] == true) {
          // Simpan token jika diperlukan
          if (responseData['data'] != null && responseData['data']['token'] != null) {
            final prefs = await SharedPreferences.getInstance();
            await prefs.setString('auth_token', responseData['data']['token']);
          }
          
          return {
            'success': true,
            'message': responseData['message'] ?? 'Registration successful',
            'data': responseData['data']
          };
        }
      }
      
      // Jika ada error validasi
      if (response.statusCode == 422 && responseData['errors'] != null) {
        String errorMessage = '';
        
        // Mengumpulkan semua pesan error
        responseData['errors'].forEach((key, value) {
          if (value is List && value.isNotEmpty) {
            errorMessage += value.join(', ') + '\n';
          }
        });
        
        return {
          'success': false,
          'message': errorMessage.isNotEmpty ? errorMessage : responseData['message'] ?? 'Registration failed',
        };
      }
      
      return {
        'success': false,
        'message': responseData['message'] ?? 'Registration failed',
      };
    } catch (e) {
      print('Register Error: $e');
      return {
        'success': false,
        'message': 'Connection error: $e',
      };
    }
  }

  Future<Map<String, dynamic>> login({
    required String login, // Changed from email to login to match your API
    required String password,
    bool rememberMe = false,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'login': login, // Changed from email to login
          'password': password,
          'remember_me': rememberMe,
        }),
      );

      final responseData = jsonDecode(response.body);
      
      // Debug print untuk melihat respons dari server
      print('Login Response: ${response.body}');
      
      if (response.statusCode == 200) {
        if (responseData['success'] == true) {
          // Simpan token untuk autentikasi
          if (responseData['data'] != null && responseData['data']['token'] != null) {
            final prefs = await SharedPreferences.getInstance();
            await prefs.setString('auth_token', responseData['data']['token']);
            
            // Also save user data if available
            if (responseData['data']['user'] != null) {
              await prefs.setString('user', jsonEncode(responseData['data']['user']));
            }
          }
          
          return {
            'success': true,
            'message': responseData['message'] ?? 'Login successful',
            'data': responseData['data']
          };
        }
      }
      
      return {
        'success': false,
        'message': responseData['message'] ?? 'Login failed',
      };
    } catch (e) {
      print('Login Error: $e');
      return {
        'success': false,
        'message': 'Connection error: $e',
      };
    }
  }

  Future<Map<String, dynamic>> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      
      if (token == null) {
        return {
          'success': false,
          'message': 'No active session found',
        };
      }
      
      final response = await http.post(
        Uri.parse('$baseUrl/logout'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      // Hapus token dan user data dari penyimpanan lokal
      await prefs.remove('auth_token');
      await prefs.remove('user');
      
      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        return {
          'success': true,
          'message': responseData['message'] ?? 'Logout successful',
        };
      }
      
      return {
        'success': true, // Tetap return success karena token sudah dihapus dari lokal
        'message': 'Logged out successfully',
      };
    } catch (e) {
      print('Logout Error: $e');
      // Hapus token dari penyimpanan lokal meskipun terjadi error
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('auth_token');
      await prefs.remove('user');
      
      return {
        'success': false,
        'message': 'Connection error: $e',
      };
    }
  }

  // Method untuk mendapatkan data user
  Future<Map<String, dynamic>> getUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      
      if (token == null) {
        return {
          'success': false,
          'message': 'No active session found',
        };
      }
      
      final response = await http.get(
        Uri.parse('$baseUrl/user'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      // Debug print untuk melihat respons dari server
      print('Get User Response: ${response.body}');
      
      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        if (responseData['success'] == true) {
          // Update stored user data
          if (responseData['data'] != null) {
            await prefs.setString('user', jsonEncode(responseData['data']));
          }
          
          return {
            'success': true,
            'message': responseData['message'] ?? 'User data retrieved successfully',
            'data': responseData['data']
          };
        }
      }
      
      // Jika token tidak valid atau expired
      if (response.statusCode == 401) {
        await prefs.remove('auth_token');
        await prefs.remove('user');
        return {
          'success': false,
          'message': 'Session expired. Please login again.',
        };
      }
      
      return {
        'success': false,
        'message': 'Failed to get user data',
      };
    } catch (e) {
      print('Get User Error: $e');
      return {
        'success': false,
        'message': 'Connection error: $e',
      };
    }
  }
  
  // Check if user is logged in
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    return token != null;
  }
  
  // Get current user
  Future<Map<String, dynamic>?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userString = prefs.getString('user');
    
    if (userString != null) {
      return jsonDecode(userString);
    }
    return null;
  }
}