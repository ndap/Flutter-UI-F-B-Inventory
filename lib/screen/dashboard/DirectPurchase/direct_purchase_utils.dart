import 'package:flutter/material.dart';
import 'widgets/index.dart' as widgets;

class DirectPurchaseUtils {
  /// Build purchase table dengan konfigurasi yang fleksibel
  static Widget buildPurchaseTable(
    List<dynamic> purchases,
    bool isMobile,
    bool isTablet, {
    Function(String)? onDetailPressed,
  }) {
    if (purchases.isEmpty) {
      return _buildEmptyState();
    }

    return widgets.DirectPurchaseTable(
      purchaseItems: purchases,
      isMobile: isMobile,
      isTablet: isTablet,
      onDetailPressed: onDetailPressed,
    );
  }

  /// Build empty state ketika tidak ada data
  static Widget _buildEmptyState() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox_outlined, size: 64, color: Color(0xFF9CA3AF)),
            SizedBox(height: 16),
            Text(
              'Tidak ada data direct purchase',
              style: TextStyle(
                fontSize: 16,
                color: Color(0xFF6B7280),
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Data akan muncul setelah Anda menambahkan direct purchase',
              style: TextStyle(fontSize: 14, color: Color(0xFF9CA3AF)),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  /// Format currency untuk display
  static String formatCurrency(double amount) {
    return 'Rp ${amount.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}';
  }

  /// Format date untuk display
  static String formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
    } catch (e) {
      return dateString;
    }
  }

  /// Get status color berdasarkan status
  static Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return const Color(0xFFF59E0B);
      case 'approved':
        return const Color(0xFF10B981);
      case 'rejected':
      case 'reject':
        return const Color(0xFFEF4444);
      case 'approved_am':
        return const Color(0xFF3B82F6);
      case 'approved_scm':
        return const Color(0xFF8B5CF6);
      default:
        return const Color(0xFF6B7280);
    }
  }

  /// Get status text untuk display
  static String getStatusText(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'Pending';
      case 'approved':
        return 'Approved';
      case 'rejected':
      case 'reject':
        return 'Rejected';
      case 'approved_am':
        return 'Approved AM';
      case 'approved_scm':
        return 'Approved SCM';
      default:
        return status;
    }
  }
}
