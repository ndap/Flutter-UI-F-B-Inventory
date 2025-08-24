import 'package:flutter/material.dart';

class StatusBadge extends StatelessWidget {
  final String status;
  final bool isCompact;

  const StatusBadge({super.key, required this.status, this.isCompact = false});

  @override
  Widget build(BuildContext context) {
    final statusInfo = _getStatusInfo(status);

    if (isCompact) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: statusInfo.backgroundColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          statusInfo.displayText,
          style: TextStyle(
            fontSize: 12,
            color: statusInfo.textColor,
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: statusInfo.backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(statusInfo.icon, size: 16, color: statusInfo.textColor),
          const SizedBox(width: 6),
          Text(
            statusInfo.displayText,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: statusInfo.textColor,
            ),
          ),
        ],
      ),
    );
  }

  StatusInfo _getStatusInfo(String status) {
    final lower = status.toLowerCase();

    switch (lower) {
      case 'pending':
        return StatusInfo(
          backgroundColor: const Color(0xFFFEF3C7),
          textColor: const Color(0xFFD97706),
          icon: Icons.pending_rounded,
          displayText: 'PENDING',
        );
      case 'shipping':
        return StatusInfo(
          backgroundColor: const Color(0xFFFEF3C7),
          textColor: const Color(0xFFD97706),
          icon: Icons.local_shipping_rounded,
          displayText: 'SHIPPING',
        );
      case 'received':
      case 'approved':
        return StatusInfo(
          backgroundColor: const Color(0xFFDCFCE7),
          textColor: const Color(0xFF059669),
          icon: Icons.check_circle_rounded,
          displayText: 'RECEIVED',
        );
      case 'draft':
        return StatusInfo(
          backgroundColor: const Color(0xFFF3F4F6),
          textColor: const Color(0xFF6B7280),
          icon: Icons.edit_note_rounded,
          displayText: 'DRAFT',
        );
      case 'rejected':
        return StatusInfo(
          backgroundColor: const Color(0xFFFEF2F2),
          textColor: const Color(0xFFDC2626),
          icon: Icons.cancel_rounded,
          displayText: 'REJECTED',
        );
      default:
        return StatusInfo(
          backgroundColor: const Color(0xFFF3F4F6),
          textColor: const Color(0xFF6B7280),
          icon: Icons.info_rounded,
          displayText: status.toUpperCase(),
        );
    }
  }
}

class CompactStatusBadge extends StatelessWidget {
  final String status;

  const CompactStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    return StatusBadge(status: status, isCompact: true);
  }
}

class StatusInfo {
  final Color backgroundColor;
  final Color textColor;
  final IconData icon;
  final String displayText;

  const StatusInfo({
    required this.backgroundColor,
    required this.textColor,
    required this.icon,
    required this.displayText,
  });
}
