import 'package:flutter/material.dart';

class StatusUtils {
  static Widget buildStatusChip(String status) {
    Color backgroundColor;
    Color textColor;
    IconData icon;

    switch (status.toLowerCase()) {
      case 'pending':
        backgroundColor = const Color(0xFFFEF3C7);
        textColor = const Color(0xFF92400E);
        icon = Icons.pending;
        break;
      case 'approved area manager':
      case 'approved proc':
        backgroundColor = const Color(0xFFD1FAE5);
        textColor = const Color(0xFF065F46);
        icon = Icons.check_circle;
        break;
      case 'rejected':
        backgroundColor = const Color(0xFFFEE2E2);
        textColor = const Color(0xFF991B1B);
        icon = Icons.cancel;
        break;
      default:
        backgroundColor = const Color(0xFFF3F4F6);
        textColor = const Color(0xFF6B7280);
        icon = Icons.help_outline;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: textColor),
          const SizedBox(width: 4),
          Text(
            status,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  static Map<String, Color> getStatusColors(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return {
          'background': const Color(0xFFFEF3C7),
          'text': const Color(0xFF92400E),
        };
      case 'approved area manager':
      case 'approved proc':
        return {
          'background': const Color(0xFFD1FAE5),
          'text': const Color(0xFF065F46),
        };
      case 'rejected':
        return {
          'background': const Color(0xFFFEE2E2),
          'text': const Color(0xFF991B1B),
        };
      default:
        return {
          'background': const Color(0xFFF3F4F6),
          'text': const Color(0xFF6B7280),
        };
    }
  }
}
