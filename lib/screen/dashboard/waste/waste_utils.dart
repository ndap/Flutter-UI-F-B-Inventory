import 'package:flutter/material.dart';
import 'widgets/index.dart' as widgets;

class WasteUtils {
  // Build title widget
  static Widget buildTitle(bool isMobile) {
    return Padding(
      padding: EdgeInsets.only(bottom: isMobile ? 12 : 24),
      child: Text(
        "Waste",
        style: TextStyle(
          fontSize: isMobile ? 24 : 28,
          fontWeight: FontWeight.bold,
          color: const Color(0xFF111827),
        ),
      ),
    );
  }

  // Build header with search and actions
  static Widget buildHeader({
    required bool isMobile,
    required TextEditingController searchController,
    required VoidCallback onAddPressed,
  }) {
    return widgets.WasteHeader(
      isMobile: isMobile,
      searchController: searchController,
      onAddPressed: onAddPressed,
      onFilterPressed: () {},
    );
  }

  // Build tabs
  static Widget buildTabs(TabController tabController) {
    return widgets.WasteTabs(tabController: tabController, isMobile: false);
  }

  // Build request table
  static Widget buildRequestTable(
    List<Map<String, dynamic>> requests,
    bool isMobile,
    bool isTablet, {
    Function(int)? onDetailPressed,
  }) {
    return widgets.WasteTable(
      wasteItems: requests,
      isMobile: isMobile,
      isTablet: isTablet,
      onDetailPressed: onDetailPressed,
    );
  }

  // Build pagination
  static Widget buildPagination(bool isMobile) {
    return widgets.WastePagination(
      isMobile: isMobile,
      currentPage: 1,
      totalPages: 3,
      totalItems: 13,
    );
  }
}
