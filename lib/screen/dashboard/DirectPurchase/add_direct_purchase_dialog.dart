import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../../../utils/responsive.dart';
import 'direct_purchase_form_utils.dart';

class AddDirectPurchaseDialog extends StatefulWidget {
  const AddDirectPurchaseDialog({super.key});

  @override
  State<AddDirectPurchaseDialog> createState() => _AddDirectPurchaseDialogState();
}

class _AddDirectPurchaseDialogState extends State<AddDirectPurchaseDialog> {
  final TextEditingController _purchaseDateController = TextEditingController();
  final TextEditingController _supplierController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  String _selectedExpenseType = 'Inventory';
  final List<Map<String, dynamic>> _items = [];
  String? _selectedFileName;

  @override
  void initState() {
    super.initState();
    _purchaseDateController.text = '24/04/2025';
    _addNewItem();
  }

  void _addNewItem() {
    setState(() {
      _items.add({
        'itemName': TextEditingController(),
        'description': TextEditingController(),
        'qty': TextEditingController(),
        'unit': 'PCS',
        'price': TextEditingController(),
      });
    });
  }

  void _removeItem(int index) {
    if (_items.length > 1) {
      setState(() {
        _items[index]['itemName'].dispose();
        _items[index]['description'].dispose();
        _items[index]['qty'].dispose();
        _items[index]['price'].dispose();
        _items.removeAt(index);
      });
    }
  }

  Future<void> _pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'png', 'pdf'],
    );

    if (result != null) {
      setState(() {
        _selectedFileName = result.files.single.name;
      });
    }
  }

  @override
  void dispose() {
    _purchaseDateController.dispose();
    _supplierController.dispose();
    _notesController.dispose();
    for (var item in _items) {
      item['itemName'].dispose();
      item['description'].dispose();
      item['qty'].dispose();
      item['price'].dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isMobile = Responsive.isMobile(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final dialogWidth = isMobile ? screenWidth * 0.95 : 800.0;
    
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(
        horizontal: isMobile ? 10 : 50,
        vertical: isMobile ? 20 : 50,
      ),
      child: Container(
        width: dialogWidth,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.9,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              // ignore: deprecated_member_use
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
            _buildHeader(isMobile),
            
            // Content
            Expanded(
              child: SingleChildScrollView(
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
                    DirectPurchaseFormUtils.buildDropdownField(
                      'Expense Type',
                      _selectedExpenseType,
                      ['Inventory', 'Office Supplies', 'Equipment'],
                      (value) => setState(() => _selectedExpenseType = value!),
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Items Section
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Item',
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
                    
                    // Upload Purchase Proof
                    _buildUploadSection(),
                    
                    const SizedBox(height: 24),
                    
                    // Notes
                    DirectPurchaseFormUtils.buildFormField(
                      'Notes',
                      _notesController,
                      maxLines: 4,
                      hintText: 'Masukkan catatan / remarks',
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Info Message
                    _buildInfoMessage(isMobile),
                  ],
                ),
              ),
            ),
            
            // Footer
            _buildFooter(isMobile),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0xFFE5E7EB)),
        ),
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
              Icons.receipt_long,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Add Direct Purchase',
                  style: TextStyle(
                    fontSize: isMobile ? 18 : 20,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF111827),
                  ),
                ),
                if (!isMobile)
                  const Text(
                    'John Doe',
                    style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFF6B7280),
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close, color: Color(0xFF6B7280)),
          ),
        ],
      ),
    );
  }

  Widget _buildItemRow(Map<String, dynamic> item, int index, bool isMobile) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE5E7EB)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          // Header Row
          if (!isMobile)
            Row(
              children: [
                const Expanded(
                  flex: 2,
                  child: Text(
                    'Item Name',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                ),
                const Expanded(
                  flex: 2,
                  child: Text(
                    'Description',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                ),
                const Expanded(
                  child: Text(
                    'Qty',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                ),
                const Expanded(
                  child: Text(
                    'Unit',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                ),
                const Expanded(
                  child: Text(
                                        'Price',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                ),
                const SizedBox(width: 40),
              ],
            ),
          
          if (!isMobile) const SizedBox(height: 8),
          
          // Input Row
          if (isMobile) ...[
            _buildMobileItemInputs(item, index),
          ] else ...[
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: item['itemName'],
                    decoration: DirectPurchaseFormUtils.getInputDecoration(),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: item['description'],
                    decoration: DirectPurchaseFormUtils.getInputDecoration(),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: item['qty'],
                    decoration: DirectPurchaseFormUtils.getInputDecoration(),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: item['unit'],
                    decoration: DirectPurchaseFormUtils.getInputDecoration(),
                    items: ['PCS', 'KG', 'LITER', 'BOX'].map((String unit) {
                      return DropdownMenuItem<String>(
                        value: unit,
                        child: Text(unit),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        item['unit'] = value!;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: item['price'],
                    decoration: DirectPurchaseFormUtils.getInputDecoration(),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () => _removeItem(index),
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Color(0xFFEF4444),
                    size: 20,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMobileItemInputs(Map<String, dynamic> item, int index) {
    return Column(
      children: [
        Row(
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
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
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
                    decoration: DirectPurchaseFormUtils.getInputDecoration(),
                    items: ['PCS', 'KG', 'LITER', 'BOX'].map((String unit) {
                      return DropdownMenuItem<String>(
                        value: unit,
                        child: Text(unit),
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
      ],
    );
  }

  Widget _buildUploadSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Upload Purchase Proof',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: _pickFile,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFE5E7EB)),
              borderRadius: BorderRadius.circular(8),
              color: const Color(0xFFF9FAFB),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.cloud_upload_outlined,
                  size: 40,
                  color: Color(0xFF6B7280),
                ),
                const SizedBox(height: 8),
                Text(
                  _selectedFileName ?? 'Click to upload or drag and drop',
                  style: TextStyle(
                    fontSize: 14,
                    color: _selectedFileName != null
                        ? const Color(0xFF374151)
                        : const Color(0xFF6B7280),
                    fontWeight: _selectedFileName != null
                        ? FontWeight.w500
                        : FontWeight.normal,
                  ),
                ),
                if (_selectedFileName == null) ...[
                  const SizedBox(height: 4),
                  const Text(
                    'JPG, PNG or PDF (max. 5MB)',
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF9CA3AF),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoMessage(bool isMobile) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF3E8FF),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline,
            color: Color(0xFF7C3AED),
            size: 20,
          ),
          const SizedBox(width: 8),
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

  Widget _buildFooter(bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: Color(0xFFE5E7EB)),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(
              'Close',
              style: TextStyle(
                color: Color(0xFF6B7280),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 12),
          ElevatedButton(
            onPressed: () {
              // Handle form submission
              Navigator.of(context).pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE91E63),
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(
                horizontal: isMobile ? 20 : 24,
                vertical: 12,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              elevation: 0,
            ),
            child: const Text(
              'Add',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}