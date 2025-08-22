import 'package:flutter/material.dart';

class AreaOutletStatusChip extends StatelessWidget {
  final String status;
  final bool isActive;

  const AreaOutletStatusChip({
    super.key,
    required this.status,
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    Color backgroundColor;
    Color textColor;
    String displayText;

    if (isActive) {
      backgroundColor = const Color(0xFFD1FAE5);
      textColor = const Color(0xFF059669);
      displayText = 'Active';
    } else {
      backgroundColor = const Color(0xFFFEE2E2);
      textColor = const Color(0xFFDC2626);
      displayText = 'Inactive';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        displayText,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: textColor,
        ),
      ),
    );
  }
}
