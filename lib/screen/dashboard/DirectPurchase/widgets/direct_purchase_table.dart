import 'package:flutter/material.dart';
import 'direct_purchase_card.dart';
import 'table_components.dart';
import 'empty_state.dart';

class DirectPurchaseTable extends StatelessWidget {
  final List<dynamic> purchaseItems;
  final bool isMobile;
  final bool isTablet;
  final Function(int)? onDetailPressed;

  const DirectPurchaseTable({
    super.key,
    required this.purchaseItems,
    required this.isMobile,
    required this.isTablet,
    this.onDetailPressed,
  });

  @override
  Widget build(BuildContext context) {
    if (purchaseItems.isEmpty) {
      return DirectPurchaseGenericEmptyState(
        message: 'No purchase items found',
        icon: Icons.inbox_outlined,
        isMobile: isMobile,
      );
    }

    if (isMobile || isTablet) {
      return ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        itemCount: purchaseItems.length,
        itemBuilder: (context, index) => DirectPurchaseCard(
          purchase: purchaseItems[index],
          onTap: () {
            if (onDetailPressed != null) {
              final purchaseId = purchaseItems[index].directPurchaseId ?? index;
              onDetailPressed!(purchaseId is int ? purchaseId : index);
            }
          },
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
                  DirectPurchaseTableHeader(text: 'Purchase ID', flex: 2),
                  DirectPurchaseTableHeader(text: 'Date', flex: 2),
                  DirectPurchaseTableHeader(text: 'Store Name', flex: 2),
                  DirectPurchaseTableHeader(text: 'Total', flex: 2),
                  DirectPurchaseTableHeader(text: 'Status', flex: 2),
                  DirectPurchaseTableHeader(text: 'Action', flex: 1),
                ],
              ),
            ),
            // Table Rows
            ...purchaseItems.asMap().entries.map((entry) {
              int index = entry.key;
              dynamic purchase = entry.value;
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: index == purchaseItems.length - 1
                          ? Colors.transparent
                          : const Color(0xFFE5E7EB),
                      width: 1,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    DirectPurchaseTableCell(
                      text: purchase.directPurchaseId ?? '',
                      flex: 2,
                    ),
                    DirectPurchaseTableCell(
                      text: _formatDate(purchase.purchaseDate),
                      flex: 2,
                    ),
                    DirectPurchaseTableCell(
                      text: purchase.purchaseStoreName ?? '',
                      flex: 2,
                    ),
                    DirectPurchaseTableCell(
                      text: _formatCurrency(purchase.totalDirPurch ?? '0'),
                      flex: 2,
                    ),
                    DirectPurchaseStatusCell(
                      status: purchase.status ?? '',
                      flex: 2,
                    ),
                    DirectPurchaseActionCell(
                      flex: 1,
                      onPressed: () {
                        if (onDetailPressed != null) {
                          final purchaseId = purchase.directPurchaseId ?? index;
                          onDetailPressed!(
                            purchaseId is int ? purchaseId : index,
                          );
                        }
                      },
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  String _formatDate(String? dateString) {
    if (dateString == null) return 'N/A';
    try {
      final date = DateTime.parse(dateString);
      return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
    } catch (e) {
      return 'Invalid Date';
    }
  }

  String _formatCurrency(String? amount) {
    if (amount == null) return 'Rp 0';
    try {
      final value = double.parse(amount);
      return 'Rp ${value.toStringAsFixed(0)}';
    } catch (e) {
      return 'Rp 0';
    }
  }
}
