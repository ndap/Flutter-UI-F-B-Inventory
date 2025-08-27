import 'package:flutter/material.dart';
import '../../../utils/number_utils.dart';
import 'widgets/index.dart' as widgets;

class GRPOUtils {
  static Widget buildHeader(
    BuildContext context, {
    required TextEditingController searchController,
    required VoidCallback onAdd,
  }) {
    return widgets.GRPOHeader(searchController: searchController, onAdd: onAdd);
  }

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

  static Widget buildPagination() {
    return widgets.GRPOPagination(currentPage: 1, totalPages: 1);
  }

  static Widget buildFilterButton() {
    return widgets.FilterButton(onPressed: () {});
  }
}
