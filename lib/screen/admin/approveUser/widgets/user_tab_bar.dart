import 'package:flutter/material.dart';
import '../../../../config/theme_config.dart';

class UserTabBar extends StatelessWidget {
  final TabController tabController;
  final int pendingCount;
  final int approvedCount;
  final int inactiveCount;

  const UserTabBar({
    super.key,
    required this.tabController,
    required this.pendingCount,
    required this.approvedCount,
    required this.inactiveCount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TabBar(
        controller: tabController,
        labelColor: AppTheme.primaryColor,
        unselectedLabelColor: const Color(0xFF6B7280),
        indicatorColor: AppTheme.primaryColor,
        indicatorWeight: 3,
        labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
        unselectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w500,
          fontSize: 16,
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        isScrollable: false,
        tabAlignment: TabAlignment.fill,
        tabs: _buildTabs(),
      ),
    );
  }

  List<Tab> _buildTabs() {
    final tabData = [
      {
        'icon': Icons.pending_actions,
        'label': 'Pending',
        'count': pendingCount,
      },
      {'icon': Icons.check_circle, 'label': 'Approved', 'count': approvedCount},
      {
        'icon': Icons.person_off,
        'label': 'Set InActive',
        'count': inactiveCount,
      },
    ];

    return tabData
        .map(
          (data) => Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(data['icon'] as IconData, size: 20),
                const SizedBox(width: 8),
                Text(data['label'] as String),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${data['count']}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        )
        .toList();
  }
}
