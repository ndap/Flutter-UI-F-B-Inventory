import 'package:flutter/material.dart';
import '../../../../config/theme_config.dart';

class StockOpnameTabs extends StatelessWidget {
  final TabController tabController;
  final bool isMobile;
  final int pendingCount;
  final int completedCount;

  const StockOpnameTabs({
    super.key,
    required this.tabController,
    required this.isMobile,
    required this.pendingCount,
    required this.completedCount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF1F5F9), width: 1)),
      ),
      child: TabBar(
        controller: tabController,
        labelColor: AppTheme.primaryColor,
        unselectedLabelColor: const Color(0xFF6B7280),
        indicatorColor: AppTheme.primaryColor,
        indicatorWeight: 3,
        tabs: [
          Tab(text: 'Ongoing'),
          Tab(text: 'Completed'),
        ],
      ),
    );
  }
}
