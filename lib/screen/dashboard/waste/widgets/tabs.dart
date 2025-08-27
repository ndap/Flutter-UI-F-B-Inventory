import 'package:flutter/material.dart';

class WasteTabs extends StatelessWidget {
  final TabController tabController;

  const WasteTabs({super.key, required this.tabController});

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
          Tab(text: 'Pending'),
          Tab(text: 'Approved'),
        ],
      ),
    );
  }
}
