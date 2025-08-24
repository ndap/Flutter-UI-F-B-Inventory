import 'package:flutter/material.dart';
import 'status_badge.dart';
import 'action_buttons.dart';

class TableHeader extends StatelessWidget {
  final String text;
  final int flex;
  final TextAlign textAlign;

  const TableHeader({
    super.key,
    required this.text,
    this.flex = 1,
    this.textAlign = TextAlign.left,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 12,
          color: Color(0xFF374151),
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: textAlign,
      ),
    );
  }
}

class TableCell extends StatelessWidget {
  final String text;
  final int flex;
  final TextAlign textAlign;

  const TableCell({
    super.key,
    required this.text,
    this.flex = 1,
    this.textAlign = TextAlign.left,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: textAlign,
      ),
    );
  }
}

class TableRow extends StatelessWidget {
  final List<Widget> children;
  final bool isLast;

  const TableRow({super.key, required this.children, this.isLast = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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

class StatusCell extends StatelessWidget {
  final String status;
  final int flex;

  const StatusCell({super.key, required this.status, this.flex = 1});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Center(child: CompactStatusBadge(status: status)),
    );
  }
}
