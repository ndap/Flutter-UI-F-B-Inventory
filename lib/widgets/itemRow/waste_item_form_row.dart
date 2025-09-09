import 'package:flutter/material.dart';
import '../../services/masterDataService/item_service.dart';
import '../../services/masterDataService/uom_service.dart';
import '../../models/item.dart';
import 'direct_purchase_item_form_row.dart';
import '../../config/theme_config.dart';

class WasteItemFormRow extends StatelessWidget {
  final int index;
  final Map<String, dynamic> item;
  final VoidCallback? onDelete;
  final bool showDeleteButton;
  final Function(String?) onUnitChanged;
  final Function(String) onItemNameChanged;
  final Function(String) onDescriptionChanged;
  final Function(String) onQtyChanged;

  const WasteItemFormRow({
    super.key,
    required this.index,
    required this.item,
    this.onDelete,
    this.showDeleteButton = true,
    required this.onUnitChanged,
    required this.onItemNameChanged,
    required this.onDescriptionChanged,
    required this.onQtyChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Item ${index + 1}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF374151),
                ),
              ),
              if (showDeleteButton && onDelete != null)
                IconButton(
                  onPressed: onDelete,
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Color(0xFFEF4444),
                    size: 20,
                  ),
                  constraints: const BoxConstraints(),
                  padding: EdgeInsets.zero,
                ),
            ],
          ),
          const SizedBox(height: 12),
          // Desktop layout - horizontal
          Row(
            children: [
              Expanded(
                flex: 2,
                child: ItemDropdownField(
                  initialId: (item['itemId'] ?? '').toString(),
                  initialLabel: item['itemName']?.toString() ?? '',
                  onSelected: (ItemModel selected) {
                    item['itemId'] = selected.itemId;
                    item['itemName'] = selected.itemName;
                    item['uomId'] = selected.uomId;
                    Future(() async {
                      String? uomName = selected.uomName;
                      final selUomId =
                          selected.uomId ?? item['uomId']?.toString();
                      if ((uomName == null || uomName.isEmpty) &&
                          selUomId != null &&
                          selUomId.isNotEmpty) {
                        final res = await UomService.getUomById(selUomId);
                        if (res['success'] == true && res['data'] != null) {
                          try {
                            uomName = res['data'].uomName?.toString();
                          } catch (_) {}
                        }
                      }
                      final effectiveUom = uomName ?? item['uom'] ?? 'PCS';
                      item['uom'] = effectiveUom;
                      onUnitChanged(effectiveUom);
                    });
                    onItemNameChanged(selected.itemName);
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 3,
                child: TextFormField(
                  initialValue: item['description'] is TextEditingController
                      ? item['description'].text
                      : item['description'] ?? (item['notes'] ?? ''),
                  decoration: InputDecoration(
                    hintText: 'Enter description',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(
                        color: Color(0xFFE5E7EB),
                        width: 1,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(
                        color: Color(0xFFE5E7EB),
                        width: 1,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(
                        color: Color(0xFF10B981),
                        width: 2,
                      ),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 16,
                    ),
                  ),
                  onChanged: onDescriptionChanged,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 1,
                child: TextFormField(
                  initialValue: item['qty']?.toString() ?? '',
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: 'Qty',
                    hintStyle: const TextStyle(color: Color(0xFF9CA3AF)),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(
                        color: Color(0xFFE5E7EB),
                        width: 1,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(
                        color: Color(0xFFE5E7EB),
                        width: 1,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(
                        color: Color(0xFF10B981),
                        width: 2,
                      ),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 16,
                    ),
                  ),
                  onChanged: onQtyChanged,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: TextFormField(
                  key: ValueKey(item['uom']?.toString() ?? ''),
                  enabled: false,
                  initialValue: (item['uom'] ?? 'PCS').toString(),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(
                        color: Color(0xFFE5E7EB),
                        width: 1,
                      ),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Widget untuk header table Waste items
class WasteItemFormHeader extends StatelessWidget {
  const WasteItemFormHeader({super.key});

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

// Widget untuk section Waste items dengan title dan add button
class WasteItemFormSection extends StatelessWidget {
  final String title;
  final VoidCallback onAddItem;
  final List<Widget> children;

  const WasteItemFormSection({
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
                backgroundColor: AppTheme.primaryColor,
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
