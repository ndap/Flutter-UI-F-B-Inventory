import 'package:flutter/material.dart';

class WasteSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final bool isMobile;

  const WasteSearchBar({
    super.key,
    required this.controller,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: TextField(
        controller: controller,
        decoration: const InputDecoration(
          hintText: 'Search waste...',
          hintStyle: TextStyle(color: Color(0xFF9CA3AF)),
          prefixIcon: Icon(Icons.search, color: Color(0xFF9CA3AF)),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 15),
        ),
      ),
    );
  }
}

class WasteSearchResults extends StatelessWidget {
  final int totalResults;
  final bool isMobile;

  const WasteSearchResults({
    super.key,
    required this.totalResults,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    if (totalResults == 0) return const SizedBox.shrink();

    return Container(
      padding: EdgeInsets.all(isMobile ? 8 : 16),
      margin: EdgeInsets.only(bottom: isMobile ? 8 : 16),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F9FF),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF0EA5E9), width: 1),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: Color(0xFF0EA5E9), size: 16),
          const SizedBox(width: 8),
          Text(
            'Found $totalResults waste items',
            style: const TextStyle(
              color: Color(0xFF0EA5E9),
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
