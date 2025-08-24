import 'package:flutter/material.dart';
import 'form_fields.dart' as custom;

class ItemRow extends StatelessWidget {
  final Map<String, dynamic> item;
  final int index;
  final bool isMobile;
  final List<String> unitOptions;
  final VoidCallback? onRemove;
  final VoidCallback? onPickFile;

  const ItemRow({
    super.key,
    required this.item,
    required this.index,
    this.isMobile = false,
    this.unitOptions = const ['PCS', 'KG', 'LITER', 'BOX'],
    this.onRemove,
    this.onPickFile,
  });

  @override
  Widget build(BuildContext context) {
    if (isMobile) {
      return _buildMobileLayout();
    }

    return _buildDesktopLayout();
  }

  Widget _buildDesktopLayout() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE5E7EB)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Item Name
            Expanded(
              flex: 2,
              child: custom.FormField(
                label: 'Item Name',
                controller: item['itemName'],
                isRequired: true,
              ),
            ),
            const SizedBox(width: 12),

            // Description
            Expanded(
              flex: 2,
              child: custom.FormField(
                label: 'Description',
                controller: item['description'],
                maxLines: 1,
              ),
            ),
            const SizedBox(width: 12),

            // Quantity
            Expanded(
              flex: 1,
              child: custom.FormField(
                label: 'Qty',
                controller: item['qty'],
                keyboardType: TextInputType.number,
                isRequired: true,
              ),
            ),
            const SizedBox(width: 12),

            // Unit
            Expanded(
              flex: 1,
              child: custom.DropdownField(
                label: 'Unit',
                value: item['unit'] ?? 'PCS',
                items: unitOptions,
                onChanged: (value) {
                  if (value != null) {
                    item['unit'] = value;
                  }
                },
                isRequired: true,
              ),
            ),
            const SizedBox(width: 12),

            // Price
            Expanded(
              flex: 2,
              child: custom.FormField(
                label: 'Price',
                controller: item['price'],
                keyboardType: TextInputType.number,
                isRequired: true,
              ),
            ),
            const SizedBox(width: 12),

            // Purchase Proof
            Expanded(
              flex: 2,
              child: custom.FileUploadField(
                label: 'Purchase Proof',
                fileName: item['fileName'],
                onTap: onPickFile ?? () {},
                onRemove: item['fileName'] != null
                    ? () {
                        item['file'] = null;
                        item['fileName'] = null;
                      }
                    : null,
              ),
            ),
            const SizedBox(width: 12),

            // Delete Button
            if (onRemove != null) ...[
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  SizedBox(
                    width: 32,
                    height: 32,
                    child: IconButton(
                      onPressed: onRemove,
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Color(0xFFEF4444),
                        size: 20,
                      ),
                      style: IconButton.styleFrom(
                        backgroundColor: const Color(0xFFFEE2E2),
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMobileLayout() {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE5E7EB)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: custom.FormField(
                  label: 'Item Name',
                  controller: item['itemName'],
                  isRequired: true,
                ),
              ),
              if (onRemove != null) ...[
                const SizedBox(width: 12),
                IconButton(
                  onPressed: onRemove,
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Color(0xFFEF4444),
                    size: 20,
                  ),
                  style: IconButton.styleFrom(
                    backgroundColor: const Color(0xFFFEE2E2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.all(8),
                    minimumSize: const Size(32, 32),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          custom.FormField(
            label: 'Description',
            controller: item['description'],
            maxLines: 2,
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 2,
                child: custom.FormField(
                  label: 'Qty',
                  controller: item['qty'],
                  keyboardType: TextInputType.number,
                  isRequired: true,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 3,
                child: custom.DropdownField(
                  label: 'Unit',
                  value: item['unit'] ?? 'PCS',
                  items: unitOptions,
                  onChanged: (value) {
                    if (value != null) {
                      item['unit'] = value;
                    }
                  },
                  isRequired: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          custom.FormField(
            label: 'Price',
            controller: item['price'],
            keyboardType: TextInputType.number,
            isRequired: true,
          ),
          const SizedBox(height: 12),
          custom.FileUploadField(
            label: 'Purchase Proof (Optional)',
            fileName: item['fileName'],
            onTap: onPickFile ?? () {},
            onRemove: item['fileName'] != null
                ? () {
                    item['file'] = null;
                    item['fileName'] = null;
                  }
                : null,
          ),
        ],
      ),
    );
  }
}

class ItemRowHeader extends StatelessWidget {
  final VoidCallback? onAddNew;

  const ItemRowHeader({super.key, this.onAddNew});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Items',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF111827),
          ),
        ),
        if (onAddNew != null)
          TextButton.icon(
            onPressed: onAddNew,
            icon: const Icon(Icons.add, size: 16, color: Color(0xFFE91E63)),
            label: const Text(
              'Add Item',
              style: TextStyle(
                color: Color(0xFFE91E63),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
      ],
    );
  }
}
