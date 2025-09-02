import 'package:flutter/material.dart';
import '../../../config/theme_config.dart';

class StatsCards extends StatelessWidget {
  final int directPurchaseCount;
  final VoidCallback onNavigateToPO;
  final VoidCallback onNavigateToDirectPurchase;
  final VoidCallback onNavigateToTransferOut;

  const StatsCards({
    super.key,
    required this.directPurchaseCount,
    required this.onNavigateToPO,
    required this.onNavigateToDirectPurchase,
    required this.onNavigateToTransferOut,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(child: _buildStatsCardsVertical());
  }

  Widget _buildStatsCardsVertical() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _StatsCard(
                title: 'Outstanding PO',
                value: '3',
                onPressed: onNavigateToPO,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _StatsCard(
                title: 'Outstanding Direct Purchase',
                value: '$directPurchaseCount',
                onPressed: onNavigateToDirectPurchase,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _StatsCard(
          title: 'Outstanding Transfer Out',
          value: '8',
          onPressed: onNavigateToTransferOut,
        ),
      ],
    );
  }
}

class _StatsCard extends StatelessWidget {
  final String title;
  final String value;
  final VoidCallback onPressed;

  const _StatsCard({
    required this.title,
    required this.value,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(fontSize: 14, color: Colors.grey[700]),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryColor,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
