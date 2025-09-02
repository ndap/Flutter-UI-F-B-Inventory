import 'package:flutter/material.dart';
import '../../../widgets/itemRow/stock_opname_item_form_row.dart';
import 'stock_opname_form_utils.dart';

class AddStockOpnameDialog extends StatefulWidget {
  const AddStockOpnameDialog({super.key});

  @override
  State<AddStockOpnameDialog> createState() => _AddStockOpnameDialogState();
}

class _AddStockOpnameDialogState extends State<AddStockOpnameDialog> {
  // Form controllers
  final TextEditingController _stockOpnameNoController =
      TextEditingController();
  final TextEditingController _stockOpnameDateController =
      TextEditingController();
  final TextEditingController _inputStockOpnameDateController =
      TextEditingController();
  final TextEditingController _countedByController = TextEditingController();
  final TextEditingController _preparedByController = TextEditingController();
  final TextEditingController _outletStoreController = TextEditingController();

  // Items list
  final List<Map<String, dynamic>> _items = [];

  @override
  void initState() {
    super.initState();
    _initializeForm();
  }

  void _initializeForm() {
    // Set default values
    _preparedByController.text = 'Admin User';
    _outletStoreController.text = 'HAUS Jakarta';

    // Set current date
    final now = DateTime.now();
    final formattedDate =
        '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}';
    _stockOpnameDateController.text = formattedDate;
    _inputStockOpnameDateController.text = formattedDate;

    // Add initial item
    _items.add({
      'itemCode': '',
      'itemName': '',
      'qtyController': TextEditingController(),
      'uom': '',
    });
  }

  @override
  void dispose() {
    _stockOpnameNoController.dispose();
    _stockOpnameDateController.dispose();
    _inputStockOpnameDateController.dispose();
    _countedByController.dispose();
    _preparedByController.dispose();
    _outletStoreController.dispose();

    for (var item in _items) {
      item['qtyController']?.dispose();
    }
    super.dispose();
  }

  void _addItem() {
    setState(() {
      _items.add({
        'itemCode': '',
        'itemName': '',
        'qtyController': TextEditingController(),
        'uom': '',
      });
    });
  }

  void _removeItem(int index) {
    setState(() {
      final item = _items[index];
      (item['qtyController'] as TextEditingController).dispose();
      _items.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(40),
      child: Container(
        width: 800,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.9,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Color.fromRGBO(0, 0, 0, 0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            StockOpnameFormUtils.buildDialogHeader(
              context,
              'Add New Stock Opname',
            ),

            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Form fields
                    ...StockOpnameFormUtils.buildDesktopFormFields(
                      _stockOpnameNoController,
                      _stockOpnameDateController,
                      _inputStockOpnameDateController,
                      _countedByController,
                      _preparedByController,
                      _outletStoreController,
                      context,
                    ),

                    const SizedBox(height: 24),

                    // Items section menggunakan komponen baru
                    StockOpnameItemFormSection(
                      title: 'Items',
                      onAddItem: _addItem,
                      children: [
                        const StockOpnameItemFormHeader(),
                        const SizedBox(height: 8),
                        ..._items.asMap().entries.map((entry) {
                          int index = entry.key;
                          Map<String, dynamic> item = entry.value;
                          return StockOpnameItemFormRow(
                            index: index,
                            item: item,
                            itemCodes: const ['BV-001', 'BV-002', 'BV-003'],
                            itemNames: const ['Boba', 'Tea', 'Coffee'],
                            units: const ['gram', 'kg', 'pcs'],
                            onDelete: _items.length > 1
                                ? () => _removeItem(index)
                                : null,
                            showDeleteButton: _items.length > 1,
                            onItemCodeChanged: (value) {
                              setState(() {
                                item['itemCode'] = value;
                              });
                            },
                            onItemNameChanged: (value) {
                              setState(() {
                                item['itemName'] = value;
                              });
                            },
                            onQtyChanged: (value) {
                              if (item['qtyController']
                                  is TextEditingController) {
                                item['qty'] = int.tryParse(value) ?? 0;
                              } else {
                                item['qty'] = int.tryParse(value) ?? 0;
                              }
                            },
                            onUomChanged: (value) {
                              setState(() {
                                item['uom'] = value;
                              });
                            },
                          );
                        }),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Footer
            Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: Color(0xFFE5E7EB))),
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
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: () => _handleSubmit(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF3B82F6),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Save'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleSubmit() {
    // Validate form data
    if (_stockOpnameNoController.text.isEmpty) {
      _showErrorSnackBar('Please enter Stock Opname Number');
      return;
    }
    if (_countedByController.text.isEmpty) {
      _showErrorSnackBar('Please enter Counted By');
      return;
    }
    if (_items.isEmpty) {
      _showErrorSnackBar('Please add at least one item');
      return;
    }

    Navigator.of(context).pop();
    _showSuccessSnackBar('Stock Opname created successfully!');
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.green),
    );
  }
}
