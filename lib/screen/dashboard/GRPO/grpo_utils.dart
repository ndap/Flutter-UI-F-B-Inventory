import 'package:flutter/material.dart';
import '../../../utils/number_utils.dart';
import 'widgets/index.dart' as widgets;

class GRPOUtils {
  static Widget buildHeader(
    BuildContext context, {
    required bool isMobile,
    required TextEditingController searchController,
    required VoidCallback onAdd,
  }) {
    return widgets.GRPOHeader(
      isMobile: isMobile,
      searchController: searchController,
      onAdd: onAdd,
    );
  }

  static Widget buildTabs(
    TabController tabController, {
    required bool isMobile,
    required int pendingCount,
    required int receivedCount,
  }) {
    return widgets.GRPOTabs(
      tabController: tabController,
      isMobile: isMobile,
      pendingCount: pendingCount,
      receivedCount: receivedCount,
    );
  }

  static Widget buildRequestTable(
    BuildContext context,
    List<Map<String, dynamic>> requests,
    bool isMobile,
    bool isTablet,
  ) {
    return widgets.GRPOTable(
      requests: requests,
      isMobile: isMobile,
      isTablet: isTablet,
      onItemTap: () {
        // Handle item tap
      },
    );
  }

  static Widget buildPagination({required bool isMobile}) {
    return widgets.GRPOPagination(
      isMobile: isMobile,
      currentPage: 1,
      totalPages: 1,
    );
  }

  static Widget buildFilterButton() {
    return widgets.FilterButton(onPressed: () {});
  }
}
