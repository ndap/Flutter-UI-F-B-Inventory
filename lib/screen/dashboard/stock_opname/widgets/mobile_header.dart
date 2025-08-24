import 'package:flutter/material.dart';
import 'tabs.dart';

class StockOpnameMobileHeader extends StatelessWidget {
  final TabController tabController;
  final int pendingCount;
  final int completedCount;
  final VoidCallback onSearchPressed;

  const StockOpnameMobileHeader({
    super.key,
    required this.tabController,
    required this.pendingCount,
    required this.completedCount,
    required this.onSearchPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFE91E63),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFE91E63).withOpacity(0.2),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          // Title row dengan search button
          Row(
            children: [
              const Expanded(
                child: Text(
                  "Stock Opname",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: IconButton(
                  onPressed: onSearchPressed,
                  icon: const Icon(Icons.search_rounded, color: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Tabs
          StockOpnameMobileTabs(
            tabController: tabController,
            pendingCount: pendingCount,
            completedCount: completedCount,
          ),
        ],
      ),
    );
  }
}
