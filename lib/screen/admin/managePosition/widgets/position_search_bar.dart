import 'package:flutter/material.dart';
import '../../../../widgets/components/search_bar.dart';

class PositionSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  const PositionSearchBar({
    super.key,
    required this.controller,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ReusableSearchBar(
      controller: controller,
      onChanged: onChanged,
      hintText: 'Search positions...',
    );
  }
}
