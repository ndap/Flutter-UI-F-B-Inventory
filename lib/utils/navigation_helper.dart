import 'package:flutter/material.dart';
import 'dart:async';

/// Navigation helper class for optimized and consistent navigation performance
class NavigationHelper {
  static Timer? _debounceTimer;
  static String? _lastRoute;
  
  /// Debounced navigation to prevent multiple rapid navigation calls
  static Future<void> navigateWithDebounce(
    BuildContext context,
    String route, {
    Duration debounceTime = const Duration(milliseconds: 200),
    String? fallbackRoute,
    VoidCallback? onNavigate,
  }) async {
    // Cancel previous timer if exists
    _debounceTimer?.cancel();
    
    // Check if widget is still mounted
    if (!context.mounted) return;
    
    // Prevent navigation to the same route
    final currentRoute = _getCurrentRoute(context);
    if (currentRoute == route || _lastRoute == route) return;
    
    _lastRoute = route;
    
    // Set up debounce timer
    _debounceTimer = Timer(debounceTime, () async {
      if (!context.mounted) return;
      
      try {
        await Navigator.pushNamed(context, route);
        onNavigate?.call();
      } catch (e) {
        debugPrint('Navigation error to $route: $e');
        
        // Try fallback route if navigation fails
        if (fallbackRoute != null && fallbackRoute != route && context.mounted) {
          try {
            await Navigator.pushNamed(context, fallbackRoute);
            onNavigate?.call();
          } catch (fallbackError) {
            debugPrint('Fallback navigation error to $fallbackRoute: $fallbackError');
          }
        }
      } finally {
        _lastRoute = null;
      }
    });
  }
  
  /// Get current route safely
  static String? _getCurrentRoute(BuildContext context) {
    try {
      return ModalRoute.of(context)?.settings.name;
    } catch (e) {
      return null;
    }
  }
  
  /// Cancel any pending navigation
  static void cancelPendingNavigation() {
    _debounceTimer?.cancel();
    _debounceTimer = null;
    _lastRoute = null;
  }
  
  /// Check if navigation is currently pending
  static bool get isNavigationPending => _debounceTimer?.isActive ?? false;
}

/// Mixin for widgets that need optimized navigation
mixin NavigationOptimizer<T extends StatefulWidget> on State<T> {
  bool _isNavigating = false;
  
  /// Optimized navigation method with state management
  Future<void> navigateOptimized(
    String route, {
    VoidCallback? onStateUpdate,
    String? fallbackRoute,
    VoidCallback? onNavigationComplete,
  }) async {
    // Prevent multiple simultaneous navigations
    if (_isNavigating || !mounted) return;
    
    _isNavigating = true;
    
    try {
      // Update state immediately for better UX
      if (onStateUpdate != null && mounted) {
        setState(onStateUpdate);
      }
      
      // Navigate with debouncing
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