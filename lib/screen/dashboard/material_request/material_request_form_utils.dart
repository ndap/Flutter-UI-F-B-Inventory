import 'package:flutter/material.dart';
import 'widgets/index.dart' as widgets;

class MaterialRequestFormUtils {
  // Build dialog header
  static Widget buildDialogHeader(
    BuildContext context,
    String title,
    bool isMobile,
  ) {
    return widgets.MaterialRequestDialogHeader(
      title: title,
      subtitle: '',
      icon: Icons.inventory_2,
      onClose: () => Navigator.of(context).pop(),
      isMobile: isMobile,
    );
  }

  // Build mobile form fields
  static List<Widget> buildMobileFormFields(
    TextEditingController requestNoController,
    TextEditingController requestDateController,
    TextEditingController dueDateController,
    TextEditingController outletController,
    TextEditingController notesController,
    BuildContext context,
  ) {
    return [
      widgets.MaterialRequestFormField(
        label: 'Request No',
        controller: requestNoController,
        hintText: 'Enter request number',
      ),
      const SizedBox(height: 16),
      widgets.MaterialRequestDateField(
        label: 'Request Date',
        controller: requestDateController,
        context: context,
      ),
      const SizedBox(height: 16),
      widgets.MaterialRequestDateField(
        label: 'Due Date',
        controller: dueDateController,
        context: context,
      ),
      const SizedBox(height: 16),
      widgets.MaterialRequestFormField(
        label: 'Outlet/Store',
        controller: outletController,
        hintText: 'Enter outlet or store name',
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

  // Build items section
  static Widget buildItemsSection(
    List<Map<String, dynamic>> items,
    bool isMobile,
    Function(int) onRemoveItem,
    VoidCallback onAddItem,
  ) {
    return widgets.MaterialRequestItemsSection(
      items: items,
      isMobile: isMobile,
      onRemoveItem: onRemoveItem,
      onAddItem: onAddItem,
      itemCodes: const ['BV-001', 'BV-002', 'BV-003'],
      itemNames: const ['Boba', 'Tea', 'Coffee'],
      units: const ['gram', 'kg', 'pcs'],
    );
  }

  // Build dialog actions
  static Widget buildDialogActions(
    BuildContext context,
    bool isMobile,
    VoidCallback onClose,
    VoidCallback? onSave,
    VoidCallback? onCancel,
    bool isSaving,
  ) {
    return widgets.MaterialRequestDialogActions(
      onClose: onClose,
      onSave: onSave,
      onCancel: onCancel,
      isSaving: isSaving,
      showActionButtons: onSave != null,
      isMobile: isMobile,
    );
  }
}
