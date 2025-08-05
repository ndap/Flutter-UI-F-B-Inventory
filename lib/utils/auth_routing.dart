import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../screen/dashboard/dashboard.dart';
import '../screen/dashboard/guest/index.dart';

class AuthRouting {
  static final AuthService _authService = AuthService();

  /// Navigate to appropriate dashboard based on user status
  static Future<void> navigateToAppropriateDashboard(
    BuildContext context,
  ) async {
    try {
      final isLoggedIn = await _authService.isLoggedIn();

      if (!isLoggedIn) {
        // User not logged in, stay on current page or redirect to login
        return;
      }

      final shouldRedirectToGuest = await _authService.shouldRedirectToGuest();

      if (shouldRedirectToGuest) {
        // Navigate to guest dashboard for pending users
        if (context.mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const GuestDashboardPage()),
          );
        }
      } else {
        // Navigate to full dashboard for approved users
        if (context.mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const DashboardPage()),
          );
        }
      }
    } catch (e) {
      print('Auth Routing Error: $e');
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
      final isLoggedIn = await _authService.isLoggedIn();

      if (!isLoggedIn) {
        // Return login page or splash screen
        return const Scaffold(
          body: Center(child: Text('Please login to continue')),
        );
      }

      final shouldRedirectToGuest = await _authService.shouldRedirectToGuest();

      if (shouldRedirectToGuest) {
        return const GuestDashboardPage();
      } else {
        return const DashboardPage();
      }
    } catch (e) {
      print('Get Dashboard Error: $e');
      // Default to full dashboard on error
      return const DashboardPage();
    }
  }

  /// Check if current user is approved
  static Future<bool> isUserApproved() async {
    try {
      final status = await _authService.getUserStatus();
      return status == 'approved';
    } catch (e) {
      print('Check User Approved Error: $e');
      return true; // Default to approved
    }
  }

  /// Check if current user is pending
  static Future<bool> isUserPending() async {
    try {
      final status = await _authService.getUserStatus();
      return status == 'pending';
    } catch (e) {
      print('Check User Pending Error: $e');
      return false; // Default to not pending
    }
  }
}
