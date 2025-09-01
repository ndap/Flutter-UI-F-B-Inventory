import 'package:flutter/material.dart';
import '../../../../config/theme_config.dart';

class DirectPurchaseTabs extends StatelessWidget {
  final TabController tabController;
  final int allCount;
  final int pendingCount;
  final int approvedCount;
  final int rejectedCount;

  const DirectPurchaseTabs({
    super.key,
    required this.tabController,
    required this.allCount,
    required this.pendingCount,
    required this.approvedCount,
    required this.rejectedCount,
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
          _buildTab('Semua', allCount, const Color(0xFFF3F4F6)),
          _buildTab('Pending', pendingCount, const Color(0xFFFFF3CD)),
          _buildTab('Approved', approvedCount, const Color(0xFFD4EDDA)),
          _buildTab('Rejected', rejectedCount, const Color(0xFFF8D7DA)),
        ],
      ),
    );
  }

  Widget _buildTab(String text, int count, Color badgeColor) {
    return Tab(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(text),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: badgeColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(count.toString(), style: const TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }
}
