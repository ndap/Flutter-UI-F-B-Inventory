import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../screen/dashboard/dashboard.dart';
import '../screen/dashboard/guest/index.dart';

class AuthRouting {
  static bool _isUserActiveFromData(dynamic isActive) {
    if (isActive == null) return false;
    if (isActive == true || isActive == 1) return true;
    if (isActive == false || isActive == 0) return false;
    if (isActive is String) {
      return isActive.toLowerCase() == 'true' || isActive == '1';
    }
    return false;
  }

  static Future<void> navigateToAppropriateDashboard(
    BuildContext context,
  ) async {
    try {
      final isLoggedIn = await AuthService.isLoggedIn();
      if (!isLoggedIn || !context.mounted) return;

      final authService = AuthService();
      final user = await authService.getCurrentUser();
      final isActive = _isUserActiveFromData(user?['isActive']);

      if (!context.mounted) return;

      final targetPage = isActive
          ? const DashboardPageRefactored()
          : const GuestDashboardPage();

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => targetPage),
      );
    } catch (e) {
      if (context.mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const DashboardPageRefactored()),
        );
      }
    }
  }

  static Future<Widget> getAppropriateDashboard() async {
    try {
      final isLoggedIn = await AuthService.isLoggedIn();
      if (!isLoggedIn) {
        return const Scaffold(
          body: Center(child: Text('Please login to continue')),
        );
      }

      final authService = AuthService();
      final user = await authService.getCurrentUser();
      final isActive = _isUserActiveFromData(user?['isActive']);

      return isActive ? const DashboardPageRefactored() : const GuestDashboardPage();
    } catch (e) {
      return const DashboardPageRefactored();
    }
  }

  static Future<bool> isUserApproved() async {
    try {
      final authService = AuthService();
      final user = await authService.getCurrentUser();
      return _isUserActiveFromData(user?['isActive']);
    } catch (e) {
      return false;
    }
  }

  static Future<bool> isUserPending() async {
    try {
      final authService = AuthService();
      final user = await authService.getCurrentUser();
      final isActive = _isUserActiveFromData(user?['isActive']);
      return !isActive;
    } catch (e) {
      return true;
    }
  }
}
