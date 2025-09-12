import 'package:flutter/material.dart';
import '../../../../config/theme_config.dart';
import 'add_transfer_out_dialog.dart';
import 'transfer_out_detail.dart';
import '../../../../models/transfer.dart';

class TransferOutUtils {
  static void showAddTransferOutDialog(BuildContext context,{VoidCallback? onCreated}) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return AddTransferOutDialog(onCreated: onCreated);
      },
    );
  }

  static Widget buildRequestTable(
    BuildContext context,
    List<Map<String, dynamic>> requests,
  ) {
    if (requests.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox_outlined, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No transfer out requests found',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 24),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFE5E7EB)),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            // Table Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: const BoxDecoration(
                color: Color(0xFFF8F9FA),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(8),
                  topRight: Radius.circular(8),
                ),
              ),
              child: Row(
                children: [
                  _buildHeaderCell('No. Transfer Out', flex: 2),
                  _buildHeaderCell('Transfer Date', flex: 2),
                  _buildHeaderCell('Destination Outlet', flex: 2),
                  _buildHeaderCell('Qty', flex: 1),
                  _buildHeaderCell('Status', flex: 2),
                  _buildHeaderCell('Action', flex: 1),
                ],
              ),
            ),
            // Table Rows
            ...requests.asMap().entries.map((entry) {
              int index = entry.key;
              Map<String, dynamic> request = entry.value;
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: const Color(0xFFF1F5F9),
                      width: index == 0 ? 0 : 1,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    _buildDataCell(request['docNum'], flex: 2),
                    _buildDataCell(request['date'], flex: 2),
                    _buildDataCell(request['outlet'], flex: 2),
                    _buildDataCell(request['qty'].toString(), flex: 1),
                    _buildStatusCell(request['status'], flex: 2),
                    _buildActionCell(context, flex: 1),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  static Widget buildRequestTableFromModel(
    BuildContext context,
    List<Transfer> transfers,
  ) {
    if (transfers.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox_outlined, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No transfer out requests found',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 24),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFE5E7EB)),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            // Table Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: const BoxDecoration(
                color: Color(0xFFF8F9FA),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(8),
                  topRight: Radius.circular(8),
                ),
              ),
              child: Row(
                children: [
                  _buildHeaderCell('No. Transfer Out', flex: 2),
                  _buildHeaderCell('Transfer Date', flex: 2),
                  _buildHeaderCell('From Outlet', flex: 2),
                  _buildHeaderCell('To Outlet', flex: 2),
                  _buildHeaderCell('Qty', flex: 1),
                  _buildHeaderCell('Status', flex: 2),
                  _buildHeaderCell('Action', flex: 1),
                ],
              ),
            ),
            // Table Rows
            ...transfers.asMap().entries.map((entry) {
              int index = entry.key;
              final t = entry.value;
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: const Color(0xFFF1F5F9),
                      width: index == 0 ? 0 : 1,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    _buildDataCell(t.transferNumber, flex: 2),
                    _buildDataCell(t.transferDate, flex: 2),
                    _buildDataCell(t.fromOutlet, flex: 2),
                    _buildDataCell(t.toOutlet, flex: 2),
                    _buildDataCell(t.totalItems.toString(), flex: 1),
                    _buildStatusCell(_normalizeStatus(t.status), flex: 2),
                    _buildActionCell(context, flex: 1),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  static String _normalizeStatus(String status) {
    final s = status.toLowerCase();
    if (s.contains('approved')) return 'Approved';
    if (s.contains('rejected')) return 'Rejected';
    if (s.contains('pending')) return 'Pending';
    return status.isEmpty ? 'Pending' : status;
  }

  static Widget _buildHeaderCell(String text, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 13,
          color: Color(0xFF374151),
        ),
      ),
    );
  }

  static Widget _buildDataCell(String text, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
      ),
    );
  }

  static Widget _buildStatusCell(String status, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Align(
        alignment: Alignment.centerLeft,
        child: Container(
          width: 140,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: _getStatusColor(status),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            status,
            style: TextStyle(
              fontSize: 12,
              color: _getStatusTextColor(status),
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }

  static Widget _buildActionCell(BuildContext context, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: ElevatedButton(
        onPressed: () => _showTransferOutDetailDialog(context),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.primaryColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          elevation: 0,
        ),
        child: const Text('Detail', style: TextStyle(fontSize: 12)),
      ),
    );
  }

  static void _showTransferOutDetailDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const TransferOutDetailDialog(
        transferId: 1, // Placeholder ID
      ),
    );
  }

  static Widget buildPagination() {
    return Container(
      padding: const EdgeInsets.all(24),
      margin: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          const Text(
            '1 - 10 of 13 Pages',
            style: TextStyle(color: Color(0xFF6B7280), fontSize: 14),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildPaginationButton(Icons.chevron_left),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      '1',
                      style: TextStyle(color: Colors.white, fontSize: 14),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      '2',
                      style: TextStyle(color: Color(0xFF6B7280), fontSize: 14),
                    ),
                  ),
                ],
              ),
              _buildPaginationButton(Icons.chevron_right),
            ],
          ),
        ],
      ),
    );
  }

  static Widget _buildPaginationButton(IconData icon) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE5E7EB)),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Center(
        child: Icon(icon, size: 16, color: const Color(0xFF6B7280)),
      ),
    );
  }

  static Color _getStatusColor(String status) {
    switch (status) {
      case 'Completed':
        return const Color(0xFFF0FDF4); // Green background
      case 'Shipping':
        return const Color(0xFFEFF6FF); // Blue background
      case 'Pending':
      default:
        return const Color(0xFFFEF3C7); // Yellow background
    }
  }

  static Color _getStatusTextColor(String status) {
    switch (status) {
      case 'Completed':
        return const Color(0xFF16A34A); // Green text
      case 'Shipping':
        return const Color(0xFF2563EB); // Blue text
      case 'Pending':
      default:
        return const Color(0xFFD97706); // Yellow/amber text
    }
  }
}
