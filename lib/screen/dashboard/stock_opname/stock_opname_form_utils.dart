import 'package:flutter/material.dart';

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
    return Container(
      padding: EdgeInsets.all(isMobile ? _spacing : 24),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: _borderColor, width: 1)),
      ),
      child: Row(
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: isMobile ? 18 : 20,
              fontWeight: FontWeight.w600,
              color: _textColor,
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close, color: Color(0xFF6B7280)),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            tooltip: 'Close',
          ),
        ],
      ),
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
      _buildTextField('No. Stock Opname', stockOpnameNoController),
      const SizedBox(height: _spacing),
      _buildDateField('Stock Opname Date', stockOpnameDateController, context),
      const SizedBox(height: _spacing),
      _buildDateField(
        'Input Stock Opname Date',
        inputStockOpnameDateController,
        context,
      ),
      const SizedBox(height: _spacing),
      _buildTextField('Counted By', countedByController),
      const SizedBox(height: _spacing),
      _buildTextField('Prepared by', preparedByController, enabled: false),
      const SizedBox(height: _spacing),
      _buildTextField('Outlet/Store', outletStoreController, enabled: false),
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
            child: _buildTextField('No. Stock Opname', stockOpnameNoController),
          ),
          const SizedBox(width: _spacing),
          Expanded(
            child: _buildDateField(
              'Stock Opname Date',
              stockOpnameDateController,
              context,
            ),
          ),
        ],
      ),
      const SizedBox(height: _spacing),
      Row(
        children: [
          Expanded(
            child: _buildDateField(
              'Input Stock Opname Date',
              inputStockOpnameDateController,
              context,
            ),
          ),
          const SizedBox(width: _spacing),
          Expanded(child: _buildTextField('Counted By', countedByController)),
        ],
      ),
      const SizedBox(height: _spacing),
      Row(
        children: [
          Expanded(
            child: _buildTextField(
              'Prepared by',
              preparedByController,
              enabled: false,
            ),
          ),
          const SizedBox(width: _spacing),
          Expanded(
            child: _buildTextField(
              'Outlet/Store',
              outletStoreController,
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
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Item',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: _textColor,
          ),
        ),
        const SizedBox(height: 12),
        if (isMobile)
          ...items.asMap().entries.map((entry) {
            int index = entry.key;
            Map<String, dynamic> item = entry.value;
            return _buildMobileItemCard(
              item,
              index,
              items.length,
              onRemoveItem,
            );
          })
        else
          ..._buildDesktopItemsTable(items, onRemoveItem),
      ],
    );
  }

  // Build mobile item card
  static Widget _buildMobileItemCard(
    Map<String, dynamic> item,
    int index,
    int totalItems,
    Function(int) onRemoveItem,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: _smallSpacing),
      padding: const EdgeInsets.all(_spacing),
      decoration: BoxDecoration(
        border: Border.all(color: _borderColor),
        borderRadius: BorderRadius.circular(_borderRadius),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildDropdownField(
                  'Item Code',
                  item['itemCode'],
                  _itemCodes,
                ),
              ),
              const SizedBox(width: _smallSpacing),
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
          const SizedBox(height: _smallSpacing),
          _buildDropdownField('Item Name', item['itemName'], _itemNames),
          const SizedBox(height: _smallSpacing),
          Row(
            children: [
              Expanded(child: _buildTextField('Qty', item['qtyController'])),
              const SizedBox(width: _smallSpacing),
              Expanded(child: _buildDropdownField('UoM', item['uom'], _units)),
            ],
          ),
        ],
      ),
    );
  }

  // Build desktop items table
  static List<Widget> _buildDesktopItemsTable(
    List<Map<String, dynamic>> items,
    Function(int) onRemoveItem,
  ) {
    return [
      // Table header
      Container(
        padding: const EdgeInsets.all(_smallSpacing),
        decoration: BoxDecoration(
          color: const Color(0xFFF9FAFB),
          border: Border.all(color: _borderColor),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(_borderRadius),
            topRight: Radius.circular(_borderRadius),
          ),
        ),
        child: const Row(
          children: [
            Expanded(
              flex: 2,
              child: Text(
                'Item Code',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: Color(0xFF374151),
                ),
              ),
            ),
            SizedBox(width: 8),
            Expanded(
              flex: 2,
              child: Text(
                'Item Name',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: Color(0xFF374151),
                ),
              ),
            ),
            SizedBox(width: 8),
            Expanded(
              flex: 1,
              child: Text(
                'Qty',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: Color(0xFF374151),
                ),
              ),
            ),
            SizedBox(width: 8),
            Expanded(
              flex: 1,
              child: Text(
                'UoM',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: Color(0xFF374151),
                ),
              ),
            ),
            SizedBox(width: 40),
          ],
        ),
      ),
      // Table rows
      ...items.asMap().entries.map((entry) {
        int index = entry.key;
        Map<String, dynamic> item = entry.value;
        bool isLast = index == items.length - 1;

        return Container(
          padding: const EdgeInsets.all(_smallSpacing),
          decoration: BoxDecoration(
            border: Border(
              left: const BorderSide(color: _borderColor),
              right: const BorderSide(color: _borderColor),
              bottom: BorderSide(color: _borderColor, width: isLast ? 1 : 0.5),
            ),
            borderRadius: isLast
                ? const BorderRadius.only(
                    bottomLeft: Radius.circular(_borderRadius),
                    bottomRight: Radius.circular(_borderRadius),
                  )
                : null,
          ),
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: _buildDropdownField(
                  '',
                  item['itemCode'],
                  _itemCodes,
                  showLabel: false,
                ),
              ),
              const SizedBox(width: _smallSpacing),
              Expanded(
                flex: 2,
                child: _buildDropdownField(
                  '',
                  item['itemName'],
                  _itemNames,
                  showLabel: false,
                ),
              ),
              const SizedBox(width: _smallSpacing),
              Expanded(
                flex: 1,
                child: _buildTextField(
                  '',
                  item['qtyController'],
                  showLabel: false,
                ),
              ),
              const SizedBox(width: _smallSpacing),
              Expanded(
                flex: 1,
                child: _buildDropdownField(
                  '',
                  item['uom'],
                  _units,
                  showLabel: false,
                ),
              ),
              const SizedBox(width: _smallSpacing),
              if (items.length > 1)
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: IconButton(
                    onPressed: () => onRemoveItem(index),
                    icon: const Icon(
                      Icons.delete,
                      color: Colors.white,
                      size: 16,
                    ),
                    padding: EdgeInsets.zero,
                    tooltip: 'Remove item',
                  ),
                )
              else
                const SizedBox(width: 32),
            ],
          ),
        );
      }),
    ];
  }

  // Build add item button
  static Widget buildAddItemButton(VoidCallback onPressed) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.add, size: 16, color: _primaryColor),
      label: const Text('Add Item', style: TextStyle(color: _primaryColor)),
      style: OutlinedButton.styleFrom(
        side: const BorderSide(color: _primaryColor),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
    );
  }

  // Build dialog footer
  static Widget buildDialogFooter(
    BuildContext context,
    bool isMobile,
    VoidCallback onSubmit,
  ) {
    return Container(
      padding: EdgeInsets.all(isMobile ? _spacing : 24),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: _borderColor, width: 1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Color(0xFF6B7280)),
            ),
          ),
          const SizedBox(width: 16),
          ElevatedButton(
            onPressed: onSubmit,
            style: ElevatedButton.styleFrom(
              backgroundColor: _primaryColor,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(
                horizontal: isMobile ? 20 : 24,
                vertical: 12,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
              elevation: 0,
            ),
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  // Build text field
  static Widget _buildTextField(
    String label,
    TextEditingController controller, {
    bool enabled = true,
    bool showLabel = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showLabel) ...[
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: _labelColor,
            ),
          ),
          const SizedBox(height: _smallSpacing / 2),
        ],
        Container(
          height: _inputHeight,
          decoration: BoxDecoration(
            color: enabled ? _inputBgColor : _disabledColor,
            borderRadius: BorderRadius.circular(_borderRadius),
          ),
          child: TextField(
            controller: controller,
            enabled: enabled,
            style: const TextStyle(fontSize: 14, color: _textColor),
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderSide: BorderSide.none,
                borderRadius: BorderRadius.circular(_borderRadius),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              filled: true,
              fillColor: enabled ? _inputBgColor : _disabledColor,
              hintText: _getPlaceholder(label),
              hintStyle: TextStyle(
                color: _labelColor.withOpacity(0.5),
                fontSize: 14,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Build date field
  static Widget _buildDateField(
    String label,
    TextEditingController controller,
    BuildContext context,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: _labelColor,
          ),
        ),
        const SizedBox(height: _smallSpacing / 2),
        Container(
          height: _inputHeight,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(_borderRadius),
            color: _inputBgColor,
          ),
          child: TextField(
            controller: controller,
            readOnly: true,
            style: const TextStyle(fontSize: 14, color: _textColor),
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderSide: BorderSide.none,
                borderRadius: BorderRadius.circular(_borderRadius),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              filled: true,
              fillColor: _inputBgColor,
              suffixIcon: const Icon(
                Icons.calendar_today,
                size: 16,
                color: Color(0xFF6B7280),
              ),
            ),
            onTap: () async {
              final DateTime? picked = await showDatePicker(
                context: context,
                initialDate: DateTime.now(),
                firstDate: DateTime(2020),
                lastDate: DateTime(2030),
              );
              if (picked != null) {
                controller.text =
                    '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
              }
            },
          ),
        ),
      ],
    );
  }

  // Build dropdown field
  static Widget _buildDropdownField(
    String label,
    String value,
    List<String> options, {
    bool showLabel = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showLabel) ...[
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: _labelColor,
            ),
          ),
          const SizedBox(height: _smallSpacing / 2),
        ],
        Container(
          height: _inputHeight,
          decoration: BoxDecoration(
            color: _inputBgColor,
            borderRadius: BorderRadius.circular(_borderRadius),
          ),
          child: DropdownButtonFormField<String>(
            value: value.isEmpty ? null : value,
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderSide: BorderSide.none,
                borderRadius: BorderRadius.circular(_borderRadius),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              filled: true,
              fillColor: _inputBgColor,
              hintText: _getDropdownPlaceholder(label),
              hintStyle: TextStyle(
                color: _labelColor.withOpacity(0.5),
                fontSize: 14,
              ),
            ),
            style: const TextStyle(fontSize: 14, color: _textColor),
            dropdownColor: Colors.white,
            icon: const Icon(
              Icons.keyboard_arrow_down,
              color: Color(0xFF6B7280),
            ),
            items: options.map((String option) {
              return DropdownMenuItem<String>(
                value: option,
                child: Text(option),
              );
            }).toList(),
            onChanged: (String? newValue) {
              // Handle dropdown change
            },
          ),
        ),
      ],
    );
  }

  // Get placeholder text
  static String _getPlaceholder(String label) {
    switch (label) {
      case 'No. Stock Opname':
        return 'Enter stock opname number';
      case 'Counted By':
        return 'Enter counter name';
      case 'Prepared by':
        return 'Enter preparer name';
      case 'Outlet/Store':
        return 'Enter outlet/store name';
      case 'Qty':
        return 'Enter quantity';
      default:
        return '';
    }
  }

  // Get dropdown placeholder text
  static String _getDropdownPlaceholder(String label) {
    switch (label) {
      case 'Item Code':
        return 'Select item code';
      case 'Item Name':
        return 'Select item name';
      case 'UoM':
        return 'Select unit';
      default:
        return 'Select an option';
    }
  }
}
