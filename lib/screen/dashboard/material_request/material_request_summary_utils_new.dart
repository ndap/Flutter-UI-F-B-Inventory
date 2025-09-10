import 'package:flutter/material.dart';
import 'widgets/material_request_summary_widgets.dart';
import '../../../models/material_request_summary.dart';

class MaterialRequestSummaryUtils {
  // Build title widget
  static Widget buildTitle() {
    return const Padding(
      padding: EdgeInsets.only(bottom: 24),
      child: Row(
        children: [
          Icon(Icons.summarize, size: 32, color: Color(0xFF1F2937)),
          SizedBox(width: 12),
          Text(
            'Material Request Summary',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
        ],
      ),
    );
  }

  // Build header with search and actions
  static Widget buildHeader(
    TextEditingController searchController,
    VoidCallback onAddPressed,
    VoidCallback onFilterPressed,
    VoidCallback onRefreshPressed,
    VoidCallback onSummarizePressed,
    bool isRefreshing,
    bool canCreateSummary,
  ) {
    return MaterialRequestSummaryHeader(
      searchController: searchController,
      onAddPressed: onAddPressed,
      onFilterPressed: onFilterPressed,
      onRefreshPressed: onRefreshPressed,
      onSummarizePressed: onSummarizePressed,
      isRefreshing: isRefreshing,
    );
  }

  // Build tabs
  static Widget buildTabs(
    TabController tabController, {
    required int pendingCount,
    required int approvedCount,
    required int rejectedCount,
  }) {
    return MaterialRequestSummaryTabs(
      tabController: tabController,
      pendingCount: pendingCount,
      approvedCount: approvedCount,
      rejectedCount: rejectedCount,
    );
  }

  // Build summary table
  static Widget buildSummaryTable(
    List<MaterialRequestSummary> summaries, {
    required Function(String) onDetailPressed,
  }) {
    return MaterialRequestSummaryTable(
      summaries: summaries,
      onDetailPressed: onDetailPressed,
    );
  }
}
