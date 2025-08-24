import 'package:flutter/material.dart';
import 'widgets/index.dart' as widgets;

class StockOpnameUtils {
  // Build title widget
  static Widget buildTitle(bool isMobile) {
    return widgets.StockOpnameTitle(isMobile: isMobile);
  }

  // Build header with search and actions
  static Widget buildHeader(
    bool isMobile,
    TextEditingController searchController,
    VoidCallback onAddPressed,
  ) {
    return widgets.StockOpnameHeader(
      isMobile: isMobile,
      searchController: searchController,
      onAddPressed: onAddPressed,
      onFilterPressed: () {
        // TODO: Implement filter functionality
      },
    );
  }

  // Build tabs
  static Widget buildTabs(
    TabController tabController,
    bool isMobile, {
    int pendingCount = 0,
    int completedCount = 0,
  }) {
    return widgets.StockOpnameTabs(
      tabController: tabController,
      isMobile: isMobile,
      pendingCount: pendingCount,
      completedCount: completedCount,
    );
  }

  // Build request table
  static Widget buildRequestTable(
    List<Map<String, dynamic>> requests,
    bool isMobile,
    bool isTablet, {
    Function(int)? onDetailPressed,
  }) {
    return widgets.StockOpnameTable(
      stockOpnames: requests,
      isMobile: isMobile,
      isTablet: isTablet,
      onDetailPressed: onDetailPressed,
    );
  }

  // Build pagination
  static Widget buildPagination(bool isMobile) {
    return widgets.StockOpnamePagination(isMobile: isMobile);
  }
}
