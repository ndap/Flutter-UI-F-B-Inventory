import 'package:flutter/material.dart';
import '../../../config/theme_config.dart';

class DesktopItemList extends StatefulWidget {
  final List<Map<String, dynamic>> directPurchases;
  final bool isLoading;
  final Function(Map<String, dynamic>) onShowItemDetails;
  final VoidCallback onRefresh;

  const DesktopItemList({
    super.key,
    required this.directPurchases,
    required this.isLoading,
    required this.onShowItemDetails,
    required this.onRefresh,
  });

  @override
  State<DesktopItemList> createState() => _DesktopItemListState();
}

class _DesktopItemListState extends State<DesktopItemList> {
  String _selectedDesktopTab = 'Direct Purchase';

  @override
  Widget build(BuildContext context) {
    return _buildDesktopItemList();
  }

  Widget _buildDesktopItemList() {
    List<Map<String, dynamic>> currentItems = _getCurrentItems();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTabularOpenItemList(currentItems),
          if (currentItems.isNotEmpty) _buildFooter(currentItems),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _getCurrentItems() {
    switch (_selectedDesktopTab) {
      case 'Direct Purchase':
        return widget.directPurchases
            .map(
              (dp) => {
                'id': dp['id'] ?? 'N/A',
                'date': dp['date'] ?? 'N/A',
                'supplier': dp['supplier'] ?? 'N/A',
                'amount': dp['amount'] ?? 'N/A',
                'status': dp['status'] ?? 'Unknown',
                'type': 'Direct Purchase',
                'icon': Icons.local_mall_outlined,
                'color': const Color(0xFF8B5CF6),
                'notes': dp['notes'],
                'expenseType': dp['expenseType'],
                'details': dp['details'] ?? [],
                'createdBy': dp['createdBy'],
                'isInterface': dp['isInterface'],
              },
            )
            .toList();
      case 'Purchase Order':
        return _getSamplePOData();
      case 'Transfer Out':
        return _getSampleTransferOutData();
      default:
        return [];
    }
  }

  Widget _buildTabularOpenItemList(List<Map<String, dynamic>> items) {
    if (widget.isLoading && _selectedDesktopTab == 'Direct Purchase') {
      return SizedBox(
        height: 500,
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: AppTheme.primaryColor),
              SizedBox(height: 16),
              Text(
                'Loading items...',
                style: TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTableHeader(),
          _buildTabButtons(),
          const SizedBox(height: 16),
          _buildTableHeaderRow(),
          _buildTableRows(items),
          _buildPaginationFooter(),
        ],
      ),
    );
  }

  Widget _buildTableHeader() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Open Item List',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1F2937),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabButtons() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          _buildFunctionalTabButton('Direct Purchase'),
          const SizedBox(width: 4),
          _buildFunctionalTabButton('Purchase Order'),
          const SizedBox(width: 4),
          _buildFunctionalTabButton('Transfer Out'),
        ],
      ),
    );
  }

  Widget _buildFunctionalTabButton(String title) {
    final isActive = _selectedDesktopTab == title;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedDesktopTab = title;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          decoration: BoxDecoration(
            color: isActive ? AppTheme.primaryColor : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: AppTheme.primaryColor.withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                _getTabIcon(title),
                size: 18,
                color: isActive ? Colors.white : const Color(0xFF64748B),
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 15,
                  color: isActive ? Colors.white : const Color(0xFF64748B),
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getTabIcon(String title) {
    switch (title) {
      case 'Direct Purchase':
        return Icons.receipt_long_outlined;
      case 'Purchase Order':
        return Icons.shopping_cart_outlined;
      case 'Transfer Out':
        return Icons.swap_horiz_outlined;
      default:
        return Icons.list_alt_outlined;
    }
  }

  Widget _buildTableHeaderRow() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: const BoxDecoration(
        color: Color(0xFFF9FAFB),
        border: Border(
          top: BorderSide(color: Color(0xFFE5E7EB), width: 1),
          bottom: BorderSide(color: Color(0xFFE5E7EB), width: 1),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              _getTableHeaderTitle(),
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: Color(0xFF374151),
              ),
            ),
          ),
          const Expanded(
            flex: 2,
            child: Text(
              'Date',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: Color(0xFF374151),
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              _getSupplierHeaderTitle(),
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: Color(0xFF374151),
              ),
            ),
          ),
          const Expanded(
            flex: 2,
            child: Center(
              child: Text(
                'Status',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: Color(0xFF374151),
                ),
              ),
            ),
          ),
          const Expanded(
            flex: 2,
            child: Center(
              child: Text(
                'Action',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: Color(0xFF374151),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableRows(List<Map<String, dynamic>> items) {
    return Container(
      constraints: const BoxConstraints(maxHeight: 600),
      child: ListView.builder(
        shrinkWrap: true,
        itemCount: items.take(10).length,
        itemBuilder: (context, index) {
          final item = items[index];
          final isLastItem = index == items.take(10).length - 1;

          return _buildMainRow(item, isLastItem);
        },
      ),
    );
  }

  Widget _buildMainRow(Map<String, dynamic> item, bool isLastItem) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(
            color: isLastItem ? Colors.transparent : const Color(0xFFE5E7EB),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              item['id'] as String? ?? 'N/A',
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF374151),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              item['date'] as String? ?? 'N/A',
              style: const TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              item['supplier'] as String? ?? 'N/A',
              style: const TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Expanded(
            flex: 2,
            child: Center(
              child: _buildStatusChip(item['status'] as String? ?? 'Unknown'),
            ),
          ),
          Expanded(flex: 2, child: Center(child: _buildActionButton(item))),
        ],
      ),
    );
  }

  Widget _buildFooter(List<Map<String, dynamic>> currentItems) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Color(0xFFFAFAFA),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(12),
          bottomRight: Radius.circular(12),
        ),
        border: Border(top: BorderSide(color: Color(0xFFE5E7EB))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Showing ${currentItems.take(10).length} of ${currentItems.length} items',
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF6B7280),
              fontWeight: FontWeight.w500,
            ),
          ),
          if (currentItems.length > 10)
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                foregroundColor: AppTheme.primaryColor,
                backgroundColor: Colors.white,
                elevation: 0,
                side: BorderSide(color: AppTheme.primaryColor),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 8,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              child: const Text(
                'View All Items',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPaginationFooter() {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '1 - 10 of 13 Pages',
            style: TextStyle(fontSize: 14, color: Colors.grey[600]),
          ),
          Row(
            children: [
              const Text(
                'Page on',
                style: TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFFD1D5DB)),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  '1',
                  style: TextStyle(fontSize: 14, color: Color(0xFF374151)),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.chevron_left, size: 20),
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xFFF9FAFB),
                  foregroundColor: const Color(0xFF6B7280),
                  padding: const EdgeInsets.all(8),
                  minimumSize: const Size(32, 32),
                ),
              ),
              const SizedBox(width: 4),
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.chevron_right, size: 20),
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xFFF9FAFB),
                  foregroundColor: const Color(0xFF6B7280),
                  padding: const EdgeInsets.all(8),
                  minimumSize: const Size(32, 32),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _getTableHeaderTitle() {
    switch (_selectedDesktopTab) {
      case 'Direct Purchase':
        return 'DP Number';
      case 'Purchase Order':
        return 'PO Number';
      case 'Transfer Out':
        return 'TO Number';
      default:
        return 'Number';
    }
  }

  String _getSupplierHeaderTitle() {
    switch (_selectedDesktopTab) {
      case 'Transfer Out':
        return 'Destination';
      default:
        return 'Supplier';
    }
  }

  Widget _buildStatusChip(String status) {
    Color statusColor;
    Color statusBgColor;
    IconData statusIcon;

    switch (status.toLowerCase()) {
      case 'approved':
        statusColor = const Color(0xFF16A34A);
        statusBgColor = const Color(0xFFF0FDF4);
        statusIcon = Icons.check_circle_outline;
        break;
      case 'rejected':
        statusColor = const Color(0xFFDC2626);
        statusBgColor = const Color(0xFFFEF2F2);
        statusIcon = Icons.cancel;
        break;
      case 'pending':
        statusColor = const Color(0xFFD97706);
        statusBgColor = const Color(0xFFFEF3C7);
        statusIcon = Icons.schedule_outlined;
        break;
      case 'in transit':
        statusColor = const Color(0xFF3B82F6);
        statusBgColor = const Color(0xFFEFF6FF);
        statusIcon = Icons.local_shipping_outlined;
        break;
      case 'draft':
        statusColor = const Color(0xFF6B7280);
        statusBgColor = const Color(0xFFF3F4F6);
        statusIcon = Icons.edit_outlined;
        break;
      default:
        statusColor = const Color(0xFF6B7280);
        statusBgColor = const Color(0xFFF3F4F6);
        statusIcon = Icons.help_outline;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: statusBgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: statusColor.withOpacity(0.2), width: 1),
        boxShadow: [
          BoxShadow(
            color: statusColor.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(statusIcon, size: 14, color: statusColor),
          const SizedBox(width: 6),
          Text(
            status[0].toUpperCase() + status.substring(1),
            style: TextStyle(
              fontSize: 12,
              color: statusColor,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  IconData _getItemIcon(String? type) {
    switch (type?.toLowerCase()) {
      case 'direct purchase':
        return Icons.receipt_long;
      case 'grpo':
        return Icons.inventory;
      case 'material request':
        return Icons.shopping_cart;
      case 'stock opname':
        return Icons.assessment;
      case 'transfer':
        return Icons.swap_horiz;
      case 'waste':
        return Icons.delete_outline;
      default:
        return Icons.description;
    }
  }

  Widget _buildStatusBadge(String status) {
    Color backgroundColor;
    Color textColor;
    IconData icon;

    switch (status.toLowerCase()) {
      case 'pending':
      case 'draft':
        backgroundColor = const Color(0xFFFEF3C7);
        textColor = const Color(0xFFD97706);
        icon = Icons.schedule_outlined;
        break;
      case 'approved':
        backgroundColor = const Color(0xFFF0FDF4);
        textColor = const Color(0xFF16A34A);
        icon = Icons.check_circle_outline;
        break;
      case 'rejected':
        backgroundColor = const Color(0xFFFEF2F2);
        textColor = const Color(0xFFDC2626);
        icon = Icons.cancel_outlined;
        break;
      default:
        backgroundColor = const Color(0xFFF1F5F9);
        textColor = const Color(0xFF64748B);
        icon = Icons.help_outline;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: textColor, size: 16),
          const SizedBox(width: 6),
          Text(
            status[0].toUpperCase() + status.substring(1),
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(Map<String, dynamic> item) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: () => widget.onShowItemDetails(item),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.primaryColor,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.visibility_outlined,
              size: 16,
              color: Colors.white,
            ),
            const SizedBox(width: 6),
            const Text(
              'Detail',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Map<String, dynamic>> _getSamplePOData() {
    return [
      {
        'id': 'PO-2024-001',
        'date': '2024-03-16',
        'supplier': 'PT. Karya Anugerah',
        'amount': 'Rp 8,500,000',
        'status': 'Pending',
        'type': 'Purchase Order',
        'notes': 'Urgent order for office supplies',
        'expenseType': 'Operational',
        'items': [],
      },
      {
        'id': 'PO-2024-002',
        'date': '2024-03-15',
        'supplier': 'CV. Maju Bersama',
        'amount': 'Rp 12,000,000',
        'status': 'Approved',
        'type': 'Purchase Order',
        'notes': 'Regular monthly procurement',
        'expenseType': 'Maintenance',
        'items': [],
      },
    ];
  }

  List<Map<String, dynamic>> _getSampleTransferOutData() {
    return [
      {
        'id': 'TO-2024-001',
        'date': '2024-03-16',
        'supplier': 'HAUS Surabaya',
        'amount': 'Rp 4,200,000',
        'status': 'Pending',
        'type': 'Transfer Out',
        'notes': 'Monthly stock redistribution',
        'expenseType': 'Inventory',
        'items': [],
      },
      {
        'id': 'TO-2024-002',
        'date': '2024-03-15',
        'supplier': 'HAUS Bandung',
        'amount': 'Rp 7,800,000',
        'status': 'Approved',
        'type': 'Transfer Out',
        'notes': 'Emergency stock transfer',
        'expenseType': 'Operational',
        'items': [],
      },
    ];
  }
}
