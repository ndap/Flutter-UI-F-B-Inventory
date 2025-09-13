import 'package:flutter/material.dart';
import 'status_badge.dart';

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
