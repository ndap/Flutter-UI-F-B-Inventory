import 'dart:io';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  // Base URL for your API (dummy - no actual API calls)
  final String baseUrl =
      'https://dummy-api.example.com/api'; // Dummy URL - no actual API calls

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

    // Dummy successful registration
    final dummyUser = {
      'id': 1,
      'employee_id': employeeId,
      'name': name,
      'email': email,
      'phone': phone,
      'store_location': storeLocation,
      'area': area,
      'position': position,
      'outlet_name': 'Outlet Dummy',
      'profile_picture': null,
    };

    final dummyToken = 'dummy_token_${DateTime.now().millisecondsSinceEpoch}';

    // Save to SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', dummyToken);
    await prefs.setString('user', jsonEncode(dummyUser));

    return {
      'success': true,
      'message': 'Registration successful',
      'data': {'token': dummyToken, 'user': dummyUser},
    };
  }

  Future<Map<String, dynamic>> login({
    required String login, // Changed from email to login to match your API
    required String password,
    bool rememberMe = false,
  }) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 1000));

    // Dummy login validation
    if (login.isEmpty || password.isEmpty) {
      return {'success': false, 'message': 'Login and password are required'};
    }

    // Dummy user data with different statuses based on login credentials
    Map<String, dynamic> dummyUser;
    String status;

    // Check login credentials to determine user status
    if (login.toLowerCase() == 'approved' || login.toLowerCase() == 'admin') {
      status = 'approved';
      dummyUser = {
        'id': 1,
        'employee_id': 'EMP001',
        'name': 'Rusmono Nasi Goreng',
        'email': login.contains('@') ? login : '$login@example.com',
        'phone': '+6281234567890',
        'store_location': 'Jakarta Pusat',
        'area': 'Jakarta',
        'position': 'user_outlet',
        'outlet_name': 'Outlet Dummy',
        'profile_picture': null,
        'status': status,
      };
    } else if (login.toLowerCase() == 'pending' ||
        login.toLowerCase() == 'guest') {
      status = 'pending';
      dummyUser = {
        'id': 2,
        'employee_id': 'EMP002',
        'name': 'Rusmono Nasgor Guest',
        'email': login.contains('@') ? login : '$login@example.com',
        'phone': '+6281234567891',
        'store_location': 'Bandung',
        'area': 'Jawa Barat',
        'position': 'user_outlet',
        'outlet_name': 'Outlet Dummy',
        'profile_picture': null,
        'status': status,
      };
    } else {
      // Default approved user for any other credentials
      status = 'approved';
      dummyUser = {
        'id': 1,
        'employee_id': 'EMP001',
        'name': 'Rusmono Area Manager',
        'email': login.contains('@') ? login : '$login@example.com',
        'phone': '+6281234567890',
        'store_location': 'Surabaya',
        'area': 'Jawa Timur',
        'position': 'user_outlet',
        'outlet_name': 'Outlet Dummy',
        'profile_picture': null,
        'status': status,
      };
    }

    final dummyToken = 'dummy_token_${DateTime.now().millisecondsSinceEpoch}';

    // Save to SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', dummyToken);
    await prefs.setString('user', jsonEncode(dummyUser));

    return {
      'success': true,
      'message': 'Login successful',
      'data': {'token': dummyToken, 'user': dummyUser},
      'user_status': status, // Add status to response for routing logic
    };
  }

  Future<Map<String, dynamic>> logout() async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 500));

    // Remove from SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('user');

    return {'success': true, 'message': 'Logout successful'};
  }

  // Method untuk mendapatkan data user
  Future<Map<String, dynamic>> getUser() async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 500));

    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString('user');

    if (userJson != null) {
      final user = jsonDecode(userJson);
      return {
        'success': true,
        'message': 'User data retrieved successfully',
        'data': user,
      };
    }

    return {'success': false, 'message': 'No user data found'};
  }

  // Check if user is logged in
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    return token != null;
  }

  // Check if user should be redirected to guest dashboard
  Future<bool> shouldRedirectToGuest() async {
    try {
      final status = await getUserStatus();
      return status == 'pending';
    } catch (e) {
      debugPrint('Check Guest Redirect Error: $e');
      return false;
    }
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

  // Get user status
  Future<String> getUserStatus() async {
    try {
      final user = await getCurrentUser();
      if (user != null) {
        return user['status'] ?? 'approved';
      }
      return 'approved'; // Default status
    } catch (e) {
      debugPrint('Get User Status Error: $e');
      return 'approved';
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

  // Method untuk update profile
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
}
