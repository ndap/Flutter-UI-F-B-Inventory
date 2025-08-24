import 'package:flutter/material.dart';

class StockOpnameTitle extends StatelessWidget {
  final bool isMobile;

  const StockOpnameTitle({super.key, required this.isMobile});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isMobile ? 12 : 24),
      child: Text(
        "Stock Opname",
        style: TextStyle(
          fontSize: isMobile ? 24 : 28,
          fontWeight: FontWeight.bold,
          color: const Color(0xFF111827),
        ),
      ),
    );
  }
}
