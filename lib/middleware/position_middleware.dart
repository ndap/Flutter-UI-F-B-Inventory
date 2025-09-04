import 'package:flutter/material.dart';
import '../services/authService/auth_service.dart';
import '../utils/auth_routing.dart';

class PositionMiddleware {
  static const List<String> restrictedRoutesForITHeadOffice = [
    '/direct_purchase',
    '/grpo',
    '/transfer_stock',
    '/material_request',
    '/material_calculate',
    '/stock_opname',
    '/waste',
  ];

  static const List<String> restrictedRoutesForNonITHeadOffice = [
    '/admin_settings',
    '/approve_user',
    '/manage_position',
    '/manage_area_outlets',
    '/master_data',
  ];

  static bool isITHeadOffice(Map<String, dynamic>? userData) {
    if (userData == null) return false;

    try {
      final position = userData['position'];
      if (position is Map && position['position_name'] != null) {
        return position['position_name'].toString().toLowerCase() ==
            'it head office';
      }
      if (position is String) {
        return position.toLowerCase() == 'it head office';
      }
      return false;
    } catch (e) {
      debugPrint('Error checking IT Head Office position: $e');
      return false;
    }
  }

  static Future<bool> validatePositionAccess(
    BuildContext context,
    String route, {
    bool redirectOnFailure = true,
  }) async {
    try {
      // Tambahkan timeout untuk mencegah hanging
      final result = await Future.any([
        _performValidation(context, route, redirectOnFailure),
        Future.delayed(const Duration(seconds: 10), () => false),
      ]);

      return result;
    } catch (e) {
      debugPrint('Error in position middleware: $e');
      if (redirectOnFailure) {
        Navigator.pushReplacementNamed(context, '/dashboard');
      }
      return false;
    }
  }

  static Future<bool> _performValidation(
    BuildContext context,
    String route,
    bool redirectOnFailure,
  ) async {
    try {
      final isLoggedIn = await AuthService.isLoggedIn();
      if (!isLoggedIn) {
        if (redirectOnFailure) {
          Navigator.pushReplacementNamed(context, '/login');
        }
        return false;
      }

      final isApproved = await AuthRouting.isUserApproved();
      if (!isApproved) {
        if (redirectOnFailure) {
          Navigator.pushReplacementNamed(context, '/login');
        }
        return false;
      }

      final authService = AuthService();
      final result = await authService.getCurrentUser();

      if (result?['success'] == true && result?['data'] != null) {
        final userData = result!['data'];

        if (isITHeadOffice(userData) &&
            restrictedRoutesForITHeadOffice.contains(route)) {
          if (redirectOnFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Akses ditolak: Halaman ini tidak tersedia untuk IT Head Office',
                ),
                backgroundColor: Colors.red,
                duration: Duration(seconds: 3),
              ),
            );
            Navigator.pushReplacementNamed(context, '/dashboard');
          }
          return false;
        }
      }

      return true;
    } catch (e) {
      debugPrint('Error in validation: $e');
      return false;
    }
  }

  static Future<bool> isRouteAccessible(String route) async {
    try {
      // Tambahkan timeout untuk mencegah hanging
      final result = await Future.any([
        _checkRouteAccessibility(route),
        Future.delayed(
          const Duration(seconds: 5),
          () => true,
        ), // Default allow jika timeout
      ]);

      return result;
    } catch (e) {
      debugPrint('Error checking route accessibility: $e');
      return true; // Default allow jika ada error
    }
  }

  static Future<bool> _checkRouteAccessibility(String route) async {
    try {
      final authService = AuthService();
      final result = await authService.getCurrentUser();

      if (result?['success'] == true && result?['data'] != null) {
        final userData = result!['data'];

        if (isITHeadOffice(userData)) {
          return !restrictedRoutesForITHeadOffice.contains(route);
        }

        if (!isITHeadOffice(userData)) {
          return !restrictedRoutesForNonITHeadOffice.contains(route);
        }
      }

      return true;
    } catch (e) {
      debugPrint('Error in route accessibility check: $e');
      return true; // Default allow jika ada error
    }
  }
}
