import 'package:flutter/material.dart';
import 'widgets/index.dart' as widgets;
import '../../../models/waste.dart';

class WasteUtils {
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

  static Widget buildHeader({
    required TextEditingController searchController,
    required VoidCallback onAddPressed,
    bool showAddButton = true
  }) {
    return widgets.WasteHeader(
      searchController: searchController,
      onAddPressed: onAddPressed,
      onFilterPressed: () {},
    );
  }

  static Widget buildTabs(TabController tabController) {
    return widgets.WasteTabs(tabController: tabController);
  }

  static Widget buildRequestTable(
    List<Waste> requests, {
    Function(String)? onDetailPressed,
  }) {
    return widgets.WasteTable(
      wastes: requests,
      isMobile: false,
      isTablet: false,
      onDetailPressed: onDetailPressed,
    );
  }
}
