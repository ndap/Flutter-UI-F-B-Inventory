import 'package:flutter/material.dart';

class StatusBadge extends StatelessWidget {
  final String status;
  final bool showIcon;
  final double fontSize;
  final EdgeInsets padding;

  const StatusBadge({
    super.key,
    required this.status,
    this.showIcon = true,
    this.fontSize = 12,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
  });

  @override
  Widget build(BuildContext context) {
    final statusConfig = _getStatusConfig(status);

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: statusConfig.backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showIcon) ...[
            Icon(
              statusConfig.icon,
              color: statusConfig.textColor,
              size: fontSize + 2,
            ),
            const SizedBox(width: 6),
          ],
          Text(
            statusConfig.displayText,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
              color: statusConfig.textColor,
            ),
          ),
        ],
      ),
    );
  }

  StatusConfig _getStatusConfig(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
      case 'pending area manager':
        return StatusConfig(
          backgroundColor: const Color(0xFFFEF3C7),
          textColor: const Color(0xFFD97706),
          icon: Icons.pending_rounded,
          displayText: 'PENDING',
        );
      case 'approved':
        return StatusConfig(
          backgroundColor: const Color(0xFFF0FDF4),
          textColor: const Color(0xFF16A34A),
          icon: Icons.check_circle_rounded,
          displayText: 'APPROVED',
        );
      case 'rejected':
        return StatusConfig(
          backgroundColor: const Color(0xFFFFF1F2),
          textColor: const Color(0xFFB91C1C),
          icon: Icons.cancel_rounded,
          displayText: 'REJECTED',
        );
      case 'draft':
        return StatusConfig(
          backgroundColor: const Color(0xFFF3F4F6),
          textColor: const Color(0xFF6B7280),
          icon: Icons.edit_note_rounded,
          displayText: 'DRAFT',
        );
      default:
        return StatusConfig(
          backgroundColor: const Color(0xFFF3F4F6),
          textColor: const Color(0xFF6B7280),
          icon: Icons.info_rounded,
          displayText: status.toUpperCase(),
        );
    }
  }
}

class StatusConfig {
  final Color backgroundColor;
  final Color textColor;
  final IconData icon;
  final String displayText;

  StatusConfig({
    required this.backgroundColor,
    required this.textColor,
    required this.icon,
    required this.displayText,
  });
}

// Compact version for tables
class CompactStatusBadge extends StatelessWidget {
  final String status;
  final double fontSize;

  const CompactStatusBadge({
    super.key,
    required this.status,
    this.fontSize = 11,
  });

  @override
  Widget build(BuildContext context) {
    final statusConfig = _getStatusConfig(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: statusConfig.backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        statusConfig.displayText,
        style: TextStyle(
          fontSize: fontSize,
          color: statusConfig.textColor,
          fontWeight: FontWeight.w500,
        ),
        textAlign: TextAlign.center,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  StatusConfig _getStatusConfig(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
      case 'pending area manager':
        return StatusConfig(
          backgroundColor: const Color(0xFFFEF3C7),
          textColor: const Color(0xFFD97706),
          icon: Icons.pending_rounded,
          displayText: 'Pending',
        );
      case 'approved':
        return StatusConfig(
          backgroundColor: const Color(0xFFF0FDF4),
          textColor: const Color(0xFF16A34A),
          icon: Icons.check_circle_rounded,
          displayText: 'Approved',
        );
      case 'rejected':
        return StatusConfig(
          backgroundColor: const Color(0xFFFFF1F2),
          textColor: const Color(0xFFB91C1C),
          icon: Icons.cancel_rounded,
          displayText: 'Rejected',
        );
      case 'draft':
        return StatusConfig(
          backgroundColor: const Color(0xFFF3F4F6),
          textColor: const Color(0xFF6B7280),
          icon: Icons.edit_note_rounded,
          displayText: 'Draft',
        );
      default:
        return StatusConfig(
          backgroundColor: const Color(0xFFF3F4F6),
          textColor: const Color(0xFF6B7280),
          icon: Icons.info_rounded,
          displayText: status,
        );
    }
  }
}
