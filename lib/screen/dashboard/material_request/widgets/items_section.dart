import 'package:flutter/material.dart';
import 'item_row.dart';

class MaterialRequestItemsSection extends StatelessWidget {
  final List<Map<String, dynamic>> items;
  final bool isMobile;
  final Function(int) onRemoveItem;
  final VoidCallback onAddItem;
  final List<String> itemCodes;
  final List<String> itemNames;
  final List<String> units;

  const MaterialRequestItemsSection({
    super.key,
    required this.items,
    required this.isMobile,
    required this.onRemoveItem,
    required this.onAddItem,
    required this.itemCodes,
    required this.itemNames,
    required this.units,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Items',
              style: TextStyle(
                fontSize: isMobile ? 16 : 18,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF111827),
              ),
            ),
            ElevatedButton.icon(
              onPressed: onAddItem,
              icon: const Icon(Icons.add, size: 20),
              label: const Text('Add Item'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE91E63),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
                elevation: 0,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (isMobile) ...[
          ...items.asMap().entries.map((entry) {
            int index = entry.key;
            Map<String, dynamic> item = entry.value;
            return MaterialRequestItemRow(
              item: item,
              index: index,
              totalItems: items.length,
              onRemoveItem: onRemoveItem,
              itemCodes: itemCodes,
              itemNames: itemNames,
              units: units,
              isMobile: isMobile,
            );
          }),
        ] else ...[
          // Desktop table header
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              border: Border.all(color: const Color(0xFFE5E7EB)),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(8),
                topRight: Radius.circular(8),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Text(
                    'Item Code',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: const Color(0xFF374151),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Item Name',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: const Color(0xFF374151),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 1,
                  child: Text(
                    'Qty',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: const Color(0xFF374151),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 1,
                  child: Text(
                    'UoM',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: const Color(0xFF374151),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Notes',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: const Color(0xFF374151),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const SizedBox(width: 36), // Space for remove button
              ],
            ),
          ),
          // Desktop table rows
          ...items.asMap().entries.map((entry) {
            int index = entry.key;
            Map<String, dynamic> item = entry.value;
            return MaterialRequestItemRow(
              item: item,
              index: index,
              totalItems: items.length,
              onRemoveItem: onRemoveItem,
              itemCodes: itemCodes,
              itemNames: itemNames,
              units: units,
              isMobile: isMobile,
            );
          }),
        ],
      ],
    );
  }
}
