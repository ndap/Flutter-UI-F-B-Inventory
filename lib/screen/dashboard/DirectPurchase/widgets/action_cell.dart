import 'package:flutter/material.dart';

class ActionCell extends StatelessWidget {
  final VoidCallback onPressed;

  const ActionCell({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      icon: const Icon(Icons.visibility),
      tooltip: 'Lihat Detail',
    );
  }
}

