import 'package:flutter/material.dart';

class GRPOTabs extends StatelessWidget {
  final TabController tabController;
  final bool isMobile;
  final int pendingCount;
  final int receivedCount;

  const GRPOTabs({
    super.key,
    required this.tabController,
    required this.isMobile,
    required this.pendingCount,
    required this.receivedCount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 24),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF1F5F9), width: 1)),
      ),
      child: TabBar(
        controller: tabController,
        labelColor: const Color(0xFFE91E63),
        unselectedLabelColor: const Color(0xFF6B7280),
        indicatorColor: const Color(0xFFE91E63),
        indicatorWeight: 3,
        tabs: [
          Tab(text: 'Pending ($pendingCount)'),
          Tab(text: 'Received ($receivedCount)'),
        ],
      ),
    );
  }
}
