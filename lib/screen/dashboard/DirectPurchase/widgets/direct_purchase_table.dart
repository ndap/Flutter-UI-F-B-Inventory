import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../models/direct_purchase.dart';
import 'status_badge.dart';

class DirectPurchaseTable extends StatelessWidget {
  final List<DirectPurchase> purchases;
  final bool isMobile;
  final bool isTablet;
  final Function(DirectPurchase)? onItemTap;

  const DirectPurchaseTable({
    super.key,
    required this.purchases,
    this.isMobile = false,
    this.isTablet = false,
    this.onItemTap,
  });

  @override
  Widget build(BuildContext context) {
    if (purchases.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox_outlined, size: 64, color: Color(0xFFE5E7EB)),
            SizedBox(height: 16),
            Text(
              'No purchases found',
              style: TextStyle(
                fontSize: 16,
                color: Color(0xFF6B7280),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    if (isMobile) {
      return ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        itemCount: purchases.length,
        itemBuilder: (context, index) => _buildMobileRow(purchases[index]),
      );
    }

    return _buildDesktopTable();
  }

  Widget _buildDesktopTable() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SingleChildScrollView(
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFE5E7EB)),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [_buildTableHeader(), _buildTableRows()],
          ),
        ),
      ),
    );
  }

  Widget _buildTableHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: Color(0xFFF8F9FA),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(8),
          topRight: Radius.circular(8),
        ),
      ),
      child: Row(
        children: [
          _buildHeaderCell('Purchase ID', flex: 2),
          _buildHeaderCell('Date', flex: 2),
          _buildHeaderCell('Supplier', flex: 2),
          _buildHeaderCell('Items', flex: 1),
          _buildHeaderCell('Total', flex: 2),
          _buildHeaderCell('Status', flex: 2),
          _buildHeaderCell('Action', flex: 1),
        ],
      ),
    );
  }

  Widget _buildTableRows() {
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: isTablet ? 400 : 500),
      child: ListView.builder(
        shrinkWrap: true,
        itemCount: purchases.length,
        itemBuilder: (context, index) {
          DirectPurchase purchase = purchases[index];
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: index == purchases.length - 1
                      ? Colors.transparent
                      : const Color(0xFFE5E7EB),
                  width: 1,
                ),
              ),
            ),
            child: Row(
              children: [
                _buildDataCell(purchase.directPurchaseId ?? 'N/A', flex: 2),
                _buildDataCell(
                  DateFormat(
                    'dd/MM/yyyy',
                  ).format(DateTime.parse(purchase.purchaseDate)),
                  flex: 2,
                ),
                _buildDataCell(purchase.purchaseStoreName, flex: 2),
                _buildDataCell(purchase.details.length.toString(), flex: 1),
                _buildDataCell(purchase.getFormattedTotalAmount(), flex: 2),
                _buildStatusCell(purchase.status, flex: 2),
                _buildActionCell(purchase, flex: 1),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeaderCell(String text, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 12,
          color: Color(0xFF374151),
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget _buildDataCell(String text, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget _buildStatusCell(String status, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: CompactStatusBadge(status: status),
    );
  }

  Widget _buildActionCell(DirectPurchase purchase, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: ElevatedButton(
        onPressed: () => onItemTap?.call(purchase),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFE91E63),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          elevation: 0,
        ),
        child: const Text('Detail'),
      ),
    );
  }

  Widget _buildMobileRow(DirectPurchase purchase) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with number and status
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 8,
              runSpacing: 8,
              children: [
                Text(
                  purchase.directPurchaseId ?? 'N/A',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Color(0xFF374151),
                  ),
                ),
                CompactStatusBadge(status: purchase.status),
              ],
            ),
            const SizedBox(height: 12),

            // Details
            _buildInfoRow('Supplier', purchase.purchaseStoreName),
            _buildInfoRow(
              'Date',
              DateFormat(
                'dd/MM/yyyy',
              ).format(DateTime.parse(purchase.purchaseDate)),
            ),
            _buildInfoRow('Quantity', '${purchase.details.length} items'),
            _buildInfoRow('Total', purchase.getFormattedTotalAmount()),

            const SizedBox(height: 16),

            // Action button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => onItemTap?.call(purchase),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE91E63),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 0,
                ),
                child: const Text('Detail'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF374151),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class TableHeader extends StatelessWidget {
  final String text;
  final int flex;
  final TextAlign textAlign;

  const TableHeader({
    super.key,
    required this.text,
    this.flex = 1,
    this.textAlign = TextAlign.left,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 12,
          color: Color(0xFF374151),
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: textAlign,
      ),
    );
  }
}

class TableCell extends StatelessWidget {
  final String text;
  final int flex;
  final TextAlign textAlign;
  final Color? textColor;

  const TableCell({
    super.key,
    required this.text,
    this.flex = 1,
    this.textAlign = TextAlign.left,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          color: textColor ?? const Color(0xFF6B7280),
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: textAlign,
      ),
    );
  }
}

class TableRow extends StatelessWidget {
  final List<Widget> children;
  final EdgeInsetsGeometry? padding;
  final bool isLast;

  const TableRow({
    super.key,
    required this.children,
    this.padding,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          padding ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: isLast ? Colors.transparent : const Color(0xFFE2E8F0),
            width: 1,
          ),
        ),
      ),
      child: Row(children: children),
    );
  }
}
