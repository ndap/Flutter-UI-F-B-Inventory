import 'package:flutter/material.dart';
import 'search_bar.dart';
import 'action_buttons.dart';

class GRPOHeader extends StatelessWidget {
  final TextEditingController searchController;
  final VoidCallback onAdd;

  const GRPOHeader({
    super.key,
    required this.searchController,
    required this.onAdd,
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
