import 'package:flutter/material.dart';
import 'widgets/index.dart' as widgets;

class StockOpnameFormUtils {
  // Constants
  static const double _spacing = 16.0;
  static const double _smallSpacing = 12.0;
  static const double _borderRadius = 8.0;
  static const double _inputHeight = 48.0;
  static const Color _primaryColor = Color(0xFFE91E63);
  static const Color _textColor = Color(0xFF111827);
  static const Color _labelColor = Color(0xFF374151);
  static const Color _borderColor = Color(0xFFE5E7EB);
  static const Color _inputBgColor = Color(0xFFF9FAFB);
  static const Color _disabledColor = Color(0xFFF3F4F6);

  // Sample data
  static const List<String> _itemCodes = ['BV-001', 'BV-002', 'BV-003'];
  static const List<String> _itemNames = ['Boba', 'Tea', 'Coffee'];
  static const List<String> _units = ['gram', 'kg', 'pcs'];

  // Build dialog header
  static Widget buildDialogHeader(
    BuildContext context,
    String title,
    bool isMobile,
  ) {
    return widgets.StockOpnameDialogHeader(
      title: title,
      subtitle: '',
      icon: Icons.inventory,
      onClose: () => Navigator.of(context).pop(),
      isMobile: isMobile,
    );
  }

  // Build mobile form fields
  static List<Widget> buildMobileFormFields(
    TextEditingController stockOpnameNoController,
    TextEditingController stockOpnameDateController,
    TextEditingController inputStockOpnameDateController,
    TextEditingController countedByController,
    TextEditingController preparedByController,
    TextEditingController outletStoreController,
    BuildContext context,
  ) {
    return [
      widgets.StockOpnameFormField(
        label: 'No. Stock Opname',
        controller: stockOpnameNoController,
      ),
      const SizedBox(height: _spacing),
      widgets.StockOpnameDateField(
        label: 'Stock Opname Date',
        controller: stockOpnameDateController,
        context: context,
      ),
      const SizedBox(height: _spacing),
      widgets.StockOpnameDateField(
        label: 'Input Stock Opname Date',
        controller: inputStockOpnameDateController,
        context: context,
      ),
      const SizedBox(height: _spacing),
      widgets.StockOpnameFormField(
        label: 'Counted By',
        controller: countedByController,
      ),
      const SizedBox(height: _spacing),
      widgets.StockOpnameFormField(
        label: 'Prepared by',
        controller: preparedByController,
        enabled: false,
      ),
      const SizedBox(height: _spacing),
      widgets.StockOpnameFormField(
        label: 'Outlet/Store',
        controller: outletStoreController,
        enabled: false,
      ),
    ];
  }

  // Build desktop form fields
  static List<Widget> buildDesktopFormFields(
    TextEditingController stockOpnameNoController,
    TextEditingController stockOpnameDateController,
    TextEditingController inputStockOpnameDateController,
    TextEditingController countedByController,
    TextEditingController preparedByController,
    TextEditingController outletStoreController,
    BuildContext context,
  ) {
    return [
      Row(
        children: [
          Expanded(
            child: widgets.StockOpnameFormField(
              label: 'No. Stock Opname',
              controller: stockOpnameNoController,
            ),
          ),
          const SizedBox(width: _spacing),
          Expanded(
            child: widgets.StockOpnameDateField(
              label: 'Stock Opname Date',
              controller: stockOpnameDateController,
              context: context,
            ),
          ),
        ],
      ),
      const SizedBox(height: _spacing),
      Row(
        children: [
          Expanded(
            child: widgets.StockOpnameDateField(
              label: 'Input Stock Opname Date',
              controller: inputStockOpnameDateController,
              context: context,
            ),
          ),
          const SizedBox(width: _spacing),
          Expanded(
            child: widgets.StockOpnameFormField(
              label: 'Counted By',
              controller: countedByController,
            ),
          ),
        ],
      ),
      const SizedBox(height: _spacing),
      Row(
        children: [
          Expanded(
            child: widgets.StockOpnameFormField(
              label: 'Prepared by',
              controller: preparedByController,
              enabled: false,
            ),
          ),
          const SizedBox(width: _spacing),
          Expanded(
            child: widgets.StockOpnameFormField(
              label: 'Outlet/Store',
              controller: outletStoreController,
              enabled: false,
            ),
          ),
        ],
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
    return widgets.StockOpnameItemsSection(
      items: items,
      isMobile: isMobile,
      onRemoveItem: onRemoveItem,
      onAddItem: onAddItem,
      itemCodes: _itemCodes,
      itemNames: _itemNames,
      units: _units,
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
    return widgets.StockOpnameDialogActions(
      onClose: onClose,
      onSave: onSave,
      onCancel: onCancel,
      isSaving: isSaving,
      showActionButtons: onSave != null,
      isMobile: isMobile,
    );
  }
}
