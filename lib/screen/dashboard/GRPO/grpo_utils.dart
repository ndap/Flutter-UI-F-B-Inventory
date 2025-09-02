import 'package:flutter/material.dart';
import '../../../utils/number_utils.dart';
import 'widgets/index.dart' as widgets;

class GRPOUtils {
  /// Build header dengan search bar dan tombol add
  static Widget buildHeader(
    BuildContext context, {
    required TextEditingController searchController,
    required VoidCallback onAdd,
  }) {
    return widgets.GRPOHeader(searchController: searchController, onAdd: onAdd);
  }

  /// Build tabs untuk pending dan received
  static Widget buildTabs(
    TabController tabController, {
    required int pendingCount,
    required int receivedCount,
  }) {
    return widgets.GRPOTabs(
      tabController: tabController,
      pendingCount: pendingCount,
      receivedCount: receivedCount,
    );
  }

  /// Build pagination widget
  static Widget buildPagination() {
    return widgets.GRPOPagination(currentPage: 1, totalPages: 1);
  }

  /// Build filter button
  static Widget buildFilterButton() {
    return widgets.FilterButton(onPressed: () {});
  }
}
