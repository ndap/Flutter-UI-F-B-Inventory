import 'package:flutter/material.dart';

class NavigationHelper {
  /// Navigasi tanpa animasi menggunakan PageRouteBuilder
  static Future<T?> pushNoAnimation<T extends Object?>(
    BuildContext context,
    Widget page, {
    String? routeName,
    Object? arguments,
  }) {
    return Navigator.push<T>(
      context,
      PageRouteBuilder<T>(
        pageBuilder: (context, animation, secondaryAnimation) => page,
        settings: RouteSettings(name: routeName, arguments: arguments),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          // Tidak ada animasi sama sekali - langsung return child
          return child;
        },
        transitionDuration: Duration.zero, // Durasi transisi masuk = 0
        reverseTransitionDuration: Duration.zero, // Durasi transisi keluar = 0
        maintainState: true,
        opaque: true,
        barrierDismissible: false,
        fullscreenDialog: false,
      ),
    );
  }

  /// Replace route tanpa animasi
  static Future<T?> pushReplacementNoAnimation<
    T extends Object?,
    TO extends Object?
  >(BuildContext context, Widget page, {String? routeName, Object? arguments}) {
    return Navigator.pushReplacement<T, TO>(
      context,
      PageRouteBuilder<T>(
        pageBuilder: (context, animation, secondaryAnimation) => page,
        settings: RouteSettings(name: routeName, arguments: arguments),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          // Tidak ada animasi sama sekali - langsung return child
          return child;
        },
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
        maintainState: true,
        opaque: true,
        barrierDismissible: false,
        fullscreenDialog: false,
      ),
    );
  }

  /// Push and remove until tanpa animasi
  static Future<T?> pushAndRemoveUntilNoAnimation<T extends Object?>(
    BuildContext context,
    Widget page,
    RoutePredicate predicate, {
    String? routeName,
    Object? arguments,
  }) {
    return Navigator.pushAndRemoveUntil<T>(
      context,
      PageRouteBuilder<T>(
        pageBuilder: (context, animation, secondaryAnimation) => page,
        settings: RouteSettings(name: routeName, arguments: arguments),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          // Tidak ada animasi sama sekali - langsung return child
          return child;
        },
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
        maintainState: true,
        opaque: true,
        barrierDismissible: false,
        fullscreenDialog: false,
      ),
      predicate,
    );
  }

  /// Pop tanpa animasi
  static void popNoAnimation<T extends Object?>(
    BuildContext context, [
    T? result,
  ]) {
    Navigator.pop<T>(context, result);
  }

  /// Pop until tanpa animasi
  static void popUntilNoAnimation(
    BuildContext context,
    RoutePredicate predicate,
  ) {
    Navigator.popUntil(context, predicate);
  }

  /// Pop to root tanpa animasi
  static void popToRootNoAnimation(BuildContext context) {
    Navigator.popUntil(context, (route) => route.isFirst);
  }
}
