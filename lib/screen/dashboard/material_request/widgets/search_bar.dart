import 'package:flutter/material.dart';

class MaterialRequestSearchBar extends StatelessWidget {
  final TextEditingController controller;

  const MaterialRequestSearchBar({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          hintText: 'Search Material Request',
          hintStyle: const TextStyle(color: Color(0xFF9CA3AF)),
          prefixIcon: const Icon(Icons.search, color: Color(0xFF9CA3AF)),
          filled: true,
          fillColor: const Color(0xFFF8F9FA),
          contentPadding: const EdgeInsets.symmetric(
            vertical: 12,
            horizontal: 0,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFFE2E8F0), width: 2),
          ),
        ),
      ),
    );
  }
}

class MaterialRequestSearchResults extends StatelessWidget {
  final int resultCount;

  const MaterialRequestSearchResults({super.key, required this.resultCount});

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
