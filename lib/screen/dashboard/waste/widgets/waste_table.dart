import 'package:flutter/material.dart';
import 'waste_card.dart';
import 'table_components.dart';
import 'empty_state.dart';

class WasteTable extends StatelessWidget {
  final List<Map<String, dynamic>> wasteItems;
  final bool isMobile;
  final bool isTablet;
  final Function(int)? onDetailPressed;

  const WasteTable({
    super.key,
    required this.wasteItems,
    required this.isMobile,
    required this.isTablet,
    this.onDetailPressed,
  });

  @override
  Widget build(BuildContext context) {
    if (wasteItems.isEmpty) {
      return WasteGenericEmptyState(
        message: 'No waste items found',
        icon: Icons.inbox_outlined,
        isMobile: isMobile,
      );
    }

    if (isMobile || isTablet) {
      return ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        itemCount: wasteItems.length,
        itemBuilder: (context, index) => WasteCard(
          waste: wasteItems[index],
          onTap: () {
            if (onDetailPressed != null) {
              final docNum = wasteItems[index]['no'] as String;
              final idMatch = RegExp(r'WS-\d{4}-(\d+)').firstMatch(docNum);
              final id = idMatch != null ? int.parse(idMatch.group(1)!) : 1;
              onDetailPressed!(id);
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
                  WasteTableHeader(text: 'No. Doc', flex: 2),
                  WasteTableHeader(text: 'Date Picker', flex: 2),
                  WasteTableHeader(text: 'Outlet/Store', flex: 2),
                  WasteTableHeader(text: 'Qty', flex: 1),
                  WasteTableHeader(text: 'Status', flex: 2),
                  WasteTableHeader(text: 'Action', flex: 1),
                ],
              ),
            ),
            // Table Rows
            ...wasteItems.asMap().entries.map((entry) {
              int index = entry.key;
              Map<String, dynamic> waste = entry.value;
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: index == wasteItems.length - 1
                          ? Colors.transparent
                          : const Color(0xFFE5E7EB),
                      width: 1,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    WasteTableCell(text: waste['no'] ?? '', flex: 2),
                    WasteTableCell(text: waste['date'] ?? '', flex: 2),
                    WasteTableCell(text: waste['outlet'] ?? '', flex: 2),
                    WasteTableCell(text: waste['qty'] ?? '', flex: 1),
                    WasteStatusCell(status: waste['status'] ?? '', flex: 2),
                    WasteActionCell(
                      flex: 1,
                      onPressed: () {
                        if (onDetailPressed != null) {
                          final docNum = waste['no'] as String;
                          final idMatch = RegExp(
                            r'WS-\d{4}-(\d+)',
                          ).firstMatch(docNum);
                          final id = idMatch != null
                              ? int.parse(idMatch.group(1)!)
                              : 1;
                          onDetailPressed!(id);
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
}
