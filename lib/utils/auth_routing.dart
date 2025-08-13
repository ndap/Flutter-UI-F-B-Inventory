import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../screen/dashboard/dashboard.dart';
import '../screen/dashboard/guest/index.dart';

class AuthRouting {
  // Helper method untuk mengecek apakah user active berdasarkan data isActive
  static bool _isUserActiveFromData(dynamic isActive) {
    // Handle berbagai tipe data yang mungkin dikirim dari API
    if (isActive == null) return false;
    if (isActive == true) return true;
    if (isActive == 1) return true;
    if (isActive == false) return false;
    if (isActive == 0) return false;
    // Jika string, cek apakah "true" atau "1"
    if (isActive is String) {
      return isActive.toLowerCase() == 'true' || isActive == '1';
    }
    return false; // Default to false/pending
  }

  /// Navigate to appropriate dashboard based on user status
  static Future<void> navigateToAppropriateDashboard(
    BuildContext context,
  ) async {
    try {
      final isLoggedIn = await AuthService.isLoggedIn();

      if (!isLoggedIn) {
        // User not logged in, stay on current page or redirect to login
        return;
      }

      final authService = AuthService();
      final user = await authService.getCurrentUser();
      final isActive = _isUserActiveFromData(user?['isActive']);

      if (!isActive) {
        // Navigate to guest dashboard for inactive users
        if (context.mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const GuestDashboardPage()),
          );
        }
      } else {
        // Navigate to full dashboard for active users
        if (context.mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const DashboardPage()),
          );
        }
      }
    } catch (e) {
      // Remove print statement and use proper error handling
      // Default to full dashboard on error
      if (context.mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const DashboardPage()),
        );
      }
    }
  }

  /// Get the appropriate dashboard widget based on user status
  static Future<Widget> getAppropriateDashboard() async {
    try {
      final isLoggedIn = await AuthService.isLoggedIn();

      if (!isLoggedIn) {
        // Return login page or splash screen
        return const Scaffold(
          body: Center(child: Text('Please login to continue')),
        );
      }

      final authService = AuthService();
      final user = await authService.getCurrentUser();
      final isActive = _isUserActiveFromData(user?['isActive']);

      if (!isActive) {
        return const GuestDashboardPage();
      } else {
        return const DashboardPage();
      }
    } catch (e) {
      // Remove print statement and use proper error handling
      // Default to full dashboard on error
      return const DashboardPage();
    }
  }

  /// Check if current user is approved (isActive = true)
  static Future<bool> isUserApproved() async {
    try {
      final authService = AuthService();
      final user = await authService.getCurrentUser();
      return _isUserActiveFromData(user?['isActive']);
    } catch (e) {
      // Remove print statement and use proper error handling
      return false; // Default to not approved
    }
  }

  /// Check if current user is pending (isActive = false)
  static Future<bool> isUserPending() async {
    try {
      final authService = AuthService();
      final user = await authService.getCurrentUser();
      final isActive = _isUserActiveFromData(user?['isActive']);
      return !isActive; // Handle integer 1/0 dari API
    } catch (e) {
      // Remove print statement and use proper error handling
      return true; // Default to pending
    }
  }
}
