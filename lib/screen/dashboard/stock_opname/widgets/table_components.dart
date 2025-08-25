import 'package:flutter/material.dart';
import 'status_badge.dart';

class StockOpnameTableHeader extends StatelessWidget {
  final String text;
  final int flex;

  const StockOpnameTableHeader({super.key, required this.text, this.flex = 1});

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

class StockOpnameTableCell extends StatelessWidget {
  final String text;
  final int flex;

  const StockOpnameTableCell({super.key, required this.text, this.flex = 1});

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

class StockOpnameStatusCell extends StatelessWidget {
  final String status;
  final int flex;

  const StockOpnameStatusCell({super.key, required this.status, this.flex = 1});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Align(
        alignment: Alignment.centerLeft,
        child: StockOpnameStatusBadge(status: status, isCompact: true),
      ),
    );
  }
}

class StockOpnameActionCell extends StatelessWidget {
  final int flex;
  final void Function(int)? onDetailPressed;
  final Map<String, dynamic>? stockOpname;

  const StockOpnameActionCell({
    super.key,
    this.flex = 1,
    this.onDetailPressed,
    this.stockOpname,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: ElevatedButton(
        onPressed: () {
          if (onDetailPressed != null && stockOpname != null) {
            // Extract ID from docNum (assuming format like 'SO-2024-001')
            final docNum = stockOpname!['docNum'] as String;
            final idMatch = RegExp(r'SO-\d{4}-(\d+)').firstMatch(docNum);
            final id = idMatch != null ? int.parse(idMatch.group(1)!) : 1;
            onDetailPressed!(id);
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFE91E63),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          elevation: 0,
          minimumSize: const Size(60, 32),
        ),
        child: const Text('Detail', style: TextStyle(fontSize: 12)),
      ),
    );
  }
}
