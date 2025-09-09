import 'package:flutter/material.dart';

import '../services/authService/auth_service.dart';
import '../screen/auth/login.dart';
import '../utils/auth_routing.dart';

class AuthMiddleware {
  /// Middleware function to check login status before allowing access to protected routes
  static Future<bool> validateLogin(
    BuildContext context, {
    bool redirectOnFailure = true,
  }) async {
    try {
      // Check if user is logged in
      final isLoggedIn = await AuthService.isLoggedIn();

      if (!isLoggedIn) {
        if (redirectOnFailure) {
          // Redirect to login page
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const LoginPage()),
          );
        }
        return false;
      }

      // If logged in, check user status using existing AuthRouting
      final isApproved = await AuthRouting.isUserApproved();

      if (!isApproved) {
        // Show pending approval message and redirect to login
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const LoginPage()),
        );
        return false;
      }

      return true;
    } catch (e) {
      // Handle error, perhaps redirect to login
      if (redirectOnFailure) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const LoginPage()),
        );
      }
      return false;
    }
  }
}
