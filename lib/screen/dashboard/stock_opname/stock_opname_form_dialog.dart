import 'package:flutter/material.dart';
import '../../../widgets/itemRow/stock_opname_item_form_row.dart';
import 'stock_opname_form_utils.dart';
import '../../../models/stock_opname.dart';
import '../../../services/stock_opname_service.dart';

class StockOpnameFormDialog extends StatefulWidget {
  final StockOpname? initialData;
  const StockOpnameFormDialog({super.key, this.initialData});

  @override
  State<StockOpnameFormDialog> createState() => _StockOpnameFormDialogState();
}

class _StockOpnameFormDialogState extends State<StockOpnameFormDialog> {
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

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _initializeForm();
  }

  void _initializeForm() {
    if (widget.initialData != null) {
      final so = widget.initialData!;
      _stockOpnameNoController.text = so.opnameNumber;
      _stockOpnameDateController.text = _formatDate(
        DateTime.parse(so.opnameDate),
      );
      _inputStockOpnameDateController.text = _formatDate(
        DateTime.parse(so.opnameDate),
      );
      _countedByController.text = so.createdBy;
      _preparedByController.text = so.createdBy;
      _outletStoreController.text = so.outletName;
      _items.clear();
      for (final it in so.items) {
        _items.add({
          'itemCode': it.itemCode,
          'itemName': it.itemName,
          'description': it.notes,
          'qty': it.actualQty.toString(),
          'uom': it.unit,
          'unitPrice': it.unitPrice,
          'systemQty': it.systemQty,
          'actualQty': it.actualQty,
          'notes': it.notes,
        });
      }
    } else {
      _preparedByController.text = 'Admin User';
      _outletStoreController.text = 'HAUS Jakarta';
      final now = DateTime.now();
      final formattedDate = _formatDate(now);
      _stockOpnameDateController.text = formattedDate;
      _inputStockOpnameDateController.text = formattedDate;
      _items.add({
        'itemId': '',
        'itemName': '',
        'description': '',
        'qty': '',
        'uom': 'PCS',
      });
    }
  }

  String _formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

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
        'itemId': '',
        'itemName': '',
        'description': '',
        'qty': '',
        'uom': 'PCS',
      });
    });
  }

  void _removeItem(int index) {
    setState(() {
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
              widget.initialData == null
                  ? 'Add New Stock Opname'
                  : 'Edit Stock Opname',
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
                            onDelete: _items.length > 1
                                ? () => _removeItem(index)
                                : null,
                            showDeleteButton: _items.length > 1,
                            onUnitChanged: (value) {
                              setState(() {
                                item['uom'] = value;
                              });
                            },
                            onItemNameChanged: (value) {
                              setState(() {
                                item['itemName'] = value;
                              });
                            },
                            onDescriptionChanged: (value) {
                              setState(() {
                                item['description'] = value;
                              });
                            },
                            onQtyChanged: (value) {
                              setState(() {
                                item['qty'] = value;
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
                    onPressed: _isSaving ? null : () => _handleSubmit(),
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
                    child: Text(_isSaving ? 'Saving...' : 'Save'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleSubmit() async {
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

    setState(() => _isSaving = true);
    try {
      final normalizedItems = _items
          .map(
            (it) => {
              'itemCode': it['itemCode'],
              'itemName': it['itemName'],
              'systemQty':
                  int.tryParse(
                    it['systemQty']?.toString() ?? it['qty']?.toString() ?? '0',
                  ) ??
                  0,
              'actualQty':
                  int.tryParse(
                    it['actualQty']?.toString() ?? it['qty']?.toString() ?? '0',
                  ) ??
                  0,
              'unitPrice':
                  double.tryParse(it['unitPrice']?.toString() ?? '0') ?? 0,
              'unit': it['uom'] ?? 'PCS',
              'notes': it['description'] ?? '',
            },
          )
          .toList();

      if (widget.initialData == null) {
        await StockOpnameService.createStockOpname(
          outletName: _outletStoreController.text,
          notes: '',
          items: normalizedItems,
        );
        _showSuccessSnackBar('Stock Opname created successfully!');
      } else {
        await StockOpnameService.updateStockOpname(
          id: widget.initialData!.id,
          outletName: _outletStoreController.text,
          notes: '',
          items: normalizedItems,
        );
        _showSuccessSnackBar('Stock Opname updated successfully!');
      }

      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      _showErrorSnackBar(e.toString());
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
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
