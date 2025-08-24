import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'widgets/index.dart' as widgets;

class AddGRPODialog extends StatefulWidget {
  const AddGRPODialog({super.key});

  @override
  State<AddGRPODialog> createState() => _AddGRPODialogState();
}

class _AddGRPODialogState extends State<AddGRPODialog> {
  final TextEditingController _noPOController = TextEditingController();
  final TextEditingController _noGRPOController = TextEditingController();
  final TextEditingController _receiveDateController = TextEditingController();
  final TextEditingController _shippedByController = TextEditingController();
  final TextEditingController _receiveByController = TextEditingController();
  final TextEditingController _supplierController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  String? _selectedExpenseType;
  final List<Map<String, dynamic>> _items = [];
  String? _selectedFileName;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _receiveDateController.text =
        '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}';
    _items.add({'itemCode': '', 'itemName': '', 'qty': '10', 'unit': 'PCS'});
  }

  @override
  void dispose() {
    _noPOController.dispose();
    _noGRPOController.dispose();
    _receiveDateController.dispose();
    _shippedByController.dispose();
    _receiveByController.dispose();
    _supplierController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _addItem() {
    setState(() {
      _items.add({'itemCode': '', 'itemName': '', 'qty': '10', 'unit': 'PCS'});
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
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'File "${result.files.single.name}" berhasil dipilih',
              ),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Pemilihan file dibatalkan'),
              backgroundColor: Colors.orange,
              duration: Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error memilih file: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
      debugPrint('File picker error: $e');
    }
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
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: Color(0xFFE5E7EB))),
              ),
              child: Row(
                children: [
                  const Text(
                    'Add GRPO',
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
            ),

            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // First Row - NO. PO and NO. GRPO
                    if (isMobile) ...[
                      widgets.GRPOFormField(
                        label: 'NO. PO',
                        controller: _noPOController,
                      ),
                      const SizedBox(height: 16),
                      widgets.GRPOFormField(
                        label: 'NO. GRPO',
                        controller: _noGRPOController,
                      ),
                      const SizedBox(height: 16),
                    ] else ...[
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
                    ],

                    // Second Row - Receive Date and Shipped by
                    if (isMobile) ...[
                      widgets.GRPODateField(
                        label: 'Receive Date',
                        controller: _receiveDateController,
                      ),
                      const SizedBox(height: 16),
                      widgets.GRPOFormField(
                        label: 'Shipped by',
                        controller: _shippedByController,
                      ),
                      const SizedBox(height: 16),
                    ] else ...[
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
                    ],

                    // Third Row - Expense Type and Receive by
                    if (isMobile) ...[
                      widgets.GRPODropdownField(
                        label: 'Expense Type',
                        value: _selectedExpenseType,
                        options: ['Inventory', 'Office Supplies', 'Equipment'],
                        placeholder: 'Select Expense Type',
                        onChanged: (val) =>
                            setState(() => _selectedExpenseType = val),
                      ),
                      const SizedBox(height: 16),
                      widgets.GRPODropdownField(
                        label: 'Receive by',
                        value: _receiveByController.text.isEmpty
                            ? null
                            : _receiveByController.text,
                        options: ['John Doe', 'Jane Smith', 'Mike Johnson'],
                        placeholder: 'Select Receiver',
                        onChanged: (val) => setState(
                          () => _receiveByController.text = val ?? '',
                        ),
                      ),
                      const SizedBox(height: 16),
                    ] else ...[
                      Row(
                        children: [
                          Expanded(
                            child: widgets.GRPODropdownField(
                              label: 'Expense Type',
                              value: _selectedExpenseType,
                              options: [
                                'Inventory',
                                'Office Supplies',
                                'Equipment',
                              ],
                              placeholder: 'Select Expense Type',
                              onChanged: (val) =>
                                  setState(() => _selectedExpenseType = val),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: widgets.GRPODropdownField(
                              label: 'Receive by',
                              value: _receiveByController.text.isEmpty
                                  ? null
                                  : _receiveByController.text,
                              options: [
                                'John Doe',
                                'Jane Smith',
                                'Mike Johnson',
                              ],
                              placeholder: 'Select Receiver',
                              onChanged: (val) => setState(
                                () => _receiveByController.text = val ?? '',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Supplier Field
                    widgets.GRPOFormField(
                      label: 'Supplier',
                      controller: _supplierController,
                      enabled: false,
                    ),
                    const SizedBox(height: 24),

                    // Items Section
                    const Text(
                      'Item',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF374151),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Items Table Header
                    if (!isMobile) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF9FAFB),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFE5E7EB)),
                        ),
                        child: const Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: Text(
                                'Item Code',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ),
                            Expanded(
                              flex: 3,
                              child: Text(
                                'Item Name',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ),
                            Expanded(
                              flex: 1,
                              child: Text(
                                'Qty',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ),
                            Expanded(
                              flex: 1,
                              child: Text(
                                'Unit',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ),
                            SizedBox(width: 48),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],

                    // Items List
                    ..._items.asMap().entries.map((entry) {
                      int index = entry.key;
                      Map<String, dynamic> item = entry.value;
                      return _buildItemRow(index, item, isMobile);
                    }),

                    const SizedBox(height: 16),

                    // Add Item Button
                    TextButton.icon(
                      onPressed: _addItem,
                      icon: const Icon(Icons.add, color: Color(0xFFE91E63)),
                      label: const Text(
                        'Add Item',
                        style: TextStyle(color: Color(0xFFE91E63)),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Upload Packing Slip
                    const Text(
                      'Upload Packing Slip',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF374151),
                      ),
                    ),
                    const SizedBox(height: 8),

                    GestureDetector(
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
                            const Icon(
                              Icons.attach_file,
                              color: Color(0xFF6B7280),
                            ),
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
                    ),

                    const SizedBox(height: 8),
                    const Text(
                      'Supported formats: JPG, PNG, PDF (Max. 5MB)',
                      style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                    ),

                    const SizedBox(height: 24),

                    // Notes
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
                          borderSide: const BorderSide(
                            color: Color(0xFFE5E7EB),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(
                            color: Color(0xFFE5E7EB),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(
                            color: Color(0xFFE91E63),
                          ),
                        ),
                        contentPadding: const EdgeInsets.all(12),
                      ),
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
                      'Close',
                      style: TextStyle(color: Color(0xFF6B7280)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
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
                    child: const Text('Add'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemRow(int index, Map<String, dynamic> item, bool isMobile) {
    if (isMobile) {
      return Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFE5E7EB)),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Row(
              children: [
                const Text(
                  'Item',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF374151),
                  ),
                ),
                const Spacer(),
                if (_items.length > 1)
                  IconButton(
                    onPressed: () => _removeItem(index),
                    icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: item['itemCode'],
              decoration: InputDecoration(
                labelText: 'Item Code',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
              onChanged: (value) {
                setState(() {
                  _items[index]['itemCode'] = value;
                });
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: item['itemName'],
              decoration: InputDecoration(
                labelText: 'Item Name',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
              onChanged: (value) {
                setState(() {
                  _items[index]['itemName'] = value;
                });
              },
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: item['qty'],
                    decoration: InputDecoration(
                      labelText: 'Qty',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                    items: ['10', '20', '30', '40', '50'].map((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      if (newValue != null) {
                        setState(() {
                          _items[index]['qty'] = newValue;
                        });
                      }
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: item['unit'],
                    decoration: InputDecoration(
                      labelText: 'Unit',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                    items: ['PCS', 'KG', 'LITER', 'BOX'].map((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      if (newValue != null) {
                        setState(() {
                          _items[index]['unit'] = newValue;
                        });
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    } else {
      return Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFE5E7EB)),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: TextFormField(
                initialValue: item['itemCode'],
                decoration: InputDecoration(
                  hintText: 'Item Code',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 8,
                  ),
                ),
                onChanged: (value) {
                  setState(() {
                    _items[index]['itemCode'] = value;
                  });
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 3,
              child: TextFormField(
                initialValue: item['itemName'],
                decoration: InputDecoration(
                  hintText: 'Item Name',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 8,
                  ),
                ),
                onChanged: (value) {
                  setState(() {
                    _items[index]['itemName'] = value;
                  });
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 1,
              child: DropdownButtonFormField<String>(
                value: item['qty'],
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 8,
                  ),
                ),
                items: ['10', '20', '30', '40', '50'].map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    setState(() {
                      _items[index]['qty'] = newValue;
                    });
                  }
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 1,
              child: DropdownButtonFormField<String>(
                value: item['unit'],
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 8,
                  ),
                ),
                items: ['PCS', 'KG', 'LITER', 'BOX'].map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    setState(() {
                      _items[index]['unit'] = newValue;
                    });
                  }
                },
              ),
            ),
            const SizedBox(width: 12),
            if (_items.length > 1)
              IconButton(
                onPressed: () => _removeItem(index),
                icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.red[50],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              )
            else
              const SizedBox(width: 48),
          ],
        ),
      );
    }
  }
}
