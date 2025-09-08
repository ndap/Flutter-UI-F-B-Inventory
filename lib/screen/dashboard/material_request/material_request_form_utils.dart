import 'package:flutter/material.dart';
import 'package:haus/widgets/itemRow/material_request_item_form_row_updated.dart';
import 'widgets/index.dart' as widgets;

class MaterialRequestFormUtils {
  // Build dialog header
  static Widget buildDialogHeader(BuildContext context, String title) {
    return widgets.MaterialRequestDialogHeader(
      title: title,
      subtitle: '',
      icon: Icons.inventory_2,
      onClose: () => Navigator.of(context).pop(),
    );
  }

  // Build desktop form fields
  static List<Widget> buildDesktopFormFields(
    TextEditingController requestDateController,
    TextEditingController dueDateController,
    BuildContext context,
  ) {
    return [
      Row(
        children: [
          Expanded(
            child: widgets.MaterialRequestDateField(
              label: 'Request Date',
              controller: requestDateController,
              context: context,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: widgets.MaterialRequestDateField(
              label: 'Due Date',
              controller: dueDateController,
              context: context,
            ),
          ),
        ],
      ),
      const SizedBox(height: 16),
    ];
  }

  // Build items section menggunakan komponen baru
  static Widget buildItemsSection(
    List<Map<String, dynamic>> items,
    bool isMobile,
    Function(int) onRemoveItem,
    VoidCallback onAddItem,
  ) {
    return MaterialRequestItemFormSection(
      title: 'Items',
      onAddItem: onAddItem,
      children: [
        const MaterialRequestItemFormHeader(),
        const SizedBox(height: 8),
        ...items.asMap().entries.map((entry) {
          int index = entry.key;
          Map<String, dynamic> item = entry.value;
          return MaterialRequestItemFormRow(
            index: index,
            item: item,
            onDelete: items.length > 1 ? () => onRemoveItem(index) : null,
            showDeleteButton: items.length > 1,
            onUnitChanged: (value) {
              item['uom'] = value;
            },
            onItemNameChanged: (value) {
              item['itemName'] = value;
            },
            onQtyChanged: (value) {
              item['qty'] = value;
            },
          );
        }),
      ],
    );
  }

  // Build dialog actions
  static Widget buildDialogActions(
    BuildContext context,
    bool isMobile,
    VoidCallback onCancel,
    VoidCallback? onSave,
    VoidCallback? onClose,
    bool isSaving,
  ) {
    return widgets.MaterialRequestDialogActions(
      onClose: onClose ?? onCancel,
      onSave: onSave,
      onCancel: onCancel,
      isSaving: isSaving,
      showActionButtons: onSave != null,
    );
  }
}
