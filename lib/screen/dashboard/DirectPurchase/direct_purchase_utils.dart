import 'package:flutter/material.dart';
import 'widgets/index.dart' as widgets;

class DirectPurchaseUtils {
  // Build purchase table
  static Widget buildPurchaseTable(
    List<dynamic> purchases,
    bool isMobile,
    bool isTablet, {
    Function(int)? onDetailPressed,
  }) {
    return widgets.DirectPurchaseTable(
      purchaseItems: purchases,
      isMobile: isMobile,
      isTablet: isTablet,
      onDetailPressed: onDetailPressed,
    );
  }
}
