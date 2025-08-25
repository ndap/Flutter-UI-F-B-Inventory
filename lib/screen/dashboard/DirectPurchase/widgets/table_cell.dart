import 'package:flutter/material.dart';

class TableCell extends StatelessWidget {
  final String text;
  final int flex;

  const TableCell({super.key, required this.text, this.flex = 1});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        style: const TextStyle(fontSize: 14),
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

