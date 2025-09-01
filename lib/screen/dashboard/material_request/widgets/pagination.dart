import 'package:flutter/material.dart';
import '../../../../config/theme_config.dart';

class MaterialRequestPagination extends StatelessWidget {
  final bool isMobile;

  const MaterialRequestPagination({super.key, required this.isMobile});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 8 : 24),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0xFFF1F5F9), width: 1)),
      ),
      child: isMobile
          ? Column(
              children: [
                const Text(
                  '1 - 10 of 13 Pages',
                  style: TextStyle(color: Color(0xFF6B7280), fontSize: 14),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildPaginationButton(Icons.chevron_left),
                    _buildPaginationButton(Icons.chevron_right),
                  ],
                ),
              ],
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '1 - 10 of 13 Pages',
                  style: TextStyle(color: Color(0xFF6B7280), fontSize: 14),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildPaginationButton(Icons.chevron_left),
                    const SizedBox(width: 8),
                    _buildPageNumber('1', isActive: true),
                    const SizedBox(width: 8),
                    _buildPageNumber('2'),
                    const SizedBox(width: 8),
                    _buildPageNumber('3'),
                    const SizedBox(width: 8),
                    _buildPaginationButton(Icons.chevron_right),
                  ],
                ),
              ],
            ),
    );
  }

  Widget _buildPaginationButton(IconData icon) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE5E7EB)),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Icon(icon, size: 16, color: const Color(0xFF6B7280)),
    );
  }

  Widget _buildPageNumber(String number, {bool isActive = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isActive ? AppTheme.primaryColor : null,
        border: isActive ? null : Border.all(color: const Color(0xFFE5E7EB)),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        number,
        style: TextStyle(
          color: isActive ? Colors.white : const Color(0xFF6B7280),
        ),
      ),
    );
  }
}
