import 'package:flutter/material.dart';
import 'package:haus/screen/dashboard/guest/guest_dashboard.dart';
import '../services/auth_service.dart';
import '../screen/auth/login.dart';
import '../utils/auth_routing.dart';

class AuthMiddleware {
  /// Middleware function to check login status before allowing access to protected routes
  static Future<bool> validateLogin(BuildContext context, {bool redirectOnFailure = true}) async {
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
        // Redirect to guest dashboard if not approved
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const GuestDashboardPage()),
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