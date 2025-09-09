import 'package:flutter/material.dart';
import 'status_badge.dart';
import '../../../../config/theme_config.dart';

class DirectPurchaseTableHeader extends StatelessWidget {
  final String text;
  final int flex;

  const DirectPurchaseTableHeader({
    super.key,
    required this.text,
    this.flex = 1,
  });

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

class DirectPurchaseTableCell extends StatelessWidget {
  final String text;
  final int flex;

  const DirectPurchaseTableCell({super.key, required this.text, this.flex = 1});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
      ),
    );
  }
}

class DirectPurchaseStatusCell extends StatelessWidget {
  final String status;
  final int flex;

  const DirectPurchaseStatusCell({
    super.key,
    required this.status,
    this.flex = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Align(
        alignment: Alignment.centerLeft,
        child: DirectPurchaseStatusBadge(status: status, isCompact: true),
      ),
    );
  }
}

class DirectPurchaseActionCell extends StatelessWidget {
  final VoidCallback onPressed;
  final int flex;

  const DirectPurchaseActionCell({
    super.key,
    required this.onPressed,
    this.flex = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.primaryColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          elevation: 0,
        ),
        child: const Text('Detail', style: TextStyle(fontSize: 12)),
      ),
    );
  }
}
