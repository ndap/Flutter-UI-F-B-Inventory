import 'package:flutter/material.dart';
import 'search_bar.dart';
import 'filter_button.dart';
import 'add_button.dart';

class DirectPurchaseHeader extends StatelessWidget {
  final bool isMobile;
  final TextEditingController searchController;
  final VoidCallback onAddPressed;
  final VoidCallback onFilterPressed;

  const DirectPurchaseHeader({
    super.key,
    required this.isMobile,
    required this.searchController,
    required this.onAddPressed,
    required this.onFilterPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 8 : 24),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF1F5F9), width: 1)),
      ),
      child: Column(
        children: [
          if (isMobile) ...[
            // Mobile: Stack vertically
            DirectPurchaseSearchBar(
              controller: searchController,
              isMobile: isMobile,
              onChanged: (value) {},
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: FilterButton(onPressed: onFilterPressed)),
                const SizedBox(width: 16),
                Expanded(
                  flex: 2,
                  child: AddButton(
                    onPressed: onAddPressed,
                    label: 'Add Purchase',
                    isMobile: isMobile,
                  ),
                ),
              ],
            ),
          ] else ...[
            // Desktop & Tablet: Single row
            Row(
              children: [
                // Search Field
                Expanded(
                  child: DirectPurchaseSearchBar(
                    controller: searchController,
                    isMobile: isMobile,
                    onChanged: (value) {},
                  ),
                ),
                const SizedBox(width: 16),

                // Filter Button
                FilterButton(onPressed: onFilterPressed),
                const SizedBox(width: 16),

                // Add New Direct Purchase Button
                AddButton(
                  onPressed: onAddPressed,
                  label: 'Add Purchase',
                  isMobile: isMobile,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
