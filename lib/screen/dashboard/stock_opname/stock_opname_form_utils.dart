import 'package:flutter/material.dart';
import '../../../config/theme_config.dart';
import 'widgets/index.dart' as widgets;

class StockOpnameFormUtils {
  // Constants
  static const double _spacing = 16.0;

  // Build dialog header
  static Widget buildDialogHeader(BuildContext context, String title) {
    return widgets.StockOpnameDialogHeader(
      title: title,
      subtitle: '',
      icon: Icons.inventory,
      onClose: () => Navigator.of(context).pop(),
    );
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
              disabledBackgroundColor: const Color(0xFFE5E7EB),
            ),
          ),
          const SizedBox(width: _spacing),
          Expanded(
            child: widgets.StockOpnameFormField(
              label: 'Outlet/Store',
              controller: outletStoreController,
              enabled: false,
              disabledBackgroundColor: const Color(0xFFE5E7EB),
            ),
          ),
        ],
      ),
    ];
  }
}
