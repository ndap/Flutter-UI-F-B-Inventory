import 'package:flutter/material.dart';
import 'widgets/index.dart' as widgets;

class MaterialRequestUtils {
  // Build title widget
  static Widget buildTitle(bool isMobile) {
    return Padding(
      padding: EdgeInsets.only(bottom: isMobile ? 12 : 24),
      child: Text(
        "Material Request",
        style: TextStyle(
          fontSize: isMobile ? 24 : 28,
          fontWeight: FontWeight.bold,
          color: const Color(0xFF111827),
        ),
      ),
    );
  }

  // Build header with search and actions
  static Widget buildHeader(
    bool isMobile,
    TextEditingController searchController,
    VoidCallback onAddPressed,
  ) {
    return widgets.MaterialRequestHeader(
      isMobile: isMobile,
      searchController: searchController,
      onAddPressed: onAddPressed,
      onFilterPressed: () {
      },
    );
  }

  // Build tabs
  static Widget buildTabs(
    TabController tabController,
    bool isMobile, {
    int pendingCount = 0,
    int approvedCount = 0,
  }) {
    return widgets.MaterialRequestTabs(
      tabController: tabController,
      isMobile: isMobile,
      pendingCount: pendingCount,
      approvedCount: approvedCount,
    );
  }

  // Build request table
  static Widget buildRequestTable(
    List<Map<String, dynamic>> requests,
    bool isMobile,
    bool isTablet, {
    void Function(int)? onDetailPressed,
  }) {
    return widgets.MaterialRequestTable(
      materialRequests: requests,
      isMobile: isMobile,
      isTablet: isTablet,
      onDetailPressed: onDetailPressed,
    );
  }

  // Build pagination
  static Widget buildPagination(bool isMobile) {
    return widgets.MaterialRequestPagination(isMobile: isMobile);
  }
}
