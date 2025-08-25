import 'package:flutter/material.dart';

class TableHeader extends StatelessWidget {
  final String text;
  final int flex;

  const TableHeader({super.key, required this.text, this.flex = 1});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
    );
  }
}

