import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../api.dart';

class AuthService {
  // Base URL for your API
  final String baseUrl = Api.baseUrl; // Add /api to match your API structure
  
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
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString('user');
      
      if (userJson == null) {
        // If no user data in SharedPreferences, try to fetch from API
        final result = await getUser();
        if (result['success'] == true && result['data'] != null) {
          return result['data'];
        }
        return null;
      }
      
      return jsonDecode(userJson);
    } catch (e) {
      print('Get Current User Error: $e');
      return null;
    }
  }

  // Method untuk forgot password
  Future<Map<String, dynamic>> forgotPassword({required String email}) async {
    try {
      // Debug print to see what's being sent
      print('Sending forgot password request for email: $email');
      
      final response = await http.post(
        Uri.parse('$baseUrl/forgot-password'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'email': email,
        }),
      );

      // Debug print to see the response
      print('Forgot Password Response Status: ${response.statusCode}');
      print('Forgot Password Response Body: ${response.body}');
      
      // Check if response body is empty
      if (response.body.isEmpty) {
        return {
          'success': false,
          'message': 'Server returned empty response',
        };
      }

      // Try to parse the response
      Map<String, dynamic> responseData;
      try {
        responseData = jsonDecode(response.body);
      } catch (e) {
        print('JSON Parse Error: $e');
        return {
          'success': false,
          'message': 'Invalid response format',
        };
      }
      
      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': responseData['message'] ?? 'Reset password link sent to your email',
        };
      }
      
      // Handle validation errors
      if (response.statusCode == 422 && responseData['errors'] != null) {
        String errorMessage = '';
        
        responseData['errors'].forEach((key, value) {
          if (value is List && value.isNotEmpty) {
            errorMessage += value.join(', ') + '\n';
          }
        });
        
        return {
          'success': false,
          'message': errorMessage.isNotEmpty ? errorMessage.trim() : responseData['message'] ?? 'Failed to send reset link',
        };
      }
      
      return {
        'success': false,
        'message': responseData['message'] ?? 'Failed to send reset link',
      };
    } catch (e) {
      print('Forgot Password Error: $e');
      return {
        'success': false,
        'message': 'Connection error: $e',
      };
    }
  }

  // Method untuk verify token
  Future<Map<String, dynamic>> verifyToken({
    required String email,
    required String token,
  }) async {
    try {
      // Debug print to see what's being sent
      print('Verifying token for email: $email with token: $token');
      
      final response = await http.post(
        Uri.parse('$baseUrl/verify-token'),
        headers: {
          'Content-Type': 'application/json',
                    'Accept': 'application/json',
        },
        body: jsonEncode({
          'email': email,
          'token': token,
        }),
      );

      // Debug print to see the response
      print('Verify Token Response Status: ${response.statusCode}');
      print('Verify Token Response Body: ${response.body}');
      
      final responseData = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': responseData['message'] ?? 'Token verified successfully',
          'data': responseData['data']
        };
      }
      
      return {
        'success': false,
        'message': responseData['message'] ?? 'Invalid or expired token',
      };
    } catch (e) {
      print('Verify Token Error: $e');
      return {
        'success': false,
        'message': 'Connection error: $e',
      };
    }
  }

  // Method untuk reset password
  Future<Map<String, dynamic>> resetPassword({
    required String email,
    required String token,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/reset-password'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'email': email,
          'token': token,
          'password': password,
          'password_confirmation': passwordConfirmation,
        }),
      );

      // Debug print to see the response
      print('Reset Password Response Status: ${response.statusCode}');
      print('Reset Password Response Body: ${response.body}');
      
      final responseData = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': responseData['message'] ?? 'Password has been reset successfully',
        };
      }
      
      // Handle validation errors
      if (response.statusCode == 422 && responseData['errors'] != null) {
        String errorMessage = '';
        
        responseData['errors'].forEach((key, value) {
          if (value is List && value.isNotEmpty) {
            errorMessage += value.join(', ') + '\n';
          }
        });
        
        return {
          'success': false,
          'message': errorMessage.isNotEmpty ? errorMessage.trim() : responseData['message'] ?? 'Failed to reset password',
        };
      }
      
      return {
        'success': false,
        'message': responseData['message'] ?? 'Failed to reset password',
      };
    } catch (e) {
      print('Reset Password Error: $e');
      return {
        'success': false,
        'message': 'Connection error: $e',
      };
    }
  }

  // Method untuk update profile
  Future<Map<String, dynamic>> updateProfile({
  required String name,
  required String email,
  required String phone,
  String? storeLocation,
  String? position,
}) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    
    if (token == null) {
      return {
        'success': false,
        'message': 'No active session found',
      };
    }
    
    final Map<String, dynamic> requestBody = {
      'name': name,
      'email': email,
      'phone': phone,
    };
    
    // Add optional fields if provided
    if (storeLocation != null && storeLocation.isNotEmpty) {
      requestBody['store_location'] = storeLocation;
    }
    
    if (position != null && position.isNotEmpty) {
      requestBody['position'] = position;
    }
    
    // Debug print to see what's being sent
    print('Update Profile Request Body: $requestBody');
    
    final response = await http.post(
      Uri.parse('$baseUrl/update-profile'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(requestBody),
    );

    // Debug print to see the response
    print('Update Profile Response Status: ${response.statusCode}');
    print('Update Profile Response Body: ${response.body}');
    
    final responseData = jsonDecode(response.body);
    
    if (response.statusCode == 200) {
      // Update stored user data
      if (responseData['data'] != null && responseData['data']['user'] != null) {
        await prefs.setString('user', jsonEncode(responseData['data']['user']));
      }
      
      return {
        'success': true,
        'message': responseData['message'] ?? 'Profile updated successfully',
        'data': responseData['data']
      };
    }
    
    // Handle validation errors
    if (response.statusCode == 422 && responseData['errors'] != null) {
      String errorMessage = '';
      
      responseData['errors'].forEach((key, value) {
        if (value is List && value.isNotEmpty) {
          errorMessage += '$key: ${value.join(', ')}\n';
        }
      });
      
      return {
        'success': false,
        'message': errorMessage.isNotEmpty ? errorMessage.trim() : responseData['message'] ?? 'Failed to update profile',
        'errors': responseData['errors']
      };
    }
    
    return {
      'success': false,
      'message': responseData['message'] ?? 'Failed to update profile',
    };
  } catch (e) {
    print('Update Profile Error: $e');
    return {
      'success': false,
      'message': 'Connection error: $e',
    };
  }
}

  // Method untuk change password
  Future<Map<String, dynamic>> changePassword({
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  }) async {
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
        Uri.parse('$baseUrl/change-password'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'current_password': currentPassword,
          'password': password,
          'password_confirmation': passwordConfirmation,
        }),
      );

      // Debug print to see the response
      print('Change Password Response Status: ${response.statusCode}');
      print('Change Password Response Body: ${response.body}');
      
      final responseData = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': responseData['message'] ?? 'Password changed successfully',
        };
      }
      
      // Handle validation errors
      if (response.statusCode == 422 && responseData['errors'] != null) {
        String errorMessage = '';
        
        responseData['errors'].forEach((key, value) {
          if (value is List && value.isNotEmpty) {
            errorMessage += value.join(', ') + '\n';
          }
        });
        
        return {
          'success': false,
          'message': errorMessage.isNotEmpty ? errorMessage.trim() : responseData['message'] ?? 'Failed to change password',
        };
      }
      
      return {
        'success': false,
        'message': responseData['message'] ?? 'Failed to change password',
      };
    } catch (e) {
      print('Change Password Error: $e');
      return {
        'success': false,
        'message': 'Connection error: $e',
      };
    }
  }

  // Method untuk update profile picture
  Future<Map<String, dynamic>> updateProfilePicture({
    required String filePath,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      
      if (token == null) {
        return {
          'success': false,
          'message': 'Authentication token not found',
        };
      }
      
      // Create multipart request
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/update-profile-picture'),
      );
      
      // Add authorization header
      request.headers.addAll({
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      });
      
      // Add file to request
      var file = await http.MultipartFile.fromPath('profile_picture', filePath);
      request.files.add(file);
      
      // Send request
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);
      
      // Debug print
      print('Update Profile Picture Response: ${response.body}');
      
      // Parse response
      final responseData = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        // Update local user data
        if (responseData['data'] != null && responseData['data']['user'] != null) {
          await prefs.setString('user', jsonEncode(responseData['data']['user']));
        }
        
        return {
          'success': true,
          'message': responseData['message'] ?? 'Profile picture updated successfully',
          'data': responseData['data'],
        };
      }
      
      // Handle validation errors
      if (response.statusCode == 422 && responseData['errors'] != null) {
        String errorMessage = '';
        
        responseData['errors'].forEach((key, value) {
          if (value is List && value.isNotEmpty) {
            errorMessage += value.join(', ') + '\n';
          }
        });
        
        return {
          'success': false,
          'message': errorMessage.isNotEmpty ? errorMessage.trim() : responseData['message'] ?? 'Failed to update profile picture',
        };
      }
      
      return {
        'success': false,
        'message': responseData['message'] ?? 'Failed to update profile picture',
      };
    } catch (e) {
      print('Update Profile Picture Error: $e');
      return {
        'success': false,
        'message': 'Connection error: $e',
      };
    }
  }
}