import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../../../config/theme_config.dart';
import '../../../widgets/itemRow/grpo_item_form_row.dart';
import 'widgets/index.dart' as widgets;
import '../../../services/masterDataService/expense_service.dart';
import '../../../models/expense.dart';
import '../../../models/grpo.dart';

class GRPOFormDialog extends StatefulWidget {
  final PurchaseOrder? purchaseOrder; // null => add, not null => edit

  const GRPOFormDialog({super.key, this.purchaseOrder});

  @override
  State<GRPOFormDialog> createState() => _GRPOFormDialogState();
}

class _GRPOFormDialogState extends State<GRPOFormDialog> {
  final TextEditingController _noPOController = TextEditingController();
  final TextEditingController _noGRPOController = TextEditingController();
  final TextEditingController _receiveDateController = TextEditingController();
  final TextEditingController _shippedByController = TextEditingController();
  final TextEditingController _receiveByController = TextEditingController();
  final TextEditingController _supplierController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  // Expense Type (API)
  String _selectedExpenseId = '';
  List<ExpenseModel> _expenses = [];
  bool _loadingExpenses = true;
  String? _expenseError;

  final List<Map<String, dynamic>> _items = [];
  String? _selectedFileName;

  bool get _isEditMode => widget.purchaseOrder != null;
  String get _dialogTitle => _isEditMode ? 'Edit GRPO' : 'Add GRPO';
  String get _primaryButtonText => _isEditMode ? 'Update' : 'Add';

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  void _initializeData() {
    if (_isEditMode) {
      final po = widget.purchaseOrder!;
      _noPOController.text = po.noPo;
      // Asumsi format tanggal sumber ISO8601, tampilkan dd/MM/yyyy
      try {
        final dt = DateTime.parse(po.date);
        _receiveDateController.text =
            '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
      } catch (_) {
        _receiveDateController.text = po.date;
      }
      _shippedByController.text = po.shipper ?? '';
      _receiveByController.text = '';
      _supplierController.text = po.supplier;
    } else {
      final now = DateTime.now();
      _receiveDateController.text =
          '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}';
    }
    _items.add({
      'itemId': '',
      'itemName': '',
      'description': '',
      'qty': '1',
      'unit': 'PCS',
      'price': '',
    });
    _loadExpenses();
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

  @override
  void dispose() {
    _disposeControllers();
    super.dispose();
  }

  void _disposeControllers() {
    _noPOController.dispose();
    _noGRPOController.dispose();
    _receiveDateController.dispose();
    _shippedByController.dispose();
    _receiveByController.dispose();
    _supplierController.dispose();
    _notesController.dispose();
  }

  void _addItem() {
    setState(() {
      _items.add({
        'itemId': '',
        'itemName': '',
        'description': '',
        'qty': '1',
        'unit': 'PCS',
        'price': '',
      });
    });
  }

  void _removeItem(int index) {
    if (_items.length > 1) {
      setState(() {
        _items.removeAt(index);
      });
    }
  }

  Future<void> _pickFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'png', 'pdf'],
        allowMultiple: false,
      );

      if (result != null && result.files.isNotEmpty) {
        setState(() {
          _selectedFileName = result.files.single.name;
        });

        if (mounted) {
          _showSuccessSnackBar(
            'File "${result.files.single.name}" berhasil dipilih',
          );
        }
      } else {
        if (mounted) {
          _showWarningSnackBar('Pemilihan file dibatalkan');
        }
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar('Error memilih file: $e');
      }
    }
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showWarningSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.orange,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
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
          Text(
            _dialogTitle,
            style: TextStyle(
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
            _buildFileUploadSection(),
            const SizedBox(height: 24),
            _buildNotesSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildBasicInfo() {
    return Column(
      children: [
        // First Row - NO. PO and NO. GRPO
        Row(
          children: [
            Expanded(
              child: widgets.GRPOFormField(
                label: 'NO. PO',
                controller: _noPOController,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: widgets.GRPOFormField(
                label: 'NO. GRPO',
                controller: _noGRPOController,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Second Row - Receive Date and Shipped by
        Row(
          children: [
            Expanded(
              child: widgets.GRPODateField(
                label: 'Receive Date',
                controller: _receiveDateController,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: widgets.GRPOFormField(
                label: 'Shipped by',
                controller: _shippedByController,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Third Row - Receive by only (Expense dipindah ke section sendiri)
        Row(
          children: [
            Expanded(
              child: widgets.GRPODropdownField(
                label: 'Receive by',
                value: _receiveByController.text.isEmpty
                    ? null
                    : _receiveByController.text,
                options: ['John Doe', 'Jane Smith', 'Mike Johnson'],
                placeholder: 'Select Receiver',
                onChanged: (val) =>
                    setState(() => _receiveByController.text = val ?? ''),
              ),
            ),
            const SizedBox(width: 16),
            const Expanded(child: SizedBox()),
          ],
        ),
        const SizedBox(height: 16),

        // Supplier Field
        widgets.GRPOFormField(
          label: 'Supplier',
          controller: _supplierController,
          enabled: false,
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
    return GRPOItemFormSection(
      title: 'Item',
      onAddItem: _addItem,
      children: [
        const GRPOItemFormHeader(),
        const SizedBox(height: 8),
        ..._items.asMap().entries.map((entry) {
          int index = entry.key;
          Map<String, dynamic> item = entry.value;
          return GRPOItemFormRow(
            index: index,
            item: item,
            onDelete: _items.length > 1 ? () => _removeItem(index) : null,
            showDeleteButton: _items.length > 1,
            onUnitChanged: (String? newValue) {
              if (newValue != null) {
                setState(() {
                  _items[index]['unit'] = newValue;
                });
              }
            },
            onItemNameChanged: (value) {
              setState(() {
                _items[index]['itemName'] = value;
              });
            },
            onDescriptionChanged: (value) {
              setState(() {
                _items[index]['description'] = value;
              });
            },
            onQtyChanged: (value) {
              setState(() {
                _items[index]['qty'] = value;
              });
            },
            onPriceChanged: (value) {
              setState(() {
                _items[index]['price'] = value;
              });
            },
          );
        }),
      ],
    );
  }

  Widget _buildFileUploadSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Upload Packing Slip',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 8),
        _buildFileUploadField(),
        const SizedBox(height: 8),
        const Text(
          'Supported formats: JPG, PNG, PDF (Max. 5MB)',
          style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
        ),
      ],
    );
  }

  Widget _buildFileUploadField() {
    return GestureDetector(
      onTap: _pickFile,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFE5E7EB)),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            const Icon(Icons.attach_file, color: Color(0xFF6B7280)),
            const SizedBox(width: 8),
            Text(
              _selectedFileName ?? 'Choose File...',
              style: TextStyle(
                color: _selectedFileName != null
                    ? const Color(0xFF374151)
                    : const Color(0xFF9CA3AF),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Notes',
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
            hintText: 'Masukan catatan / remarks',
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
          _buildAddButton(),
        ],
      ),
    );
  }

  Widget _buildCancelButton() {
    return TextButton(
      onPressed: () => Navigator.of(context).pop(),
      child: const Text('Close', style: TextStyle(color: Color(0xFF6B7280))),
    );
  }

  Widget _buildAddButton() {
    return ElevatedButton(
      onPressed: () {
        Navigator.of(context).pop();
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child: Text(_primaryButtonText),
    );
  }
}
