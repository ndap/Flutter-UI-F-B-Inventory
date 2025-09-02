import 'package:flutter/material.dart';
import 'widgets/index.dart' as widgets;
import '../../../models/material_request.dart';

class MaterialRequestUtils {
  // Build title widget
  static Widget buildTitle() {
    return const Padding(
      padding: EdgeInsets.only(bottom: 24),
      child: Text(
        "Material Request",
        style: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: Color(0xFF111827),
        ),
      ),
    );
  }

  // Build header with search and actions
  static Widget buildHeader(
    TextEditingController searchController,
    VoidCallback onAddPressed,
  ) {
    return widgets.MaterialRequestHeader(
      isMobile: false,
      searchController: searchController,
      onAddPressed: onAddPressed,
      onFilterPressed: () {},
    );
  }

  // Build tabs
  static Widget buildTabs(
    TabController tabController, {
    int pendingCount = 0,
    int approvedCount = 0,
  }) {
    return widgets.MaterialRequestTabs(
      tabController: tabController,
      isMobile: false,
      pendingCount: pendingCount,
      approvedCount: approvedCount,
    );
  }

  // Build request table
  static Widget buildRequestTable(
    List<MaterialRequest> requests, {
    void Function(int)? onDetailPressed,
  }) {
    return widgets.MaterialRequestTable(
      materialRequests: requests,
      isMobile: false,
      isTablet: false,
      onDetailPressed: onDetailPressed,
    );
  }

  // Build pagination
  static Widget buildPagination() {
    return widgets.MaterialRequestPagination(isMobile: false);
  }
}
