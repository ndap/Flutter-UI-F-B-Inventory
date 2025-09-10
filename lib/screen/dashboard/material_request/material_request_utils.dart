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
    VoidCallback onAddPressed, [
    VoidCallback? onFilterPressed,
    VoidCallback? onRefreshPressed,
    VoidCallback? onSummarizePressed,
    bool isRefreshing = false,
  ]) {
    return widgets.MaterialRequestHeader(
      searchController: searchController,
      onAddPressed: onAddPressed,
      onFilterPressed: onFilterPressed ?? () {},
      onRefreshPressed: onRefreshPressed ?? () {},
      onSummarizePressed: onSummarizePressed ?? () {},
      isRefreshing: isRefreshing,
    );
  }

  // Build tabs
  static Widget buildTabs(
    TabController tabController, {
    int pendingCount = 0,
    int approvedCount = 0,
    int rejectedCount = 0,
  }) {
    return widgets.MaterialRequestTabs(
      tabController: tabController,
      pendingCount: pendingCount,
      approvedCount: approvedCount,
      rejectedCount: rejectedCount,
    );
  }

  // Build request table
  static Widget buildRequestTable(
    List<MaterialRequest> requests, {
    void Function(String)? onDetailPressed,
  }) {
    return widgets.MaterialRequestTable(
      materialRequests: requests,
      onDetailPressed: onDetailPressed,
    );
  }
}
