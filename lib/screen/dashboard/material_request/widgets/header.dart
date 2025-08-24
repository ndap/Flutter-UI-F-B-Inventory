import 'package:flutter/material.dart';
import 'search_bar.dart';
import 'action_buttons.dart';

class MaterialRequestHeader extends StatelessWidget {
  final bool isMobile;
  final TextEditingController searchController;
  final VoidCallback onAddPressed;
  final VoidCallback onFilterPressed;

  const MaterialRequestHeader({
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
            MaterialRequestSearchBar(
              controller: searchController,
              isMobile: isMobile,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: MaterialRequestFilterButton(
                    onPressed: onFilterPressed,
                    isMobile: isMobile,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 2,
                  child: MaterialRequestAddButton(
                    onPressed: onAddPressed,
                    isMobile: isMobile,
                  ),
                ),
              ],
            ),
          ] else ...[
            // Desktop & Tablet: Single row
            Row(
              children: [
                Expanded(
                  child: MaterialRequestSearchBar(
                    controller: searchController,
                    isMobile: isMobile,
                  ),
                ),
                const SizedBox(width: 16),
                MaterialRequestFilterButton(
                  onPressed: onFilterPressed,
                  isMobile: isMobile,
                ),
                const SizedBox(width: 16),
                MaterialRequestAddButton(
                  onPressed: onAddPressed,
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
