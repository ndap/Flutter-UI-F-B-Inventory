import 'package:flutter/material.dart';

class DashboardHeader extends StatelessWidget {
  final String currentDate;

  const DashboardHeader({super.key, required this.currentDate});

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(child: _buildDesktopDashboardHeader());
  }

  Widget _buildDesktopDashboardHeader() {
    return const Text(
      'Dashboard',
      style: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: Color(0xFF333333),
      ),
    );
  }
}
