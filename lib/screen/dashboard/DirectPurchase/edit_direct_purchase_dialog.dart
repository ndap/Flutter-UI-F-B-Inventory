import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../models/direct_purchase.dart';
import '../../../services/direct_purchase_service.dart';
import 'direct_purchase_form_utils.dart';

class EditDirectPurchaseDialog extends StatefulWidget {
  final DirectPurchase directPurchase;
  const EditDirectPurchaseDialog({super.key, required this.directPurchase});

  @override
  State<EditDirectPurchaseDialog> createState() =>
      _EditDirectPurchaseDialogState();
}

class _EditDirectPurchaseDialogState extends State<EditDirectPurchaseDialog> {
  late TextEditingController _purchaseDateController;
  late TextEditingController _supplierController;
  late TextEditingController _notesController;
  late String _selectedExpenseType;
  late List<Map<String, dynamic>> _items;
  bool _isSubmitting = false;
  final ScrollController _scrollController = ScrollController();
  final List<String> _unitOptions = ['PCS', 'KG', 'LITER', 'BOX'];

  @override
  void initState() {
    super.initState();
    _purchaseDateController = TextEditingController(
      text: widget.directPurchase.purchaseDate,
    );
    _supplierController = TextEditingController(
      text: widget.directPurchase.supplier,
    );
    _notesController = TextEditingController(
      text: widget.directPurchase.notes ?? '',
    );
    _selectedExpenseType = widget.directPurchase.expenseType;
    _items = widget.directPurchase.items.map((item) {
      return {
        'id': item.id,
        'itemName': TextEditingController(text: item.itemName),
        'description': TextEditingController(text: item.description),
        'qty': TextEditingController(text: item.quantity),
        'unit': item.unit ?? 'PCS', // Gunakan unit dari item atau default PCS
        'price': TextEditingController(text: item.unitPrice),
        'file': null,
        'fileName': null,
        'purchaseProof': item.purchaseProof,
      };
    }).toList();
  }

  @override
  void dispose() {
    _purchaseDateController.dispose();
    _supplierController.dispose();
    _notesController.dispose();
    _scrollController.dispose();
    for (var item in _items) {
      item['itemName'].dispose();
      item['description'].dispose();
      item['qty'].dispose();
      item['price'].dispose();
    }
    super.dispose();
  }

  void _addNewItem() {
    setState(() {
      _items.add({
        'itemName': TextEditingController(),
        'description': TextEditingController(),
        'qty': TextEditingController(),
        'unit': 'PCS', // Default unit
        'price': TextEditingController(),
        'file': null,
        'fileName': null,
      });
    });
  }

  void _removeItem(int index) {
    setState(() {
      _items[index]['itemName'].dispose();
      _items[index]['description'].dispose();
      _items[index]['qty'].dispose();
      _items[index]['price'].dispose();
      _items.removeAt(index);
    });
  }

  Future<void> _pickFileForItem(int index) async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
      );
      if (result != null && result.files.isNotEmpty) {
        setState(() {
          _items[index]['file'] = result.files.first;
          _items[index]['fileName'] = result.files.first.name;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error picking file: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _submitForm() async {
    // Validasi form
    if (_purchaseDateController.text.isEmpty) {
      _showErrorSnackBar('Please select a purchase date');
      return;
    }
    if (_supplierController.text.isEmpty) {
      _showErrorSnackBar('Please enter a supplier name');
      return;
    }
    if (_items.isEmpty) {
      _showErrorSnackBar('Please add at least one item');
      return;
    }
    for (var item in _items) {
      if (item['itemName'].text.isEmpty) {
        _showErrorSnackBar('Please enter a name for all items');
        return;
      }
      if (item['qty'].text.isEmpty) {
        _showErrorSnackBar('Please enter a quantity for all items');
        return;
      }
      if (item['price'].text.isEmpty) {
        _showErrorSnackBar('Please enter a price for all items');
        return;
      }
      if (item['unit'] == null || item['unit'].toString().isEmpty) {
        _showErrorSnackBar('Please select a unit for all items');
        return;
      }
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      // Siapkan data items
      List<Map<String, dynamic>> itemsData = [];
      for (var item in _items) {
        final quantity = item['qty'].text;
        final unitPrice = item['price'].text;
        final double qtyValue = double.tryParse(quantity) ?? 0;
        final double priceValue = double.tryParse(unitPrice) ?? 0;
        final double totalValue = qtyValue * priceValue;

        final itemData = {
          if (item['id'] != null) 'id': item['id'],
          'item_name': item['itemName'].text,
          'description': item['description'].text,
          'quantity': quantity,
          'unit': item['unit'], // Tambahkan field unit
          'unit_price': unitPrice,
          'total': totalValue.toString(),
        };
        if (item['file'] != null) {
          itemData['file'] = item['file'];
        }
        itemsData.add(itemData);
      }

      // Panggil API update
      final result = await DirectPurchaseService.updateDirectPurchase(
        id: widget.directPurchase.id!,
        purchaseDate: _purchaseDateController.text,
        supplier: _supplierController.text,
        expenseType: _selectedExpenseType,
        notes: _notesController.text,
        items: itemsData,
        // status: 'pending', // status diubah di backend
      );

      setState(() {
        _isSubmitting = false;
      });

      if (result['success'] == true) {
        if (mounted) {
          Navigator.of(context).pop(true);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Direct purchase updated and submitted for approval',
              ),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        _showErrorSnackBar(
          result['message'] ?? 'Failed to update direct purchase',
        );
      }
    } catch (e) {
      setState(() {
        _isSubmitting = false;
      });
      _showErrorSnackBar('Error: ${e.toString()}');
    }
  }

  void _showErrorSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isMobile = MediaQuery.of(context).size.width < 600;
    final screenSize = MediaQuery.of(context).size;
    final dialogWidth = isMobile ? screenSize.width * 0.95 : 800.0;
    final maxHeight = screenSize.height * 0.9;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(
        horizontal: isMobile ? 10 : 50,
        vertical: isMobile ? 10 : 24,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: dialogWidth,
          maxHeight: maxHeight,
        ),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                padding: EdgeInsets.all(isMobile ? 16 : 24),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: Color(0xFFE5E7EB))),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE91E63),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.edit,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Edit Direct Purchase',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF111827),
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close, color: Color(0xFF6B7280)),
                      style: IconButton.styleFrom(
                        backgroundColor: const Color(0xFFF9FAFB),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Content
              Flexible(
                child: Scrollbar(
                  controller: _scrollController,
                  thumbVisibility: true,
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    padding: EdgeInsets.all(isMobile ? 16 : 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Purchase Date and Supplier Row
                        if (isMobile) ...[
                          DirectPurchaseFormUtils.buildFormField(
                            'Purchase Date',
                            _purchaseDateController,
                            suffixIcon: Icons.calendar_today,
                            readOnly: true,
                            onTap: () async {
                              DateTime? picked = await showDatePicker(
                                context: context,
                                initialDate:
                                    DateTime.tryParse(
                                      _purchaseDateController.text,
                                    ) ??
                                    DateTime.now(),
                                firstDate: DateTime(2020),
                                lastDate: DateTime(2100),
                              );
                              if (picked != null) {
                                _purchaseDateController.text = DateFormat(
                                  'yyyy-MM-dd',
                                ).format(picked);
                                setState(() {});
                              }
                            },
                          ),
                          const SizedBox(height: 16),
                          DirectPurchaseFormUtils.buildFormField(
                            'Supplier/Store',
                            _supplierController,
                          ),
                        ] else ...[
                          Row(
                            children: [
                              Expanded(
                                child: DirectPurchaseFormUtils.buildFormField(
                                  'Purchase Date',
                                  _purchaseDateController,
                                  suffixIcon: Icons.calendar_today,
                                  readOnly: true,
                                  onTap: () async {
                                    DateTime? picked = await showDatePicker(
                                      context: context,
                                      initialDate:
                                          DateTime.tryParse(
                                            _purchaseDateController.text,
                                          ) ??
                                          DateTime.now(),
                                      firstDate: DateTime(2020),
                                      lastDate: DateTime(2100),
                                    );
                                    if (picked != null) {
                                      _purchaseDateController.text = DateFormat(
                                        'yyyy-MM-dd',
                                      ).format(picked);
                                      setState(() {});
                                    }
                                  },
                                ),
                              ),
                              const SizedBox(width: 24),
                              Expanded(
                                child: DirectPurchaseFormUtils.buildFormField(
                                  'Supplier/Store',
                                  _supplierController,
                                ),
                              ),
                            ],
                          ),
                        ],

                        const SizedBox(height: 24),

                        // Expense Type
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Expense Type',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF374151),
                              ),
                            ),
                            const SizedBox(height: 8),
                            DropdownButtonFormField<String>(
                              value: _selectedExpenseType,
                              decoration:
                                  DirectPurchaseFormUtils.getInputDecoration(),
                              items: ['Inventory', 'Non-Inventory'].map((
                                String value,
                              ) {
                                return DropdownMenuItem<String>(
                                  value: value,
                                  child: Text(value),
                                );
                              }).toList(),
                              onChanged: (newValue) {
                                setState(() {
                                  _selectedExpenseType = newValue!;
                                });
                              },
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        // Items Section
                        Row(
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
                            TextButton.icon(
                              onPressed: _addNewItem,
                              icon: const Icon(
                                Icons.add,
                                size: 16,
                                color: Color(0xFFE91E63),
                              ),
                              label: const Text(
                                'Add Item',
                                style: TextStyle(
                                  color: Color(0xFFE91E63),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        // Items List
                        ..._items.asMap().entries.map((entry) {
                          int index = entry.key;
                          Map<String, dynamic> item = entry.value;
                          return _buildItemRow(item, index, isMobile);
                        }),

                        const SizedBox(height: 24),

                        // Notes
                        DirectPurchaseFormUtils.buildFormField(
                          'Notes',
                          _notesController,
                          maxLines: 4,
                          hintText: 'Masukkan catatan / remarks',
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Footer
              Container(
                padding: EdgeInsets.all(isMobile ? 16 : 24),
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: Color(0xFFE5E7EB))),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton(
                      onPressed: _isSubmitting
                          ? null
                          : () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF6B7280),
                        side: const BorderSide(color: Color(0xFFE5E7EB)),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text('Cancel'),
                    ),
                    const SizedBox(width: 16),
                    ElevatedButton(
                      onPressed: _isSubmitting ? null : _submitForm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE91E63),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                          : const Text('Save & Submit'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildItemRow(Map<String, dynamic> item, int index, bool isMobile) {
    if (isMobile) {
      return Container(
        margin: const EdgeInsets.only(bottom: 24),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFE5E7EB)),
          borderRadius: BorderRadius.circular(8),
        ),
        child: _buildMobileItemInputs(item, index),
      );
    }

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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Item Name',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    height: 40,
                    child: TextField(
                      controller: item['itemName'],
                      decoration: DirectPurchaseFormUtils.getInputDecoration(),
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),

            // Description
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Description',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    height: 40,
                    child: TextField(
                      controller: item['description'],
                      decoration: DirectPurchaseFormUtils.getInputDecoration(),
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),

            // Quantity
            Expanded(
              flex: 1,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Qty',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    height: 40,
                    child: TextField(
                      controller: item['qty'],
                      decoration: DirectPurchaseFormUtils.getInputDecoration(),
                      keyboardType: TextInputType.number,
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),

            // Unit
            Expanded(
              flex: 1,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Unit',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    height: 40,
                    child: DropdownButtonFormField<String>(
                      value: item['unit'],
                      isExpanded: true,
                      style: const TextStyle(fontSize: 14),
                      decoration: DirectPurchaseFormUtils.getInputDecoration(),
                      items: _unitOptions.map((String unit) {
                        return DropdownMenuItem<String>(
                          value: unit,
                          child: Text(
                            unit,
                            style: const TextStyle(fontSize: 14),
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          item['unit'] = value!;
                        });
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),

            // Price
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Price',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    height: 40,
                    child: TextField(
                      controller: item['price'],
                      decoration: DirectPurchaseFormUtils.getInputDecoration(),
                      keyboardType: TextInputType.number,
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),

            // Purchase Proof
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Purchase Proof',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    height: 40,
                    child: InkWell(
                      onTap: () => _pickFileForItem(index),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF9FAFB),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFE5E7EB)),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.upload_file,
                              color: Color(0xFF6B7280),
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                item['fileName'] ??
                                    (item['purchaseProof'] != null
                                        ? 'File sudah diupload'
                                        : 'Upload file (JPG, PNG, PDF)'),
                                style: TextStyle(
                                  color:
                                      item['fileName'] != null ||
                                          item['purchaseProof'] != null
                                      ? const Color(0xFF111827)
                                      : const Color(0xFF9CA3AF),
                                  fontSize: 14,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (item['file'] != null)
                              IconButton(
                                icon: const Icon(
                                  Icons.close,
                                  color: Color(0xFFEF4444),
                                  size: 20,
                                ),
                                onPressed: () {
                                  setState(() {
                                    item['file'] = null;
                                    item['fileName'] = null;
                                  });
                                },
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(
                                  minWidth: 24,
                                  minHeight: 24,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),

            // Delete Button
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                SizedBox(
                  width: 32,
                  height: 32,
                  child: IconButton(
                    onPressed: () => _removeItem(index),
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
        ),
      ),
    );
  }

  Widget _buildMobileItemInputs(Map<String, dynamic> item, int index) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Item Name',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                  const SizedBox(height: 4),
                  TextField(
                    controller: item['itemName'],
                    decoration: DirectPurchaseFormUtils.getInputDecoration(),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            IconButton(
              onPressed: () => _removeItem(index),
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
        ),
        const SizedBox(height: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Description',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Color(0xFF6B7280),
              ),
            ),
            const SizedBox(height: 4),
            TextField(
              controller: item['description'],
              decoration: DirectPurchaseFormUtils.getInputDecoration(),
              maxLines: 2,
              minLines: 1,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Qty',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                  const SizedBox(height: 4),
                  TextField(
                    controller: item['qty'],
                    decoration: DirectPurchaseFormUtils.getInputDecoration(),
                    keyboardType: TextInputType.number,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Unit',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                  const SizedBox(height: 4),
                  DropdownButtonFormField<String>(
                    value: item['unit'],
                    isExpanded: true,
                    decoration: DirectPurchaseFormUtils.getInputDecoration(),
                    items: _unitOptions.map((String unit) {
                      return DropdownMenuItem<String>(
                        value: unit,
                        child: Text(unit, overflow: TextOverflow.ellipsis),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        item['unit'] = value!;
                      });
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Price',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Color(0xFF6B7280),
              ),
            ),
            const SizedBox(height: 4),
            TextField(
              controller: item['price'],
              decoration: DirectPurchaseFormUtils.getInputDecoration(),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Purchase Proof (Optional)',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Color(0xFF6B7280),
              ),
            ),
            const SizedBox(height: 4),
            InkWell(
              onTap: () => _pickFileForItem(index),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF9FAFB),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.upload_file,
                      color: Color(0xFF6B7280),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        item['fileName'] ??
                            (item['purchaseProof'] != null
                                ? 'File sudah diupload'
                                : 'Upload file (JPG, PNG, PDF)'),
                        style: TextStyle(
                          color:
                              item['fileName'] != null ||
                                  item['purchaseProof'] != null
                              ? const Color(0xFF111827)
                              : const Color(0xFF9CA3AF),
                          fontSize: 14,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (item['file'] != null)
                      IconButton(
                        icon: const Icon(Icons.close, color: Color(0xFFEF4444)),
                        onPressed: () {
                          setState(() {
                            item['file'] = null;
                            item['fileName'] = null;
                          });
                        },
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
