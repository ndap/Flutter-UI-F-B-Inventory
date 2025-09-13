import 'package:flutter/material.dart';
import '../../../../widgets/components/search_bar.dart';

class StockOpnameSearchBar extends StatelessWidget {
  final TextEditingController controller;

  const StockOpnameSearchBar({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return ReusableSearchBar(
      controller: controller,
      hintText: 'Search',
      simpleStyle: true,
      height: 48,
    );
  }
}

class StockOpnameSearchResults extends StatelessWidget {
  final int resultCount;

  const StockOpnameSearchResults({super.key, required this.resultCount});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F9FF),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF0EA5E9)),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: Color(0xFF0EA5E9), size: 20),
          const SizedBox(width: 8),
          Text(
            'Found $resultCount results',
            style: const TextStyle(
              color: Color(0xFF0EA5E9),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
