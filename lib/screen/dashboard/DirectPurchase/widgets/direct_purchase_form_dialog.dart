import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:haus/models/direct_purchase.dart';

import '../../../../utils/responsive.dart';
import '../../../../config/theme_config.dart';
import 'package:intl/intl.dart';
import '../../../../services/direct_purchase_service.dart';
import '../../../../widgets/itemRow/direct_purchase_item_form_row.dart';

class DirectPurchaseFormDialog extends StatefulWidget {
  final DirectPurchase? directPurchase; // null untuk add, ada data untuk edit

  const DirectPurchaseFormDialog({super.key, this.directPurchase});

  @override
  State<DirectPurchaseFormDialog> createState() =>
      _DirectPurchaseFormDialogState();
}

class _DirectPurchaseFormDialogState extends State<DirectPurchaseFormDialog> {
  late TextEditingController _purchaseDateController;
  late TextEditingController _purchaseStoreNameController;
  late TextEditingController _notesController;
  late String _selectedExpenseId;
  late List<Map<String, dynamic>> _items;
  bool _isSubmitting = false;
  final ScrollController _scrollController = ScrollController();
  final List<String> _unitOptions = ['PCS', 'KG', 'LITER', 'BOX'];

  // Getter untuk menentukan mode dialog
  bool get _isEditMode => widget.directPurchase != null;
  String get _dialogTitle =>
      _isEditMode ? 'Edit Direct Purchase' : 'Add Direct Purchase';
  String get _saveButtonText => _isEditMode ? 'Update & Submit' : 'Save';

  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  void _initializeControllers() {
    if (_isEditMode) {
      // Mode edit - inisialisasi dengan data yang ada
      final dp = widget.directPurchase!;
      _purchaseDateController = TextEditingController(text: dp.purchaseDate);
      _purchaseStoreNameController = TextEditingController(
        text: dp.purchaseStoreName,
      );
      _notesController = TextEditingController(text: dp.notes ?? '');
      _selectedExpenseId = dp.expense?.expenseId ?? '1';

      // Inisialisasi items dari data yang ada
      _items = dp.details.map((item) {
        return {
          'id': item.directPurchaseDetailId,
          'itemName': TextEditingController(text: item.getItemName()),
          'description': TextEditingController(text: item.getItemDescription()),
          'qty': TextEditingController(text: item.quantity.toString()),
          'unit': item.getItemUnit(),
          'price': TextEditingController(text: item.itemPrice.toString()),
          'file': null,
          'fileName': null,
          'purchaseProof': item.purchaseProof,
        };
      }).toList();
    } else {
      // Mode add - inisialisasi dengan nilai default
      _purchaseDateController = TextEditingController(
        text: DateFormat('yyyy-MM-dd').format(DateTime.now()),
      );
      _purchaseStoreNameController = TextEditingController();
      _notesController = TextEditingController();
      _selectedExpenseId = '1';
      _items = [];
      _addEmptyItem();
    }
  }

  void _addEmptyItem() {
    _items.add({
      'itemName': TextEditingController(),
      'description': TextEditingController(),
      'qty': TextEditingController(),
      'unit': 'PCS',
      'price': TextEditingController(),
      'file': null,
      'fileName': null,
      'purchaseProof': null,
    });
  }

  void _addNewItem() {
    setState(() {
      _addEmptyItem();
    });
  }

  void _removeItem(int index) {
    if (_items.length > 1) {
      setState(() {
        _disposeItemControllers(_items[index]);
        _items.removeAt(index);
      });
    }
  }

  void _disposeItemControllers(Map<String, dynamic> item) {
    item['itemName'].dispose();
    item['description'].dispose();
    item['qty'].dispose();
    item['price'].dispose();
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
        _showErrorSnackBar('Error picking file: ${e.toString()}');
      }
    }
  }

  @override
  void dispose() {
    _purchaseDateController.dispose();
    _purchaseStoreNameController.dispose();
    _notesController.dispose();
    _scrollController.dispose();
    for (var item in _items) {
      _disposeItemControllers(item);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isTablet = Responsive.isTablet(context);
    final screenSize = MediaQuery.of(context).size;
    final dialogWidth = isTablet ? screenSize.width * 0.95 : 800.0;
    final maxHeight = screenSize.height * 0.9;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(
        horizontal: isTablet ? 10 : 50,
        vertical: isTablet ? 10 : 24,
      ),
      child: Container(
        width: dialogWidth,
        constraints: BoxConstraints(maxHeight: maxHeight),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Color.fromRGBO(0, 0, 0, 0.1),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [_buildHeader(), _buildContent(), _buildFooter()],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFE5E7EB))),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppTheme.primaryColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              _isEditMode ? Icons.edit : Icons.add,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            _dialogTitle,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF111827),
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close),
            style: IconButton.styleFrom(
              backgroundColor: Colors.grey[100],
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return Expanded(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildBasicInfo(),
            const SizedBox(height: 24),
            _buildExpenseType(),
            const SizedBox(height: 24),
            _buildItemsSection(),
            const SizedBox(height: 24),
            _buildNotes(),
            if (!_isEditMode) ...[
              const SizedBox(height: 24),
              _buildInfoMessage(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBasicInfo() {
    return Row(
      children: [
        Expanded(
          child: _buildFormField(
            label: 'Purchase Date',
            controller: _purchaseDateController,
            onTap: _showDatePicker,
            readOnly: true,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildFormField(
            label: 'Supplier Name',
            controller: _purchaseStoreNameController,
          ),
        ),
      ],
    );
  }

  Widget _buildExpenseType() {
    return _buildDropdownField(
      label: 'Expense Type',
      value: _selectedExpenseId,
      options: [
        {'id': '1', 'name': 'Inventory'},
        {'id': '2', 'name': 'Non-Inventory'},
      ],
      placeholder: 'Select Expense Type',
      onChanged: (val) => setState(() => _selectedExpenseId = val!),
    );
  }

  Widget _buildItemsSection() {
    return ItemFormSection(
      title: 'Items',
      onAddItem: _addNewItem,
      children: [
        const ItemFormHeader(),
        const SizedBox(height: 8),
        ..._items.asMap().entries.map((entry) {
          int index = entry.key;
          Map<String, dynamic> item = entry.value;
          return ItemFormRow(
            index: index,
            item: item,
            unitOptions: _unitOptions,
            onDelete: _items.length > 1 ? () => _removeItem(index) : null,
            showDeleteButton: _items.length > 1,
            onUnitChanged: (String? newValue) {
              if (newValue != null) {
                setState(() {
                  item['unit'] = newValue;
                });
              }
            },
            onItemNameChanged: (value) {
              item['itemName'].text = value;
            },
            onDescriptionChanged: (value) {
              item['description'].text = value;
            },
            onQtyChanged: (value) {
              item['qty'].text = value;
            },
            onPriceChanged: (value) {
              item['price'].text = value;
            },
          );
        }),
      ],
    );
  }

  Widget _buildNotes() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Remarks',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _notesController,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: 'Enter additional notes or remarks...',
            hintStyle: const TextStyle(color: Color(0xFF9CA3AF)),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: AppTheme.primaryColor),
            ),
            contentPadding: const EdgeInsets.all(12),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoMessage() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F9FF),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF0EA5E9)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: const Color(0xFF0EA5E9),
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Icon(
              Icons.info_outline,
              color: Colors.white,
              size: 16,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Approval Required',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF0EA5E9),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Purchases will require approval from the Area Manager and Head Office before being processed.',
                  style: TextStyle(fontSize: 13, color: Color(0xFF0EA5E9)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0xFFE5E7EB))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          _buildCancelButton(),
          const SizedBox(width: 12),
          _buildSaveButton(),
        ],
      ),
    );
  }

  Widget _buildFormField({
    required String label,
    required TextEditingController controller,
    VoidCallback? onTap,
    bool readOnly = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          onTap: onTap,
          readOnly: readOnly,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: AppTheme.primaryColor),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String value,
    required List<Map<String, String>> options,
    required String placeholder,
    required Function(String?) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: value,
          decoration: InputDecoration(
            hintText: placeholder,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: AppTheme.primaryColor),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
          ),
          items: options.map((Map<String, String> option) {
            return DropdownMenuItem<String>(
              value: option['id'],
              child: Text(option['name']!),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildCancelButton() {
    return TextButton(
      onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
      child: const Text('Cancel', style: TextStyle(color: Color(0xFF6B7280))),
    );
  }

  Widget _buildSaveButton() {
    return ElevatedButton(
      onPressed: _isSubmitting ? null : _submitForm,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child: _isSubmitting ? _buildLoadingIndicator() : Text(_saveButtonText),
    );
  }

  Widget _buildLoadingIndicator() {
    return const SizedBox(
      width: 20,
      height: 20,
      child: CircularProgressIndicator(
        strokeWidth: 2,
        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
      ),
    );
  }

  Future<void> _showDatePicker() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate:
          DateTime.tryParse(_purchaseDateController.text) ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      _purchaseDateController.text = DateFormat('yyyy-MM-dd').format(picked);
      setState(() {});
    }
  }

  Future<void> _submitForm() async {
    if (!_validateForm()) return;
    await _submitData();
  }

  bool _validateForm() {
    if (_purchaseDateController.text.isEmpty) {
      _showErrorSnackBar('Please select a purchase date');
      return false;
    }

    if (_purchaseStoreNameController.text.isEmpty) {
      _showErrorSnackBar('Please enter a supplier name');
      return false;
    }

    if (_items.isEmpty) {
      _showErrorSnackBar('Please add at least one item');
      return false;
    }

    for (var item in _items) {
      if (item['itemName'].text.isEmpty) {
        _showErrorSnackBar('Please enter a name for all items');
        return false;
      }
      if (item['qty'].text.isEmpty) {
        _showErrorSnackBar('Please enter a quantity for all items');
        return false;
      }
      if (item['price'].text.isEmpty) {
        _showErrorSnackBar('Please enter a price for all items');
        return false;
      }
      if (item['unit'] == null || item['unit'].toString().isEmpty) {
        _showErrorSnackBar('Please select a unit for all items');
        return false;
      }
    }

    return true;
  }

  Future<void> _submitData() async {
    setState(() {
      _isSubmitting = true;
    });

    try {
      final details = _prepareDetailsForAPI();

      if (_isEditMode) {
        // Mode edit - update data
        final result = await DirectPurchaseService.updateDirectPurchase(
          id: widget.directPurchase!.directPurchaseId!,
          purchaseStoreName: _purchaseStoreNameController.text,
          expenseId: _selectedExpenseId,
          details: details,
          notes: _notesController.text,
          attachmentFile: null,
        );

        if (mounted) {
          setState(() {
            _isSubmitting = false;
          });

          if (result.success) {
            Navigator.of(context).pop(true);
            _showSuccessSnackBar(
              result.message ??
                  'Direct purchase updated and submitted for approval',
            );
          } else {
            _showErrorSnackBar(
              result.message ?? 'Failed to update direct purchase',
            );
          }
        }
      } else {
        // Mode add - create data baru
        final result = await DirectPurchaseService.addDirectPurchase(
          purchaseStoreName: _purchaseStoreNameController.text,
          expenseId: _selectedExpenseId,
          details: details,
          notes: _notesController.text,
          attachmentFile: null,
        );

        if (mounted) {
          setState(() {
            _isSubmitting = false;
          });

          if (result.success) {
            Navigator.of(context).pop(true);
            _showSuccessSnackBar('Direct purchase added successfully');
          } else {
            _showErrorSnackBar(result.message ?? 'Failed to process request');
          }
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
        _showErrorSnackBar('Error: ${e.toString()}');
      }
    }
  }

  List<DirectPurchaseDetailRequest> _prepareDetailsForAPI() {
    return _items.map((item) {
      final quantity = item['qty'].text.isNotEmpty ? item['qty'].text : '0';
      final unitPrice = item['price'].text.isNotEmpty
          ? item['price'].text
          : '0';

      return DirectPurchaseDetailRequest(
        itemId: item['itemName'].text,
        quantity: int.tryParse(quantity) ?? 0,
        itemPrice: double.tryParse(unitPrice) ?? 0.0,
      );
    }).toList();
  }

  void _showSuccessSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.green),
      );
    }
  }

  void _showErrorSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red),
      );
    }
  }
}
