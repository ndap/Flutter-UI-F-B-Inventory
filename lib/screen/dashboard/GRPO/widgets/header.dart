import 'package:flutter/material.dart';
import 'search_bar.dart';
import 'action_buttons.dart';

class GRPOHeader extends StatelessWidget {
  final bool isMobile;
  final TextEditingController searchController;
  final VoidCallback onAdd;

  const GRPOHeader({
    super.key,
    required this.isMobile,
    required this.searchController,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 12 : 24),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF1F5F9), width: 1)),
      ),
      child: isMobile
          ? Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: GRPOSearchBar(
                        controller: searchController,
                        onChanged: (value) {},
                        hintText: 'Search...',
                        isMobile: true,
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilterButton(onPressed: () {}),
                  ],
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: AddButton(onPressed: onAdd, label: 'Add New'),
                ),
              ],
            )
          : Row(
              children: [
                Expanded(
                  child: GRPOSearchBar(
                    controller: searchController,
                    onChanged: (value) {},
                    hintText: 'Search...',
                  ),
                ),
                const SizedBox(width: 16),
                FilterButton(onPressed: () {}),
                const SizedBox(width: 16),
                AddButton(onPressed: onAdd, label: 'Add New GRPO'),
              ],
            ),
    );
  }
}
