import 'package:flutter/material.dart';

class StatsCards extends StatelessWidget {
  final bool isMobile;
  final int directPurchaseCount;
  final VoidCallback onNavigateToPO;
  final VoidCallback onNavigateToDirectPurchase;
  final VoidCallback onNavigateToTransferOut;

  const StatsCards({
    super.key,
    required this.isMobile,
    required this.directPurchaseCount,
    required this.onNavigateToPO,
    required this.onNavigateToDirectPurchase,
    required this.onNavigateToTransferOut,
  });

  @override
  Widget build(BuildContext context) {
    if (isMobile) {
      return _buildEnhancedStatsCardsMobile();
    } else {
      return _buildStatsCardsVertical();
    }
  }

  Widget _buildEnhancedStatsCardsMobile() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool veryNarrow = constraints.maxWidth < 360;

        if (veryNarrow) {
          return Column(
            children: [
              _buildMobileStatsCard(
                title: 'Outstanding PO',
                value: '3',
                onPressed: onNavigateToPO,
                isSmall: false,
              ),
              const SizedBox(height: 16),
              _buildMobileStatsCard(
                title: 'Outstanding Direct Purchase',
                value: '$directPurchaseCount',
                onPressed: onNavigateToDirectPurchase,
                isSmall: false,
              ),
              const SizedBox(height: 16),
              _buildMobileStatsCard(
                title: 'Outstanding Transfer Out',
                value: '8',
                onPressed: onNavigateToTransferOut,
                isSmall: false,
              ),
            ],
          );
        }

        return Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildMobileStatsCard(
                    title: 'Outstanding PO',
                    value: '3',
                    onPressed: onNavigateToPO,
                    isSmall: true,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildMobileStatsCard(
                    title: 'Outstanding Direct Purchase',
                    value: '$directPurchaseCount',
                    onPressed: onNavigateToDirectPurchase,
                    isSmall: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildMobileStatsCard(
              title: 'Outstanding Transfer Out',
              value: '8',
              onPressed: onNavigateToTransferOut,
              isSmall: false,
            ),
          ],
        );
      },
    );
  }

  Widget _buildMobileStatsCard({
    required String title,
    required String value,
    required VoidCallback onPressed,
    required bool isSmall,
  }) {
    IconData cardIcon;
    Color accentColor;

    if (title.contains('PO')) {
      cardIcon = Icons.shopping_cart_outlined;
      accentColor = const Color(0xFFE91E63);
    } else if (title.contains('Direct Purchase')) {
      cardIcon = Icons.local_mall_outlined;
      accentColor = const Color(0xFFE91E63);
    } else {
      cardIcon = Icons.swap_horiz_outlined;
      accentColor = const Color(0xFFE91E63);
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onPressed,
          child: Padding(
            padding: EdgeInsets.all(isSmall ? 16 : 20),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: isSmall ? 13 : 14,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF64748B),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: isSmall ? 8 : 10),
                      Text(
                        value,
                        style: TextStyle(
                          fontSize: isSmall ? 24 : 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      SizedBox(height: isSmall ? 8 : 10),
                      Row(
                        children: [
                          Text(
                            'View Details',
                            style: TextStyle(
                              fontSize: isSmall ? 12 : 13,
                              fontWeight: FontWeight.w500,
                              color: Colors.black,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.arrow_forward_ios,
                            color: accentColor,
                            size: isSmall ? 12 : 14,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.all(isSmall ? 10 : 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE91E63).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    cardIcon,
                    color: accentColor,
                    size: isSmall ? 20 : 24,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatsCardsVertical() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildStatsCardWithAction(
                title: 'Outstanding PO',
                value: '3',
                onPressed: onNavigateToPO,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildStatsCardWithAction(
                title: 'Outstanding Direct Purchase',
                value: '$directPurchaseCount',
                onPressed: onNavigateToDirectPurchase,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildStatsCardWithAction(
          title: 'Outstanding Transfer Out',
          value: '8',
          onPressed: onNavigateToTransferOut,
        ),
      ],
    );
  }

  Widget _buildStatsCardWithAction({
    required String title,
    required String value,
    required VoidCallback onPressed,
  }) {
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontSize: 14, color: Colors.grey[700])),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFD23F8D),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
