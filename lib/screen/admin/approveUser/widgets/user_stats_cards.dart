import 'package:flutter/material.dart';
import '../../../../config/theme_config.dart';

class UserStatsCards extends StatelessWidget {
  final int totalCount;
  final int pendingCount;
  final int approvedCount;
  final int inactiveCount;

  const UserStatsCards({
    super.key,
    required this.totalCount,
    required this.pendingCount,
    required this.approvedCount,
    required this.inactiveCount,
  });

  @override
  Widget build(BuildContext context) {
    final stats = [
      {
        'title': 'Total Users',
        'value': totalCount,
        'icon': Icons.people,
        'color': AppTheme.primaryColor,
      },
      {
        'title': 'Pending',
        'value': pendingCount,
        'icon': Icons.pending_actions,
        'color': AppTheme.primaryColor,
      },
      {
        'title': 'Approved',
        'value': approvedCount,
        'icon': Icons.check_circle,
        'color': AppTheme.primaryColor,
      },
      {
        'title': 'Inactive',
        'value': inactiveCount,
        'icon': Icons.person_off,
        'color': const Color(0xFF6B7280),
      },
    ];

    return Row(
      children: stats
          .map(
            (stat) => Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: stat == stats.last ? 0 : 16),
                child: _buildStatCard(
                  title: stat['title'] as String,
                  value: (stat['value'] as int).toString(),
                  icon: stat['icon'] as IconData,
                  color: stat['color'] as Color,
                ),
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                const Spacer(),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF6B7280),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
