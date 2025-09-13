import 'package:flutter/material.dart';
import '../../../../config/theme_config.dart';

class StatsCards extends StatelessWidget {
  final int totalCount;
  final String type; // 'area' atau 'outlet'

  const StatsCards({super.key, required this.totalCount, required this.type});

  @override
  Widget build(BuildContext context) {
    return _buildStatCard(
      title: _getTitle(),
      value: totalCount.toString(),
      icon: _getIcon(),
      color: AppTheme.primaryColor,
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF64748B),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: color,
                      height: 1.1,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getTitle() {
    return type == 'area' ? 'Total Areas' : 'Total Outlets';
  }

  IconData _getIcon() {
    return type == 'area' ? Icons.location_on : Icons.store;
  }
}
