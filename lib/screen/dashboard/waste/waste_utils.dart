import 'package:flutter/material.dart';
import 'widgets/index.dart' as widgets;
import '../../../models/waste.dart';

class WasteUtils {
  // Build title widget
  static Widget buildTitle() {
    return const Padding(
      padding: EdgeInsets.only(bottom: 24),
      child: Text(
        "Waste",
        style: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: Color(0xFF111827),
        ),
      ),
    );
  }

  // Build header with search and actions
  static Widget buildHeader({
    required TextEditingController searchController,
    required VoidCallback onAddPressed,
  }) {
    return widgets.WasteHeader(
      searchController: searchController,
      onAddPressed: onAddPressed,
      onFilterPressed: () {},
    );
  }

  // Build tabs
  static Widget buildTabs(TabController tabController) {
    return widgets.WasteTabs(tabController: tabController);
  }

  // Build request table
  static Widget buildRequestTable(
    List<Waste> requests, {
    Function(int)? onDetailPressed,
  }) {
    return widgets.WasteTable(
      wastes: requests,
      isMobile: false,
      isTablet: false,
      onDetailPressed: onDetailPressed,
    );
  }

  // Build pagination
  static Widget buildPagination() {
    return widgets.WastePagination(
      currentPage: 1,
      totalPages: 3,
      totalItems: 13,
    );
  }
}
