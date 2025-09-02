import 'package:flutter/material.dart';

class MaterialRequestItemFormRow extends StatelessWidget {
  final int index;
  final Map<String, dynamic> item;
  final List<String> itemCodes;
  final List<String> itemNames;
  final List<String> units;
  final VoidCallback? onDelete;
  final bool showDeleteButton;
  final Function(String?) onItemCodeChanged;
  final Function(String?) onItemNameChanged;
  final Function(String) onQtyChanged;
  final Function(String?) onUomChanged;
  final Function(String) onNotesChanged;

  const MaterialRequestItemFormRow({
    super.key,
    required this.index,
    required this.item,
    required this.itemCodes,
    required this.itemNames,
    required this.units,
    this.onDelete,
    this.showDeleteButton = true,
    required this.onItemCodeChanged,
    required this.onItemNameChanged,
    required this.onQtyChanged,
    required this.onUomChanged,
    required this.onNotesChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE5E7EB)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: DropdownButtonFormField<String>(
              value: item['itemCode'] ?? '',
              decoration: InputDecoration(
                hintText: 'Select Item Code',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 8,
                ),
              ),
              items: itemCodes.map((String code) {
                return DropdownMenuItem<String>(value: code, child: Text(code));
              }).toList(),
              onChanged: onItemCodeChanged,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: DropdownButtonFormField<String>(
              value: item['itemName'] ?? '',
              decoration: InputDecoration(
                hintText: 'Select Item Name',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 8,
                ),
              ),
              items: itemNames.map((String name) {
                return DropdownMenuItem<String>(value: name, child: Text(name));
              }).toList(),
              onChanged: onItemNameChanged,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 1,
            child: TextFormField(
              initialValue: item['qtyController'] is TextEditingController
                  ? item['qtyController'].text
                  : item['qty'] ?? '',
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: '0',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 8,
                ),
              ),
              onChanged: onQtyChanged,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 1,
            child: DropdownButtonFormField<String>(
              value: item['uom'] ?? '',
              decoration: InputDecoration(
                hintText: 'Select Unit',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 8,
                ),
              ),
              items: units.map((String unit) {
                return DropdownMenuItem<String>(value: unit, child: Text(unit));
              }).toList(),
              onChanged: onUomChanged,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: TextFormField(
              initialValue: item['notesController'] is TextEditingController
                  ? item['notesController'].text
                  : item['notes'] ?? '',
              decoration: InputDecoration(
                hintText: 'Optional notes',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 8,
                ),
              ),
              maxLines: 1,
              onChanged: onNotesChanged,
            ),
          ),
          const SizedBox(width: 12),
          if (showDeleteButton && onDelete != null)
            IconButton(
              onPressed: onDelete,
              icon: const Icon(Icons.delete, color: Colors.red, size: 20),
              style: IconButton.styleFrom(
                backgroundColor: Colors.red[50],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            )
          else
            const SizedBox(width: 36),
        ],
      ),
    );
  }
}

// Widget untuk header table Material Request items
class MaterialRequestItemFormHeader extends StatelessWidget {
  const MaterialRequestItemFormHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: const Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              'Item Code',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              'Item Name',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            flex: 1,
            child: Text('Qty', style: TextStyle(fontWeight: FontWeight.w600)),
          ),
          Expanded(
            flex: 1,
            child: Text('UoM', style: TextStyle(fontWeight: FontWeight.w600)),
          ),
          Expanded(
            flex: 2,
            child: Text('Notes', style: TextStyle(fontWeight: FontWeight.w600)),
          ),
          SizedBox(width: 36),
        ],
      ),
    );
  }
}

// Widget untuk section Material Request items dengan title dan add button
class MaterialRequestItemFormSection extends StatelessWidget {
  final String title;
  final VoidCallback onAddItem;
  final List<Widget> children;

  const MaterialRequestItemFormSection({
    super.key,
    required this.title,
    required this.onAddItem,
    required this.children,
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
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Color(0xFF111827),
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
        ...children,
      ],
    );
  }
}
