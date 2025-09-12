import 'package:flutter/material.dart';
import '../config/theme_config.dart';

// Base Table Header Component
class BaseTableHeader extends StatelessWidget {
  final String text;
  final int flex;

  const BaseTableHeader({super.key, required this.text, this.flex = 1});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 13,
          color: Color(0xFF374151),
        ),
      ),
    );
  }
}

// Base Table Cell Component
class BaseTableCell extends StatelessWidget {
  final String text;
  final int flex;
  final TextAlign? textAlign;
  final TextStyle? textStyle;

  const BaseTableCell({
    super.key,
    required this.text,
    this.flex = 1,
    this.textAlign,
    this.textStyle,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        style:
            textStyle ??
            const TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
        textAlign: textAlign ?? TextAlign.left,
      ),
    );
  }
}

// Base Status Badge Component
class BaseStatusBadge extends StatelessWidget {
  final String status;
  final bool isCompact;

  const BaseStatusBadge({
    super.key,
    required this.status,
    this.isCompact = false,
  });

  String _getDisplayText(String status) {
    switch (status.toLowerCase()) {
      case 'approved area manager':
        return 'Approved';
      default:
        return status[0].toUpperCase() + status.substring(1);
    }
  }

  @override
  Widget build(BuildContext context) {
    Color backgroundColor;
    Color textColor;
    IconData icon;

    switch (status.toLowerCase()) {
      case 'draft':
        backgroundColor = const Color(0xFFFEF3C7);
        textColor = const Color(0xFFD97706);
        icon = isCompact ? Icons.edit : Icons.edit_outlined;
        break;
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
      case 'approved area manager':
        backgroundColor = const Color(0xFFD1FAE5);
        textColor = const Color(0xFF059669);
        icon = isCompact ? Icons.check_circle : Icons.check_circle;
        break;
      case 'reject':
      case 'rejected':
        backgroundColor = const Color(0xFFFEE2E2);
        textColor = const Color(0xFFDC2626);
        icon = isCompact ? Icons.cancel : Icons.cancel_outlined;
        break;
      case 'completed':
        backgroundColor = const Color(0xFFDBEAFE);
        textColor = const Color(0xFF1D4ED8);
        icon = isCompact ? Icons.done_all : Icons.done_all_outlined;
        break;
      case 'in progress':
        backgroundColor = const Color(0xFFE0E7FF);
        textColor = const Color(0xFF3730A3);
        icon = isCompact ? Icons.pending : Icons.pending_outlined;
        break;
      case 'cancelled':
        backgroundColor = const Color(0xFFF3F4F6);
        textColor = const Color(0xFF6B7280);
        icon = isCompact ? Icons.block : Icons.block_outlined;
        break;
      default:
        backgroundColor = const Color(0xFFF3F4F6);
        textColor = const Color(0xFF6B7280);
        icon = Icons.help;
    }

    String displayText = _getDisplayText(status);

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
}

// Base Action Cell Component
class BaseActionCell extends StatelessWidget {
  final VoidCallback onPressed;
  final int flex;
  final String buttonText;
  final Color? buttonColor;

  const BaseActionCell({
    super.key,
    required this.onPressed,
    this.flex = 1,
    this.buttonText = 'Detail',
    this.buttonColor,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: buttonColor ?? AppTheme.primaryColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          elevation: 0,
        ),
        child: Text(buttonText, style: const TextStyle(fontSize: 12)),
      ),
    );
  }
}

// Base Empty State Component
class BaseEmptyState extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const BaseEmptyState({
    super.key,
    required this.title,
    required this.subtitle,
    this.icon = Icons.inbox_outlined,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 14, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

// Base Table Container
class BaseTableContainer extends StatelessWidget {
  final List<Widget> children;
  final EdgeInsets? margin;

  const BaseTableContainer({super.key, required this.children, this.margin});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Container(
        margin: margin ?? const EdgeInsets.symmetric(horizontal: 24),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFE5E7EB)),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(children: children),
      ),
    );
  }
}

// Base Table Header Row
class BaseTableHeaderRow extends StatelessWidget {
  final List<Widget> children;

  const BaseTableHeaderRow({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: const BoxDecoration(
        color: Color(0xFFF8F9FA),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(8),
          topRight: Radius.circular(8),
        ),
      ),
      child: Row(children: children),
    );
  }
}

// Base Table Row
class BaseTableRow extends StatelessWidget {
  final List<Widget> children;
  final bool isLast;

  const BaseTableRow({super.key, required this.children, this.isLast = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: isLast ? Colors.transparent : const Color(0xFFE5E7EB),
            width: 1,
          ),
        ),
      ),
      child: Row(children: children),
    );
  }
}
