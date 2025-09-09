import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'dart:io';
import '../../../models/direct_purchase.dart';
import '../../../services/masterDataService/item_service.dart';
import '../../../models/item.dart';
import '../../../services/masterDataService/expense_service.dart';
import '../../../models/expense.dart';
import '../../../widgets/loading_widgets.dart';

import '../../../utils/responsive.dart';
import '../../../config/theme_config.dart';
import 'package:intl/intl.dart';
import '../../../services/direct_purchase_service.dart';
import '../../../widgets/itemRow/direct_purchase_item_form_row.dart';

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
  late TextEditingController _purchaseProofController;
  String _selectedExpenseId = '';
  late List<Map<String, dynamic>> _items;
  bool _isSubmitting = false;
  final ScrollController _scrollController = ScrollController();
  final List<String> _unitOptions = ['PCS', 'KG', 'LITER', 'BOX'];
  // Expense state
  List<ExpenseModel> _expenses = [];
  bool _loadingExpenses = true;
  String? _expenseError;

  // Purchase proof upload
  PlatformFile? _purchaseProofFile;
  String? _purchaseProofError;

  // Getter untuk menentukan mode dialog
  bool get _isEditMode => widget.directPurchase != null;
  String get _dialogTitle =>
      _isEditMode ? 'Edit Direct Purchase' : 'Add Direct Purchase';
  String get _saveButtonText => _isEditMode ? 'Update & Submit' : 'Save';

  @override
  void initState() {
    super.initState();
    _initializeControllers();
    _loadExpenses();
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
      _selectedExpenseId = dp.expense?.expenseId ?? '';
      _purchaseProofController = TextEditingController();

      // Inisialisasi items dari data yang ada
      _items = dp.details.map((item) {
        return {
          'itemId': item.itemId,
          'id': item.directPurchaseDetailId,
          'itemName': TextEditingController(text: item.getItemName()),
          'qty': TextEditingController(text: item.quantity.toString()),
          'unit': item.getItemUnit(),
          'price': TextEditingController(text: item.itemPrice.toString()),
          'file': null,
          'fileName': null,
          'purchaseProof': item.purchaseProof,
        };
      }).toList();

      // Preload nama file attachment jika ada (tanpa mengubah file state)
      try {
        final attachment = dp.attachment;
        if (attachment != null) {
          final name = (attachment.attachmentName ?? attachment.attachmentUrl)
              ?.toString()
              .split('/')
              .last;
          if (name != null && name.isNotEmpty) {
            _purchaseProofController.text = name;
          }
        }
      } catch (_) {
        // abaikan jika struktur tidak sesuai
      }
    } else {
      // Mode add - inisialisasi dengan nilai default
      _purchaseDateController = TextEditingController(
        text: DateFormat('yyyy-MM-dd').format(DateTime.now()),
      );
      _purchaseStoreNameController = TextEditingController();
      _notesController = TextEditingController();
      _purchaseProofController = TextEditingController();
      _selectedExpenseId = '';
      _items = [];
      _addEmptyItem();
    }
  }

  Future<void> _loadExpenses() async {
    setState(() {
      _loadingExpenses = true;
      _expenseError = null;
    });
    final res = await ExpenseService.getExpenses(
      perPage: 100,
      sortBy: 'expense_name',
      sortOrder: 'asc',
    );
    if (!mounted) return;
    if (res['success'] == true) {
      setState(() {
        _expenses = (res['data'] as List<ExpenseModel>);
        _loadingExpenses = false;
      });
    } else {
      setState(() {
        _expenseError = res['message']?.toString();
        _loadingExpenses = false;
      });
    }
  }

  void _addEmptyItem() {
    _items.add({
      'itemName': TextEditingController(),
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
    _purchaseProofController.dispose();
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
        child: Stack(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [_buildHeader(), _buildContent(), _buildFooter()],
            ),
            if (_isSubmitting)
              Container(
                color: Colors.white.withOpacity(0.8),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: LoadingWidgets.primaryLoadingIndicator(
                      size: 32.0,
                      message: 'Menyimpan data...',
                    ),
                  ),
                ),
              ),
          ],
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
    return Flexible(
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
            _buildPurchaseProofField(),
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
    if (_loadingExpenses) {
      return const SizedBox(
        height: 48,
        child: Align(
          alignment: Alignment.centerLeft,
          child: Row(
            children: [
              SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              SizedBox(width: 8),
              Text('Memuat expense type...'),
            ],
          ),
        ),
      );
    }
    if (_expenseError != null) {
      return Row(
        children: [
          Expanded(
            child: Text(
              'Gagal memuat expense: ${_expenseError!}',
              style: const TextStyle(color: Colors.red),
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton.icon(
            onPressed: _loadExpenses,
            icon: const Icon(Icons.refresh, size: 16),
            label: const Text('Coba lagi'),
          ),
        ],
      );
    }

    final items = <DropdownMenuItem<String?>>[
      const DropdownMenuItem<String?>(
        value: null,
        child: Text('Select Expense Type'),
      ),
      ..._expenses.map(
        (e) => DropdownMenuItem<String?>(
          value: e.expenseId,
          child: Text(e.expenseName),
        ),
      ),
    ];

    return Column(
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
        DropdownButtonFormField<String?>(
          value: _selectedExpenseId.isEmpty ? null : _selectedExpenseId,
          items: items,
          onChanged: (val) => setState(() => _selectedExpenseId = val ?? ''),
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
            onPickItem: () => _openItemPicker(index),
            onItemNameChanged: (_) {},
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

  Future<void> _openItemPicker(int index) async {
    final selected = await showDialog<ItemModel>(
      context: context,
      barrierDismissible: true,
      builder: (context) => _ItemPickerDialog(),
    );
    if (selected != null) {
      setState(() {
        _items[index]['itemId'] = selected.itemId;
        _items[index]['itemName'].text = selected.itemName;
        // Get UoM for direct purchase transaction type
        String directPurchaseUom = '';
        final directPurchaseTypes = [
          'direct_purchase',
          'purchase',
          'direct_purch',
        ];
        for (String typeId in directPurchaseTypes) {
          final uomName = selected.getUomNameForTransactionType(typeId);
          if (uomName != null && uomName.isNotEmpty) {
            directPurchaseUom = uomName;
            break;
          }
        }
        // Fallback to first available UoM or legacy uomName
        if (directPurchaseUom.isEmpty) {
          if (selected.uomTypeTrans != null &&
              selected.uomTypeTrans!.isNotEmpty) {
            directPurchaseUom = selected.uomTypeTrans!.first.uom?.uomName ?? '';
          } else {
            directPurchaseUom = selected.uomName ?? '';
          }
        }
        _items[index]['unit'] = directPurchaseUom.isNotEmpty
            ? directPurchaseUom
            : _items[index]['unit'];
      });
    }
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
    required String? value,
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
        DropdownButtonFormField<String?>(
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
          items: [
            DropdownMenuItem<String?>(value: null, child: Text(placeholder)),
            ...options.map((Map<String, String> option) {
              return DropdownMenuItem<String?>(
                value: option['id'],
                child: Text(option['name']!),
              );
            }).toList(),
          ],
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
    return LoadingWidgets.loadingButton(
      text: _saveButtonText,
      onPressed: _submitForm,
      isLoading: _isSubmitting,
      backgroundColor: AppTheme.primaryColor,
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

    if (_selectedExpenseId.isEmpty) {
      _showErrorSnackBar('Please select expense type');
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

    // Validasi file upload (opsional; jika ada periksa size/tipe)
    if (_purchaseProofFile != null) {
      final name = _purchaseProofFile!.name.toLowerCase();
      final allowed = ['.jpg', '.jpeg', '.png', '.pdf'];
      final isAllowed = allowed.any((ext) => name.endsWith(ext));
      final int sizeBytes = _purchaseProofFile!.size;
      const int maxSize = 5 * 1024 * 1024; // 5MB
      if (!isAllowed) {
        _purchaseProofError = 'File harus JPG/PNG/PDF';
        _showErrorSnackBar(_purchaseProofError!);
        return false;
      }
      if (sizeBytes > maxSize) {
        _purchaseProofError = 'Ukuran file maksimal 5MB';
        _showErrorSnackBar(_purchaseProofError!);
        return false;
      }
      _purchaseProofError = null;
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
          attachmentFile: (!kIsWeb && _purchaseProofFile?.path != null)
              ? File(_purchaseProofFile!.path!)
              : null,
          webAttachmentBytes: (kIsWeb) ? _purchaseProofFile?.bytes : null,
          webAttachmentFilename: (kIsWeb) ? _purchaseProofFile?.name : null,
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
        final result = await DirectPurchaseService.createDirectPurchase(
          purchaseStoreName: _purchaseStoreNameController.text,
          expenseId: _selectedExpenseId,
          details: details,
          notes: _notesController.text,
          attachmentFile: (!kIsWeb && _purchaseProofFile?.path != null)
              ? File(_purchaseProofFile!.path!)
              : null,
          webAttachmentBytes: (kIsWeb) ? _purchaseProofFile?.bytes : null,
          webAttachmentFilename: (kIsWeb) ? _purchaseProofFile?.name : null,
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

  List<Map<String, dynamic>> _prepareDetailsForAPI() {
    return _items.map((item) {
      final quantity = item['qty'].text.isNotEmpty ? item['qty'].text : '0';
      final unitPrice = item['price'].text.isNotEmpty
          ? item['price'].text
          : '0';

      final itemId = (item['itemId'] ?? '').toString().trim();
      return {
        'item_id': itemId.isNotEmpty ? itemId : item['itemName'].text,
        'quantity': int.tryParse(quantity) ?? 0,
        'item_price': double.tryParse(unitPrice) ?? 0.0,
      };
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

  // UI: Upload purchase proof
  Widget _buildPurchaseProofField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Upload Purchase proof',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _purchaseProofController,
          readOnly: true,
          onTap: _pickPurchaseProof,
          decoration: InputDecoration(
            hintText: 'Belum ada file dipilih (JPG/PNG/PDF, max 5MB)',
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
            errorText: _purchaseProofError,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
            suffixIcon: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Pilih file',
                  icon: const Icon(Icons.attach_file),
                  onPressed: _pickPurchaseProof,
                ),
                if (_purchaseProofFile != null)
                  IconButton(
                    tooltip: 'Hapus file',
                    icon: const Icon(Icons.clear, color: Colors.redAccent),
                    onPressed: () {
                      setState(() {
                        _purchaseProofFile = null;
                        _purchaseProofController.text = '';
                        _purchaseProofError = null;
                      });
                    },
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _pickPurchaseProof() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
        withData: kIsWeb, // perlu bytes saat web
      );
      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        // Validasi awal cepat
        final name = file.name.toLowerCase();
        final allowed = ['.jpg', '.jpeg', '.png', '.pdf'];
        final isAllowed = allowed.any((ext) => name.endsWith(ext));
        final int sizeBytes = file.size;
        const int maxSize = 5 * 1024 * 1024;
        if (!isAllowed) {
          setState(() {
            _purchaseProofFile = null;
            _purchaseProofError = 'File harus JPG/PNG/PDF';
            _purchaseProofController.text = '';
          });
          return;
        }
        if (sizeBytes > maxSize) {
          setState(() {
            _purchaseProofFile = null;
            _purchaseProofError = 'Ukuran file maksimal 5MB';
            _purchaseProofController.text = '';
          });
          return;
        }
        setState(() {
          _purchaseProofFile = file;
          _purchaseProofError = null;
          _purchaseProofController.text = file.name;
        });
      }
    } catch (e) {
      _showErrorSnackBar('Gagal memilih file: ${e.toString()}');
    }
  }
}

class _ItemPickerDialog extends StatefulWidget {
  @override
  State<_ItemPickerDialog> createState() => _ItemPickerDialogState();
}

class _ItemPickerDialogState extends State<_ItemPickerDialog> {
  final TextEditingController _search = TextEditingController();
  bool _loading = true;
  String? _error;
  List<ItemModel> _items = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({String? q}) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final res = await ItemService.getItems(search: q, perPage: 20);
    if (!mounted) return;
    if (res['success'] == true) {
      setState(() {
        _items = (res['data'] as List<ItemModel>);
        _loading = false;
      });
    } else {
      setState(() {
        _error = res['message']?.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: SizedBox(
        width: 600,
        height: 520,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.inventory_2_outlined),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Pilih Item',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _search,
                decoration: InputDecoration(
                  hintText: 'Cari nama item...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onSubmitted: (v) => _load(q: v.trim()),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _loading
                  ? LoadingWidgets.loadingState(
                      message: 'Memuat daftar item...',
                      indicatorSize: 40.0,
                      showBackground: false,
                    )
                  : _error != null
                  ? Center(child: Text(_error!))
                  : ListView.separated(
                      itemCount: _items.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, i) {
                        final it = _items[i];
                        return ListTile(
                          title: Text(it.itemName),
                          subtitle: Text(it.uomName ?? '-'),
                          onTap: () => Navigator.pop(context, it),
                        );
                      },
                    ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
