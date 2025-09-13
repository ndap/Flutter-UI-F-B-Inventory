import 'package:flutter/material.dart';

class RouteUtils {
  static Route<T> _createNoAnimationRoute<T extends Object?>(
    Widget child, {
    String? routeName,
    Object? arguments,
  }) {
    return PageRouteBuilder<T>(
      pageBuilder: (context, animation, secondaryAnimation) => child,
      settings: RouteSettings(name: routeName, arguments: arguments),
      transitionsBuilder: (context, animation, secondaryAnimation, child) =>
          child,
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
      maintainState: true,
      opaque: true,
      barrierDismissible: false,
    );
  }

  static Future<T?> pushNoAnimation<T extends Object?>(
    BuildContext context,
    Widget page, {
    String? routeName,
    Object? arguments,
  }) {
    return Navigator.push<T>(
      context,
      _createNoAnimationRoute<T>(
        page,
        routeName: routeName,
        arguments: arguments,
      ),
    );
  }

  static Future<T?> pushReplacementNoAnimation<
    T extends Object?,
    TO extends Object?
  >(BuildContext context, Widget page, {String? routeName, Object? arguments}) {
    return Navigator.pushReplacement<T, TO>(
      context,
      _createNoAnimationRoute<T>(
        page,
        routeName: routeName,
        arguments: arguments,
      ),
    );
  }

  static Future<T?> pushAndRemoveUntilNoAnimation<T extends Object?>(
    BuildContext context,
    Widget page,
    RoutePredicate predicate, {
    String? routeName,
    Object? arguments,
  }) {
    return Navigator.pushAndRemoveUntil<T>(
      context,
      _createNoAnimationRoute<T>(
        page,
        routeName: routeName,
        arguments: arguments,
      ),
      predicate,
    );
  }

  static Future<T?> navigateAndClearStack<T extends Object?>(
    BuildContext context,
    Widget destination, {
    String? routeName,
  }) {
    return pushAndRemoveUntilNoAnimation<T>(
      context,
      destination,
      (route) => false,
      routeName: routeName,
    );
  }

  static void popNoAnimation<T extends Object?>(
    BuildContext context, [
    T? result,
  ]) {
    Navigator.pop<T>(context, result);
  }

  static void popUntilNoAnimation(
    BuildContext context,
    RoutePredicate predicate,
  ) {
    Navigator.popUntil(context, predicate);
  }

  static void popToRootNoAnimation(BuildContext context) {
    Navigator.popUntil(context, (route) => route.isFirst);
  }
}
