import 'package:flutter/material.dart';
import 'stock_opname_form_utils.dart';
import 'widgets/index.dart' as widgets;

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
    final bool isMobile = MediaQuery.of(context).size.width < 768;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.all(isMobile ? 16 : 40),
      child: Container(
        width: isMobile ? double.infinity : 800,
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
              isMobile,
            ),

            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(isMobile ? 16 : 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Form fields
                    if (isMobile)
                      ...StockOpnameFormUtils.buildMobileFormFields(
                        _stockOpnameNoController,
                        _stockOpnameDateController,
                        _inputStockOpnameDateController,
                        _countedByController,
                        _preparedByController,
                        _outletStoreController,
                        context,
                      )
                    else
                      ...StockOpnameFormUtils.buildDesktopFormFields(
                        _stockOpnameNoController,
                        _stockOpnameDateController,
                        _inputStockOpnameDateController,
                        _countedByController,
                        _preparedByController,
                        _outletStoreController,
                        context,
                      ),

                    SizedBox(height: isMobile ? 20 : 24),

                    // Items section
                    widgets.StockOpnameItemsSection(
                      items: _items,
                      isMobile: isMobile,
                      onRemoveItem: _removeItem,
                      onAddItem: _addItem,
                      itemCodes: const ['BV-001', 'BV-002', 'BV-003'],
                      itemNames: const ['Boba', 'Tea', 'Coffee'],
                      units: const ['gram', 'kg', 'pcs'],
                    ),
                  ],
                ),
              ),
            ),

            // Footer
            widgets.StockOpnameDialogActions(
              onClose: () => Navigator.of(context).pop(),
              onSave: () => _handleSubmit(),
              onCancel: () => Navigator.of(context).pop(),
              isSaving: false,
              showActionButtons: true,
              isMobile: isMobile,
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
