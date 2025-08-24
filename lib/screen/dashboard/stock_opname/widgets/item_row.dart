import 'package:flutter/material.dart';
import 'form_fields.dart';

class StockOpnameItemRow extends StatelessWidget {
  final Map<String, dynamic> item;
  final int index;
  final int totalItems;
  final Function(int) onRemoveItem;
  final List<String> itemCodes;
  final List<String> itemNames;
  final List<String> units;
  final bool isMobile;

  const StockOpnameItemRow({
    super.key,
    required this.item,
    required this.index,
    required this.totalItems,
    required this.onRemoveItem,
    required this.itemCodes,
    required this.itemNames,
    required this.units,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    if (isMobile) {
      return _buildMobileItemRow();
    } else {
      return _buildDesktopItemRow();
    }
  }

  Widget _buildMobileItemRow() {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE5E7EB)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: StockOpnameDropdownField(
                  label: 'Item Code',
                  value: item['itemCode'],
                  options: itemCodes,
                  onChanged: (value) => item['itemCode'] = value,
                ),
              ),
              const SizedBox(width: 12),
              if (totalItems > 1)
                IconButton(
                  onPressed: () => onRemoveItem(index),
                  icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.red.withAlpha(25),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                    padding: const EdgeInsets.all(8),
                    minimumSize: const Size(36, 36),
                  ),
                  tooltip: 'Remove item',
                ),
            ],
          ),
          const SizedBox(height: 12),
          StockOpnameDropdownField(
            label: 'Item Name',
            value: item['itemName'],
            options: itemNames,
            onChanged: (value) => item['itemName'] = value,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: StockOpnameFormField(
                  label: 'Qty',
                  controller: item['qtyController'],
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StockOpnameDropdownField(
                  label: 'UoM',
                  value: item['uom'],
                  options: units,
                  onChanged: (value) => item['uom'] = value,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopItemRow() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE5E7EB)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: StockOpnameDropdownField(
              label: 'Item Code',
              value: item['itemCode'],
              options: itemCodes,
              onChanged: (value) => item['itemCode'] = value,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: StockOpnameDropdownField(
              label: 'Item Name',
              value: item['itemName'],
              options: itemNames,
              onChanged: (value) => item['itemName'] = value,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 1,
            child: StockOpnameFormField(
              label: 'Qty',
              controller: item['qtyController'],
              keyboardType: TextInputType.number,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 1,
            child: StockOpnameDropdownField(
              label: 'UoM',
              value: item['uom'],
              options: units,
              onChanged: (value) => item['uom'] = value,
            ),
          ),
          const SizedBox(width: 8),
          if (totalItems > 1)
            IconButton(
              onPressed: () => onRemoveItem(index),
              icon: const Icon(Icons.delete, color: Colors.red, size: 20),
              style: IconButton.styleFrom(
                backgroundColor: Colors.red.withAlpha(25),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
                padding: const EdgeInsets.all(8),
                minimumSize: const Size(36, 36),
              ),
              tooltip: 'Remove item',
            ),
        ],
      ),
    );
  }
}
