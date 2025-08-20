import 'package:flutter/material.dart';
import 'dart:async';

class NavigationHelper {
  static Timer? _debounceTimer;
  static String? _lastRoute;

  static Future<void> navigateWithDebounce(
    BuildContext context,
    String route, {
    Duration debounceTime = const Duration(milliseconds: 200),
    String? fallbackRoute,
    VoidCallback? onNavigate,
  }) async {
    _debounceTimer?.cancel();

    if (!context.mounted) return;

    final currentRoute = _getCurrentRoute(context);
    if (currentRoute == route || _lastRoute == route) return;

    _lastRoute = route;
    _debounceTimer = Timer(debounceTime, () async {
      if (!context.mounted) return;

      try {
        await Navigator.pushNamed(context, route);
        onNavigate?.call();
      } catch (e) {
        debugPrint('Navigation error to $route: $e');

        // Try fallback route if navigation fails
        if (fallbackRoute != null &&
            fallbackRoute != route &&
            context.mounted) {
          try {
            await Navigator.pushNamed(context, fallbackRoute);
            onNavigate?.call();
          } catch (fallbackError) {
            debugPrint(
              'Fallback navigation error to $fallbackRoute: $fallbackError',
            );
          }
        }
      } finally {
        _lastRoute = null;
      }
    });
  }

  static String? _getCurrentRoute(BuildContext context) {
    try {
      return ModalRoute.of(context)?.settings.name;
    } catch (e) {
      return null;
    }
  }

  static void cancelPendingNavigation() {
    _debounceTimer?.cancel();
    _debounceTimer = null;
    _lastRoute = null;
  }
}

mixin NavigationOptimizer<T extends StatefulWidget> on State<T> {
  bool _isNavigating = false;

  Future<void> navigateOptimized(
    String route, {
    VoidCallback? onStateUpdate,
    String? fallbackRoute,
    VoidCallback? onNavigationComplete,
  }) async {
    if (_isNavigating || !mounted) return;

    _isNavigating = true;

    try {
      if (onStateUpdate != null && mounted) {
        setState(onStateUpdate);
      }
      await NavigationHelper.navigateWithDebounce(
        context,
        route,
        fallbackRoute: fallbackRoute,
        onNavigate: onNavigationComplete,
      );
    } finally {
      if (mounted) {
        _isNavigating = false;
      }
    }
  }

  @override
  void dispose() {
    NavigationHelper.cancelPendingNavigation();
    super.dispose();
  }
}
