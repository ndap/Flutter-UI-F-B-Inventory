import 'package:flutter/material.dart';

class MaterialRequestTitle extends StatelessWidget {
  final bool isMobile;

  const MaterialRequestTitle({
    super.key,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isMobile ? 12 : 24),
      child: Text(
        "Material Request",
        style: TextStyle(
          fontSize: isMobile ? 24 : 28,
          fontWeight: FontWeight.bold,
          color: const Color(0xFF111827),
        ),
      ),
    );
  }
}
