import 'package:flutter/material.dart';

class DirectPurchaseStatusBadge extends StatelessWidget {
  final String status;
  final bool isCompact;

  const DirectPurchaseStatusBadge({
    super.key,
    required this.status,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    Color backgroundColor;
    Color textColor;
    IconData icon;

    switch (status.toLowerCase()) {
      case 'pending':
        backgroundColor = const Color(0xFFFEF3C7);
        textColor = const Color(0xFFD97706);
        icon = isCompact ? Icons.schedule : Icons.schedule_outlined;
        break;
      case 'approved':
        backgroundColor = const Color(0xFFD1FAE5);
        textColor = const Color(0xFF059669);
        icon = isCompact ? Icons.check_circle : Icons.check_circle_outline;
        break;
      case 'approved_am':
        backgroundColor = const Color(0xFFDBEAFE);
        textColor = const Color(0xFF2563EB);
        icon = isCompact ? Icons.check_circle : Icons.check_circle_outline;
        break;
      case 'approved_scm':
        backgroundColor = const Color(0xFFEDE9FE);
        textColor = const Color(0xFF7C3AED);
        icon = isCompact ? Icons.check_circle : Icons.check_circle_outline;
        break;
      case 'reject':
      case 'rejected':
        backgroundColor = const Color(0xFFFEE2E2);
        textColor = const Color(0xFFDC2626);
        icon = isCompact ? Icons.cancel : Icons.cancel_outlined;
        break;
      default:
        backgroundColor = const Color(0xFFF3F4F6);
        textColor = const Color(0xFF6B7280);
        icon = Icons.help;
    }

    String displayText = _getStatusDisplayText(status);

    if (isCompact) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: textColor, size: 12),
            const SizedBox(width: 4),
            Text(
              displayText,
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.w600,
                fontSize: 10,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: textColor, size: 16),
          const SizedBox(width: 6),
          Text(
            displayText,
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  String _getStatusDisplayText(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'Pending';
      case 'approved':
        return 'Approved';
      case 'approved_am':
        return 'Approved AM';
      case 'approved_scm':
        return 'Approved SCM';
      case 'reject':
      case 'rejected':
        return 'Rejected';
      default:
        return status[0].toUpperCase() + status.substring(1);
    }
  }
}
