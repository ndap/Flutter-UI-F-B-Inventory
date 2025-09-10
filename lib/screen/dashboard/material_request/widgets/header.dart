import 'package:flutter/material.dart';
import 'search_bar.dart';
import 'action_buttons.dart';

class MaterialRequestHeader extends StatelessWidget {
  final TextEditingController searchController;
  final VoidCallback onAddPressed;
  final VoidCallback onFilterPressed;
  final VoidCallback onRefreshPressed;
  final VoidCallback onSummarizePressed;
  final bool isRefreshing;

  const MaterialRequestHeader({
    super.key,
    required this.searchController,
    required this.onAddPressed,
    required this.onFilterPressed,
    required this.onRefreshPressed,
    required this.onSummarizePressed,
    this.isRefreshing = false,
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
            child: MaterialRequestSearchBar(controller: searchController),
          ),
          const SizedBox(width: 16),
          MaterialRequestRefreshButton(
            onPressed: onRefreshPressed,
            isLoading: isRefreshing,
          ),
          const SizedBox(width: 16),
          MaterialRequestFilterButton(onPressed: onFilterPressed),
          const SizedBox(width: 16),
          MaterialRequestSummarizeButton(onPressed: onSummarizePressed),
          const SizedBox(width: 16),
          MaterialRequestAddButton(onPressed: onAddPressed),
        ],
      ),
    );
  }
}
