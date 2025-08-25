import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:haus/models/direct_purchase.dart';

import '../../../utils/responsive.dart';
import 'package:intl/intl.dart';
import '../../../services/direct_purchase_service.dart';
import 'widgets/index.dart' as widgets;
import 'widgets/form_fields.dart';

extension StringExtension on String {
  String capitalize() {
    return "${this[0].toUpperCase()}${substring(1)}";
  }
}

class AddDirectPurchaseDialog extends StatefulWidget {
  const AddDirectPurchaseDialog({super.key});

  @override
  State<AddDirectPurchaseDialog> createState() =>
      _AddDirectPurchaseDialogState();
}

class _AddDirectPurchaseDialogState extends State<AddDirectPurchaseDialog> {
  final TextEditingController _purchaseDateController = TextEditingController();
  final TextEditingController _purchaseStoreNameController =
      TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  String _selectedExpenseId = '1';
  final List<Map<String, dynamic>> _items = [];
  bool _isSubmitting = false;
  final ScrollController _scrollController = ScrollController();
  final List<String> _unitOptions = ['PCS', 'KG', 'LITER', 'BOX'];

  // Constants untuk styling
  static const _primaryColor = Color(0xFFE91E63);
  static const _borderRadius = 8.0;
  static const _primaryTextColor = Color(0xFF111827);
  static const _secondaryTextColor = Color(0xFF6B7280);
  static const _borderColor = Color(0xFFE5E7EB);
  static const _backgroundColor = Color(0xFFF9FAFB);
  static const _spacingSmall = 8.0;
  static const _spacingMedium = 12.0;
  static const _spacingLarge = 16.0;
  static const _spacingXLarge = 24.0;

  @override
  void initState() {
    super.initState();
    _purchaseDateController.text = DateFormat(
      'yyyy-MM-dd',
    ).format(DateTime.now());
    _addEmptyItem();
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
    final bool isMobile = Responsive.isMobile(context);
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
              _buildHeader(isMobile),
              Flexible(
                child: Scrollbar(
                  controller: _scrollController,
                  thumbVisibility: true,
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    padding: EdgeInsets.all(
                      isMobile ? _spacingLarge : _spacingXLarge,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildDateAndSupplierRow(isMobile),
                        const SizedBox(height: _spacingXLarge),
                        _buildExpenseTypeDropdown(),
                        const SizedBox(height: _spacingXLarge),
                        _buildItemsSection(),
                        const SizedBox(height: _spacingXLarge),
                        _buildNotesField(),
                        const SizedBox(height: _spacingXLarge),
                        _buildInfoMessage(isMobile),
                      ],
                    ),
                  ),
                ),
              ),
              _buildFooter(isMobile),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDateAndSupplierRow(bool isMobile) {
    if (isMobile) {
      return Column(
        children: [
          _buildDateField(),
          const SizedBox(height: _spacingLarge),
          _buildSupplierField(),
        ],
      );
    }

    return Row(
      children: [
        Expanded(child: _buildDateField()),
        const SizedBox(width: _spacingXLarge),
        Expanded(child: _buildSupplierField()),
      ],
    );
  }

  Widget _buildDateField() {
    return DateField(
      label: 'Purchase Date',
      controller: _purchaseDateController,
      onTap: _showDatePicker,
      isRequired: true,
    );
  }

  Widget _buildSupplierField() {
    return TextField(
      decoration: _getInputDecoration(),
      controller: _purchaseStoreNameController,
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

  Widget _buildExpenseTypeDropdown() {
    return DropdownButtonFormField<String>(
      value: _selectedExpenseId,
      decoration: const InputDecoration(labelText: 'Expense Type'),
      items:
          [
            {'id': '1', 'name': 'Inventory'},
            {'id': '2', 'name': 'Non-Inventory'},
          ].map((Map<String, String> value) {
            return DropdownMenuItem<String>(
              value: value['id'],
              child: Text(value['name']!.capitalize()),
            );
          }).toList(),
      onChanged: (newValue) {
        setState(() {
          _selectedExpenseId = newValue!;
        });
      },
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please select an expense type';
        }
        return null;
      },
    );
  }

  Widget _buildItemsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Items',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: _primaryTextColor,
              ),
            ),
            _buildAddItemButton(),
          ],
        ),
        const SizedBox(height: _spacingLarge),
        ..._items.asMap().entries.map((entry) {
          int index = entry.key;
          Map<String, dynamic> item = entry.value;
          return _buildItemRow(item, index);
        }),
      ],
    );
  }

  Widget _buildAddItemButton() {
    return TextButton.icon(
      onPressed: _addNewItem,
      icon: const Icon(Icons.add, size: 16, color: _primaryColor),
      label: const Text(
        'Add Item',
        style: TextStyle(color: _primaryColor, fontWeight: FontWeight.w500),
      ),
    );
  }

  Widget _buildItemRow(Map<String, dynamic> item, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: _spacingLarge),
      padding: const EdgeInsets.all(_spacingLarge),
      decoration: BoxDecoration(
        border: Border.all(color: _borderColor),
        borderRadius: BorderRadius.circular(_borderRadius),
      ),
      child: Responsive.isMobile(context)
          ? _buildMobileItemInputs(item, index)
          : _buildDesktopItemInputs(item, index),
    );
  }

  Widget _buildDesktopItemInputs(Map<String, dynamic> item, int index) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInputField('Item Name', item['itemName'], flex: 2),
          const SizedBox(width: _spacingMedium),
          _buildInputField('Description', item['description'], flex: 2),
          const SizedBox(width: _spacingMedium),
          _buildInputField(
            'Qty',
            item['qty'],
            flex: 1,
            keyboardType: TextInputType.number,
          ),
          const SizedBox(width: _spacingMedium),
          _buildUnitDropdown(item, flex: 1),
          const SizedBox(width: _spacingMedium),
          _buildInputField(
            'Price',
            item['price'],
            flex: 2,
            keyboardType: TextInputType.number,
          ),
          const SizedBox(width: _spacingMedium),
          _buildFileUploadField(item, index, flex: 2),
          const SizedBox(width: _spacingMedium),
          _buildDeleteButton(index),
        ],
      ),
    );
  }

  Widget _buildInputField(
    String label,
    TextEditingController controller, {
    int flex = 1,
    TextInputType? keyboardType,
  }) {
    return Expanded(
      flex: flex,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildFieldLabel(label),
          const SizedBox(height: 4),
          SizedBox(
            height: 40,
            child: TextField(
              controller: controller,
              decoration: _getInputDecoration(),
              keyboardType: keyboardType,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: _secondaryTextColor,
      ),
    );
  }

  Widget _buildUnitDropdown(Map<String, dynamic> item, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildFieldLabel('Unit'),
          const SizedBox(height: 4),
          SizedBox(
            height: 40,
            child: DropdownButtonFormField<String>(
              value: item['unit'],
              isExpanded: true,
              style: const TextStyle(fontSize: 14),
              decoration: _getInputDecoration(),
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
          ),
        ],
      ),
    );
  }

  Widget _buildFileUploadField(
    Map<String, dynamic> item,
    int index, {
    int flex = 1,
  }) {
    return Expanded(
      flex: flex,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildFieldLabel('Purchase Proof'),
          const SizedBox(height: 4),
          SizedBox(height: 40, child: _buildFileUploadButton(item, index)),
        ],
      ),
    );
  }

  Widget _buildFileUploadButton(Map<String, dynamic> item, int index) {
    return InkWell(
      onTap: () => _pickFileForItem(index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: _backgroundColor,
          borderRadius: BorderRadius.circular(_borderRadius),
          border: Border.all(color: _borderColor),
        ),
        child: Row(
          children: [
            const Icon(Icons.upload_file, color: _secondaryTextColor, size: 20),
            const SizedBox(width: _spacingSmall),
            Expanded(
              child: Text(
                item['fileName'] ?? 'Upload file (JPG, PNG, PDF)',
                style: TextStyle(
                  color: item['fileName'] != null
                      ? _primaryTextColor
                      : const Color(0xFF9CA3AF),
                  fontSize: 14,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (item['file'] != null) _buildRemoveFileButton(item),
          ],
        ),
      ),
    );
  }

  Widget _buildRemoveFileButton(Map<String, dynamic> item) {
    return IconButton(
      icon: const Icon(Icons.close, color: Color(0xFFEF4444), size: 20),
      onPressed: () {
        setState(() {
          item['file'] = null;
          item['fileName'] = null;
        });
      },
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
    );
  }

  Widget _buildDeleteButton(int index) {
    return Column(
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
                borderRadius: BorderRadius.circular(_borderRadius),
              ),
            ),
          ),
        ),
      ],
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
                  _buildFieldLabel('Item Name'),
                  const SizedBox(height: 4),
                  TextField(
                    controller: item['itemName'],
                    decoration: _getInputDecoration(),
                  ),
                ],
              ),
            ),
            const SizedBox(width: _spacingMedium),
            _buildMobileDeleteButton(index),
          ],
        ),
        const SizedBox(height: _spacingMedium),
        _buildMobileInputField('Description', item['description'], maxLines: 2),
        const SizedBox(height: _spacingMedium),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 2,
              child: _buildMobileInputField(
                'Qty',
                item['qty'],
                keyboardType: TextInputType.number,
              ),
            ),
            const SizedBox(width: _spacingMedium),
            Expanded(flex: 3, child: _buildMobileUnitDropdown(item)),
          ],
        ),
        const SizedBox(height: _spacingMedium),
        _buildMobileInputField(
          'Price',
          item['price'],
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: _spacingMedium),
        _buildMobileFileUploadField(item, index),
      ],
    );
  }

  Widget _buildMobileInputField(
    String label,
    TextEditingController controller, {
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFieldLabel(label),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          decoration: _getInputDecoration(),
          keyboardType: keyboardType,
          maxLines: maxLines,
          minLines: 1,
        ),
      ],
    );
  }

  Widget _buildMobileUnitDropdown(Map<String, dynamic> item) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFieldLabel('Unit'),
        const SizedBox(height: 4),
        DropdownButtonFormField<String>(
          value: item['unit'],
          isExpanded: true,
          decoration: _getInputDecoration(),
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
    );
  }

  Widget _buildMobileFileUploadField(Map<String, dynamic> item, int index) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFieldLabel('Purchase Proof (Optional)'),
        const SizedBox(height: 4),
        InkWell(
          onTap: () => _pickFileForItem(index),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: _backgroundColor,
              borderRadius: BorderRadius.circular(_borderRadius),
              border: Border.all(color: _borderColor),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.upload_file,
                  color: _secondaryTextColor,
                  size: 20,
                ),
                const SizedBox(width: _spacingSmall),
                Expanded(
                  child: Text(
                    item['fileName'] ?? 'Upload file (JPG, PNG, PDF)',
                    style: TextStyle(
                      color: item['fileName'] != null
                          ? _primaryTextColor
                          : const Color(0xFF9CA3AF),
                      fontSize: 14,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (item['file'] != null) _buildMobileRemoveFileButton(item),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMobileRemoveFileButton(Map<String, dynamic> item) {
    return IconButton(
      icon: const Icon(Icons.close, color: Color(0xFFEF4444)),
      onPressed: () {
        setState(() {
          item['file'] = null;
          item['fileName'] = null;
        });
      },
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(),
    );
  }

  Widget _buildMobileDeleteButton(int index) {
    return IconButton(
      onPressed: () => _removeItem(index),
      icon: const Icon(
        Icons.delete_outline,
        color: Color(0xFFEF4444),
        size: 20,
      ),
      style: IconButton.styleFrom(
        backgroundColor: const Color(0xFFFEE2E2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_borderRadius),
        ),
        padding: const EdgeInsets.all(_spacingSmall),
        minimumSize: const Size(32, 32),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }

  Widget _buildNotesField() {
    return TextField(
      controller: _notesController,
      maxLines: 4,
      decoration: _getInputDecoration(),
    );
  }

  Widget _buildInfoMessage(bool isMobile) {
    return Container(
      padding: const EdgeInsets.all(_spacingLarge),
      decoration: BoxDecoration(
        color: const Color(0xFFF3E8FF),
        borderRadius: BorderRadius.circular(_borderRadius),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: Color(0xFF7C3AED), size: 20),
          const SizedBox(width: _spacingSmall),
          Expanded(
            child: Text(
              'Purchases will require approval from the Area Manager and Head Office before being processed.',
              style: TextStyle(
                fontSize: isMobile ? 12 : 13,
                color: const Color(0xFF7C3AED),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? _spacingLarge : _spacingXLarge),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: _borderColor)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _primaryColor,
              borderRadius: BorderRadius.circular(_borderRadius),
            ),
            child: const Icon(
              Icons.receipt_long,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: _spacingMedium),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Add Direct Purchase',
                  style: TextStyle(
                    fontSize: isMobile ? 18 : 20,
                    fontWeight: FontWeight.bold,
                    color: _primaryTextColor,
                  ),
                ),
                if (!isMobile)
                  const Text(
                    'Create new direct purchase request',
                    style: TextStyle(fontSize: 14, color: _secondaryTextColor),
                  ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close, color: _secondaryTextColor),
            style: IconButton.styleFrom(
              backgroundColor: _backgroundColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(_borderRadius),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? _spacingLarge : _spacingXLarge),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: _borderColor)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          _buildCancelButton(),
          const SizedBox(width: _spacingLarge),
          _buildDraftButton(),
          const SizedBox(width: _spacingLarge),
          _buildSaveButton(),
        ],
      ),
    );
  }

  Widget _buildCancelButton() {
    return OutlinedButton(
      onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
      style: _getOutlinedButtonStyle(_secondaryTextColor, _borderColor),
      child: const Text('Cancel'),
    );
  }

  Widget _buildDraftButton() {
    return OutlinedButton(
      onPressed: _isSubmitting ? null : _submitAsDraft,
      style: _getOutlinedButtonStyle(_secondaryTextColor, _secondaryTextColor),
      child: _isSubmitting
          ? _buildLoadingIndicator(const Color(0xFF6B7280))
          : const Text('Save as Draft'),
    );
  }

  Widget _buildSaveButton() {
    return ElevatedButton(
      onPressed: _isSubmitting ? null : _submitForm,
      style: _getElevatedButtonStyle(),
      child: _isSubmitting
          ? _buildLoadingIndicator(Colors.white)
          : const Text('Save'),
    );
  }

  ButtonStyle _getOutlinedButtonStyle(
    Color foregroundColor,
    Color borderColor,
  ) {
    return OutlinedButton.styleFrom(
      foregroundColor: foregroundColor,
      padding: const EdgeInsets.symmetric(
        horizontal: _spacingXLarge,
        vertical: _spacingMedium,
      ),
      side: BorderSide(color: borderColor),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_borderRadius),
      ),
    );
  }

  ButtonStyle _getElevatedButtonStyle() {
    return ElevatedButton.styleFrom(
      backgroundColor: _primaryColor,
      foregroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(
        horizontal: _spacingXLarge,
        vertical: _spacingMedium,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_borderRadius),
      ),
    );
  }

  Widget _buildLoadingIndicator(Color color) {
    return const SizedBox(
      width: 20,
      height: 20,
      child: CircularProgressIndicator(
        strokeWidth: 2,
        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
      ),
    );
  }

  InputDecoration _getInputDecoration() {
    return const InputDecoration(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(_borderRadius)),
        borderSide: BorderSide(color: _borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(_borderRadius)),
        borderSide: BorderSide(color: _borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(_borderRadius)),
        borderSide: BorderSide(color: _primaryColor),
      ),
      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      isDense: true,
    );
  }

  Future<void> _submitForm() async {
    if (!_validateForm()) return;
    await _submitData(false);
  }

  Future<void> _submitAsDraft() async {
    if (!_validateDraftForm()) return;
    await _submitData(true);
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

  bool _validateDraftForm() {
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
    }

    return true;
  }

  Future<void> _submitData(bool isDraft) async {
    setState(() {
      _isSubmitting = true;
    });

    try {
      final details = _prepareDetailsForAPI();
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
          _showSuccessSnackBar(
            isDraft
                ? 'Direct purchase saved as draft successfully'
                : 'Direct purchase added successfully',
            isDraft ? Colors.orange : Colors.green,
          );
        } else {
          _showErrorSnackBar(result.message ?? 'Failed to process request');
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

  void _showSuccessSnackBar(String message, Color backgroundColor) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: backgroundColor),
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
