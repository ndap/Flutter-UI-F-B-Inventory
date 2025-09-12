import 'package:flutter/material.dart';

/// Utility class untuk membuat route tanpa animasi
class RouteUtils {
  /// Membuat route tanpa animasi untuk navigasi
  static Route<T> createNoAnimationRoute<T extends Object?>(
    Widget child, {
    String? routeName,
    bool maintainState = true,
    bool opaque = true,
    bool barrierDismissible = false,
  }) {
    return PageRouteBuilder<T>(
      pageBuilder: (context, animation, secondaryAnimation) => child,
      settings: RouteSettings(name: routeName),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        // Tidak ada animasi sama sekali
        return child;
      },
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
      maintainState: maintainState,
      opaque: opaque,
      barrierDismissible: barrierDismissible,
    );
  }

  /// Navigate dengan route tanpa animasi
  static Future<T?> navigateNoAnimation<T extends Object?>(
    BuildContext context,
    Widget destination, {
    String? routeName,
    bool replace = false,
    bool clearStack = false,
  }) {
    final route = createNoAnimationRoute<T>(destination, routeName: routeName);

    if (clearStack) {
      return Navigator.pushAndRemoveUntil<T>(context, route, (route) => false);
    } else if (replace) {
      return Navigator.pushReplacement<T, dynamic>(context, route);
    } else {
      return Navigator.push<T>(context, route);
    }
  }

  /// Navigate dan clear stack tanpa animasi
  static Future<T?> navigateAndClearStack<T extends Object?>(
    BuildContext context,
    Widget destination, {
    String? routeName,
  }) {
    return navigateNoAnimation<T>(
      context,
      destination,
      routeName: routeName,
      clearStack: true,
    );
  }

  /// Navigate dan replace tanpa animasi
  static Future<T?> navigateAndReplace<T extends Object?>(
    BuildContext context,
    Widget destination, {
    String? routeName,
  }) {
    return navigateNoAnimation<T>(
      context,
      destination,
      routeName: routeName,
      replace: true,
    );
  }
}
