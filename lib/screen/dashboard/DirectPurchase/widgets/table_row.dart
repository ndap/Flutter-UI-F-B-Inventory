import 'package:flutter/material.dart';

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
          bottom: isLast
              ? BorderSide.none
              : BorderSide(color: Colors.grey[300]!),
        ),
      ),
      child: Row(children: children),
    );
  }
}

