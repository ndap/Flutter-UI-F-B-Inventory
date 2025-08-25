import 'package:flutter/material.dart';

class ItemDetailDialog extends StatelessWidget {
  final Map<String, dynamic> item;
  final bool isMobile;

  const ItemDetailDialog({
    super.key,
    required this.item,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.all(isMobile ? 16 : 40),
      child: Container(
        width: isMobile ? double.infinity : 800,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.9,
          maxWidth: isMobile ? double.infinity : 800,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(isMobile ? 16 : 20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildDetailHeader(context),
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(isMobile ? 20 : 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildDetailInfoSection(),
                    const SizedBox(height: 24),
                    if ((item['details'] as List?)?.isNotEmpty == true) ...[
                      _buildDetailItemsSection(),
                    ],
                  ],
                ),
              ),
            ),
            _buildDetailActionButtons(context),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailHeader(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 20 : 32),
      decoration: BoxDecoration(
        color: const Color(0xFFE91E63),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(isMobile ? 16 : 20),
          topRight: Radius.circular(isMobile ? 16 : 20),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _getItemIcon(item['type']),
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${item['type']} Details',
                  style: TextStyle(
                    fontSize: isMobile ? 18 : 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'ID: ${item['id'] ?? 'N/A'}',
                  style: TextStyle(
                    fontSize: isMobile ? 14 : 16,
                    color: Colors.white.withOpacity(0.9),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(
              Icons.close_rounded,
              color: Colors.white,
              size: 24,
            ),
            style: IconButton.styleFrom(
              backgroundColor: Colors.white.withOpacity(0.2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailInfoSection() {
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFE91E63).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.info_outline,
                  color: Color(0xFFE91E63),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Information',
                style: TextStyle(
                  fontSize: isMobile ? 16 : 18,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1E293B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (isMobile)
            Column(
              children: [
                _buildEnhancedDetailRow('Date', item['date'] ?? 'N/A'),
                _buildEnhancedDetailRow('Amount', item['amount'] ?? 'N/A'),
                _buildEnhancedDetailRow('Type', item['type'] ?? 'N/A'),
                if (item['expenseType'] != null)
                  _buildEnhancedDetailRow('Expense Type', item['expenseType']),
                if (item['supplier'] != null)
                  _buildEnhancedDetailRow(
                    _getSupplierHeaderTitle(),
                    item['supplier'],
                  ),
                _buildEnhancedDetailRow(
                  'Status',
                  '',
                  isStatus: true,
                  status: item['status'] ?? 'Unknown',
                ),
                if (item['notes'] != null &&
                    item['notes'].toString().isNotEmpty)
                  _buildEnhancedDetailRow('Notes', item['notes']),
              ],
            )
          else
            Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _buildEnhancedDetailRow(
                        'Date',
                        item['date'] ?? 'N/A',
                      ),
                    ),
                    const SizedBox(width: 24),
                    Expanded(
                      child: _buildEnhancedDetailRow(
                        'Amount',
                        item['amount'] ?? 'N/A',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildEnhancedDetailRow(
                        'Type',
                        item['type'] ?? 'N/A',
                      ),
                    ),
                    const SizedBox(width: 24),
                    Expanded(
                      child: _buildEnhancedDetailRow(
                        'Expense Type',
                        item['expenseType'] ?? 'N/A',
                      ),
                    ),
                  ],
                ),
                if (item['supplier'] != null) ...[
                  const SizedBox(height: 16),
                  _buildEnhancedDetailRow(
                    _getSupplierHeaderTitle(),
                    item['supplier'],
                  ),
                ],
                const SizedBox(height: 16),
                _buildEnhancedDetailRow(
                  'Status',
                  '',
                  isStatus: true,
                  status: item['status'] ?? 'Unknown',
                ),
                if (item['notes'] != null &&
                    item['notes'].toString().isNotEmpty) ...[
                  const SizedBox(height: 16),
                  _buildEnhancedDetailRow('Notes', item['notes']),
                ],
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildDetailItemsSection() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(isMobile ? 16 : 20),
            decoration: const BoxDecoration(
              color: Color(0xFFF8FAFC),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE91E63).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.inventory_2_outlined,
                    color: Color(0xFFE91E63),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Items (${(item['details'] as List).length})',
                  style: TextStyle(
                    fontSize: isMobile ? 16 : 18,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1E293B),
                  ),
                ),
              ],
            ),
          ),
          ...(item['details'] as List).take(3).toList().asMap().entries.map((
            entry,
          ) {
            int index = entry.key;
            var itemDetail = entry.value;
            return _buildEnhancedItemCardForDetail(itemDetail, index);
          }),
        ],
      ),
    );
  }

  Widget _buildDetailActionButtons(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 20 : 32),
      decoration: const BoxDecoration(
        color: Color(0xFFF8FAFC),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
        border: Border(top: BorderSide(color: Color(0xFFE2E8F0), width: 1)),
      ),
      child: SizedBox(
        width: double.infinity,
        child: OutlinedButton(
          onPressed: () => Navigator.of(context).pop(),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF64748B),
            side: const BorderSide(color: Color(0xFFE2E8F0), width: 1),
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: const Text(
            'Tutup',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }

  // Enhanced detail row widget
  Widget _buildEnhancedDetailRow(
    String label,
    String value, {
    bool isStatus = false,
    String? status,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Color(0xFF64748B),
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          if (isStatus && status != null)
            _buildStatusBadge(status)
          else
            Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1E293B),
              ),
            ),
        ],
      ),
    );
  }

  // Get icon based on item type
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

  // Build status badge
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

  // Build enhanced item card for detail view
  Widget _buildEnhancedItemCardForDetail(
    Map<String, dynamic> itemDetail,
    int index,
  ) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color:
                index ==
                    2 // Only show border if not last item (we show max 3 items)
                ? Colors.transparent
                : const Color(0xFFE2E8F0),
            width: 1,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  itemDetail['item_name'] ?? itemDetail['name'] ?? 'Item',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE91E63),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  itemDetail['unit'] ?? '-',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          if (itemDetail['description'] != null &&
              itemDetail['description'].toString().isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              itemDetail['description'],
              style: const TextStyle(color: Color(0xFF64748B), fontSize: 14),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Qty: ${itemDetail['quantity'] ?? 1}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF10B981),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF3B82F6).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _formatCurrency(
                    itemDetail['item_price'] ?? itemDetail['price'] ?? 0,
                  ),
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF3B82F6),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _getSupplierHeaderTitle() {
    switch (item['type']?.toLowerCase()) {
      case 'transfer out':
        return 'Destination';
      default:
        return 'Supplier';
    }
  }

  String _formatCurrency(double amount) {
    return 'Rp ${amount.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (match) => '${match[1]},')}';
  }
}
