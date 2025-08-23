import 'package:flutter/material.dart';
import 'position_create_dialog.dart';
import 'position_update_dialog.dart';

class PositionDialog extends StatelessWidget {
  final Map<String, dynamic>? position;
  final VoidCallback onSuccess;

  const PositionDialog({super.key, this.position, required this.onSuccess});

  @override
  Widget build(BuildContext context) {
    // Jika ada position data, tampilkan dialog update
    if (position != null) {
      return PositionUpdateDialog(position: position!, onSuccess: onSuccess);
    }

    // Jika tidak ada position data, tampilkan dialog create
    return PositionCreateDialog(onSuccess: onSuccess);
  }
}
