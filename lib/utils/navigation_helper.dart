import 'package:flutter/material.dart';
import 'dart:async';

/// Optimized navigation helper untuk mencegah crash dan lag
mixin NavigationOptimizer {
  bool _isNavigating = false;
  DateTime? _lastNavigationTime;

  /// Navigasi yang dioptimasi dengan debouncing dan error handling
  Future<void> navigateOptimized(
    String route, {
    String? fallbackRoute,
    VoidCallback? onStateUpdate,
    VoidCallback? onNavigationComplete,
    Duration debounceTime = const Duration(milliseconds: 300),
  }) async {
    // Debouncing untuk mencegah multiple navigation
    if (_isNavigating) {
      debugPrint('Navigation already in progress, skipping: $route');
      return;
    }

    // Check debounce time
    if (_lastNavigationTime != null) {
      final timeSinceLastNavigation = DateTime.now().difference(
        _lastNavigationTime!,
      );
      if (timeSinceLastNavigation < debounceTime) {
        debugPrint('Navigation too fast, debouncing: $route');
        return;
      }
    }

    _isNavigating = true;
    _lastNavigationTime = DateTime.now();

    try {
      // Update state sebelum navigasi
      onStateUpdate?.call();

      // Perform navigation dengan error handling
      await _performNavigation(route, fallbackRoute: fallbackRoute);

      // Callback setelah navigasi berhasil
      onNavigationComplete?.call();
    } catch (e) {
      debugPrint('Navigation failed for $route: $e');

      // Fallback navigation jika ada error
      if (fallbackRoute != null) {
        try {
          await _performNavigation(fallbackRoute);
        } catch (fallbackError) {
          debugPrint('Fallback navigation also failed: $fallbackError');
        }
      }
    } finally {
      _isNavigating = false;
    }
  }

  /// Perform actual navigation dengan error handling
  Future<void> _performNavigation(String route, {String? fallbackRoute}) async {
    try {
      // Gunakan pushReplacementNamed untuk navigasi yang lebih smooth
      await Navigator.pushReplacementNamed(navigatorKey.currentContext!, route);
    } catch (e) {
      debugPrint('PushReplacementNamed failed, trying pushNamed: $e');

      try {
        // Fallback ke pushNamed jika pushReplacementNamed gagal
        await Navigator.pushNamed(navigatorKey.currentContext!, route);
      } catch (pushError) {
        debugPrint('PushNamed also failed: $pushError');

        // Final fallback ke dashboard
        if (fallbackRoute != null && fallbackRoute != route) {
          try {
            await Navigator.pushReplacementNamed(
              navigatorKey.currentContext!,
              fallbackRoute,
            );
          } catch (finalError) {
            debugPrint('Final fallback navigation failed: $finalError');
            rethrow;
          }
        } else {
          rethrow;
        }
      }
    }
  }

  /// Get navigator key dari context
  GlobalKey<NavigatorState> get navigatorKey {
    return Navigator.of(navigatorKey.currentContext!).widget.key
        as GlobalKey<NavigatorState>;
  }

  /// Check if navigation is currently in progress
  bool get isNavigating => _isNavigating;

  /// Reset navigation state
  void resetNavigationState() {
    _isNavigating = false;
    _lastNavigationTime = null;
  }
}
