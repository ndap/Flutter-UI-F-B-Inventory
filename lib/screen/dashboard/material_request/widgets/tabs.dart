import 'package:flutter/material.dart';
import '../../../../config/theme_config.dart';

class MaterialRequestTabs extends StatelessWidget {
  final TabController tabController;
  final int pendingCount;
  final int approvedCount;
  final int rejectedCount;

  const MaterialRequestTabs({
    super.key,
    required this.tabController,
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
          Tab(text: 'Pending'),
          Tab(text: 'Approved'),
          Tab(text: 'Rejected'),
        ],
      ),
    );
  }
}

// Mobile-specific tabs dihapus; menggunakan satu komponen tabs saja.
