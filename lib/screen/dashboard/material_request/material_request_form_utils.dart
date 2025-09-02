import 'package:flutter/material.dart';
import '../../../widgets/itemRow/material_request_item_form_row.dart';
import 'widgets/index.dart' as widgets;

class MaterialRequestFormUtils {
  // Build dialog header
  static Widget buildDialogHeader(BuildContext context, String title) {
    return widgets.MaterialRequestDialogHeader(
      title: title,
      subtitle: '',
      icon: Icons.inventory_2,
      onClose: () => Navigator.of(context).pop(),
      isMobile: false,
    );
  }

  // Build desktop form fields
  static List<Widget> buildDesktopFormFields(
    TextEditingController requestNoController,
    TextEditingController requestDateController,
    TextEditingController dueDateController,
    TextEditingController outletController,
    TextEditingController notesController,
    BuildContext context,
  ) {
    return [
      Row(
        children: [
          Expanded(
            child: widgets.MaterialRequestFormField(
              label: 'Request No',
              controller: requestNoController,
              hintText: 'Enter request number',
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: widgets.MaterialRequestDateField(
              label: 'Request Date',
              controller: requestDateController,
              context: context,
            ),
          ),
        ],
      ),
      const SizedBox(height: 16),
      Row(
        children: [
          Expanded(
            child: widgets.MaterialRequestDateField(
              label: 'Due Date',
              controller: dueDateController,
              context: context,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: widgets.MaterialRequestFormField(
              label: 'Outlet/Store',
              controller: outletController,
              hintText: 'Enter outlet or store name',
            ),
          ),
        ],
      ),
      const SizedBox(height: 16),
      widgets.MaterialRequestTextAreaField(
        label: 'Notes',
        controller: notesController,
        hintText: 'Enter additional notes',
        maxLines: 3,
      ),
    ];
  }

  // Build items section menggunakan komponen baru
  static Widget buildItemsSection(
    List<Map<String, dynamic>> items,
    bool isMobile,
    Function(int) onRemoveItem,
    VoidCallback onAddItem,
  ) {
    final itemCodes = const ['BV-001', 'BV-002', 'BV-003'];
    final itemNames = const ['Boba', 'Tea', 'Coffee'];
    final units = const ['gram', 'kg', 'pcs'];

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
            itemCodes: itemCodes,
            itemNames: itemNames,
            units: units,
            onDelete: items.length > 1 ? () => onRemoveItem(index) : null,
            showDeleteButton: items.length > 1,
            onItemCodeChanged: (value) {
              item['itemCode'] = value;
            },
            onItemNameChanged: (value) {
              item['itemName'] = value;
            },
            onQtyChanged: (value) {
              if (item['qtyController'] is TextEditingController) {
                item['qtyController'].text = value;
              } else {
                item['qty'] = value;
              }
            },
            onUomChanged: (value) {
              item['uom'] = value;
            },
            onNotesChanged: (value) {
              if (item['notesController'] is TextEditingController) {
                item['notesController'].text = value;
              } else {
                item['notes'] = value;
              }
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
      isMobile: isMobile,
    );
  }
}
