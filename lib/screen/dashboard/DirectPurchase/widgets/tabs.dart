import 'package:flutter/material.dart';

class DirectPurchaseTabs extends StatelessWidget {
  final TabController tabController;
  final bool isMobile;

  const DirectPurchaseTabs({
    super.key,
    required this.tabController,
    required this.isMobile,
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
        labelColor: const Color(0xFFE91E63),
        unselectedLabelColor: const Color(0xFF6B7280),
        indicatorColor: const Color(0xFFE91E63),
        indicatorWeight: 3,
        tabs: const [
          Tab(text: 'Semua'),
          Tab(text: 'Draft'),
          Tab(text: 'Pending'),
          Tab(text: 'Approved'),
          Tab(text: 'Rejected'),
        ],
      ),
    );
  }
}

class DirectPurchaseMobileTabs extends StatelessWidget {
  final TabController tabController;
  final int allCount;
  final int draftCount;
  final int pendingCount;
  final int approvedCount;
  final int rejectedCount;

  const DirectPurchaseMobileTabs({
    super.key,
    required this.tabController,
    required this.allCount,
    required this.draftCount,
    required this.pendingCount,
    required this.approvedCount,
    required this.rejectedCount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(16),
      ),
      child: TabBar(
        controller: tabController,
        labelColor: Colors.white,
        unselectedLabelColor: Colors.white70,
        indicatorColor: Colors.white,
        indicatorWeight: 3,
        indicatorPadding: const EdgeInsets.symmetric(horizontal: 20),
        labelStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        tabs: [
          _buildMobileTab('Semua', allCount, Icons.list),
          _buildMobileTab('Draft', draftCount, Icons.edit),
          _buildMobileTab('Pending', pendingCount, Icons.pending_actions),
          _buildMobileTab('Approved', approvedCount, Icons.check_circle),
          _buildMobileTab('Rejected', rejectedCount, Icons.cancel),
        ],
      ),
    );
  }

  Widget _buildMobileTab(String text, int count, IconData icon) {
    return Tab(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 16),
          const SizedBox(width: 8),
          Text(text),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              count.toString(),
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFFE91E63),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
