import 'package:flutter/material.dart';

class GRPOItemFormRow extends StatelessWidget {
  final int index;
  final Map<String, dynamic> item;
  final List<String> unitOptions;
  final List<String> qtyOptions;
  final VoidCallback? onDelete;
  final bool showDeleteButton;
  final Function(String?) onUnitChanged;
  final Function(String?) onQtyChanged;
  final Function(String) onItemCodeChanged;
  final Function(String) onItemNameChanged;

  const GRPOItemFormRow({
    super.key,
    required this.index,
    required this.item,
    required this.unitOptions,
    required this.qtyOptions,
    this.onDelete,
    this.showDeleteButton = true,
    required this.onUnitChanged,
    required this.onQtyChanged,
    required this.onItemCodeChanged,
    required this.onItemNameChanged,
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
            child: TextFormField(
              initialValue: item['itemCode'] ?? '',
              decoration: InputDecoration(
                hintText: 'Item Code',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 8,
                ),
              ),
              onChanged: onItemCodeChanged,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: TextFormField(
              initialValue: item['itemName'] ?? '',
              decoration: InputDecoration(
                hintText: 'Item Name',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 8,
                ),
              ),
              onChanged: onItemNameChanged,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 1,
            child: DropdownButtonFormField<String>(
              value: item['qty'] ?? '10',
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 8,
                ),
              ),
              items: qtyOptions.map((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
              onChanged: onQtyChanged,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 1,
            child: DropdownButtonFormField<String>(
              value: item['unit'] ?? 'PCS',
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 8,
                ),
              ),
              items: unitOptions.map((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
              onChanged: onUnitChanged,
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
            const SizedBox(width: 48),
        ],
      ),
    );
  }
}

// Widget untuk header table GRPO items
class GRPOItemFormHeader extends StatelessWidget {
  const GRPOItemFormHeader({super.key});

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
            flex: 3,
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
            child: Text('Unit', style: TextStyle(fontWeight: FontWeight.w600)),
          ),
          SizedBox(width: 48),
        ],
      ),
    );
  }
}

// Widget untuk section GRPO items dengan title dan add button
class GRPOItemFormSection extends StatelessWidget {
  final String title;
  final VoidCallback onAddItem;
  final List<Widget> children;

  const GRPOItemFormSection({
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
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 16),
        ...children,
        const SizedBox(height: 16),
        TextButton.icon(
          onPressed: onAddItem,
          icon: const Icon(Icons.add, color: Color(0xFF6B7280)),
          label: const Text(
            'Add Item',
            style: TextStyle(color: Color(0xFF6B7280)),
          ),
        ),
      ],
    );
  }
}
