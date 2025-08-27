import 'package:flutter/material.dart';
import 'search_bar.dart';
import 'action_buttons.dart';

class StockOpnameHeader extends StatelessWidget {
  final TextEditingController searchController;
  final VoidCallback onAddPressed;
  final VoidCallback onFilterPressed;

  const StockOpnameHeader({
    super.key,
    required this.searchController,
    required this.onAddPressed,
    required this.onFilterPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF1F5F9), width: 1)),
      ),
      child: Row(
        children: [
          Expanded(child: StockOpnameSearchBar(controller: searchController)),
          const SizedBox(width: 16),
          StockOpnameFilterButton(onPressed: onFilterPressed),
          const SizedBox(width: 16),
          StockOpnameAddButton(onPressed: onAddPressed),
        ],
      ),
    );
  }
}
