import 'package:flutter/material.dart';
import 'material_request_form_utils.dart';
import '../../../services/material_request_service.dart';
import '../../../services/item_service.dart';
import '../../../models/material_request.dart';

class EditMaterialRequestDialog extends StatefulWidget {
  final MaterialRequest materialRequest;

  const EditMaterialRequestDialog({super.key, required this.materialRequest});

  @override
  State<EditMaterialRequestDialog> createState() =>
      _EditMaterialRequestDialogState();
}

class _EditMaterialRequestDialogState extends State<EditMaterialRequestDialog> {
  final TextEditingController _requestDateController = TextEditingController();
  final TextEditingController _dueDateController = TextEditingController();
  final TextEditingController _requestReasonController =
      TextEditingController();

  late List<Map<String, dynamic>> _items;

  List<Map<String, dynamic>> _availableItems = [];
  bool _isLoading = false;
  bool _isSubmitting = false;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _initializeData();
    _loadItems();
  }

  void _initializeData() {
    try {
      // Initialize form controllers with existing data
      _requestDateController.text = widget.materialRequest.requestDate;
      _dueDateController.text = widget.materialRequest.dueDate;
      _requestReasonController.text = widget.materialRequest.requestReason ?? '';

      // Initialize items with existing data dengan null safety
      _items = widget.materialRequest.items.map((item) {
        return {
          'itemCode': item.itemCode,
          'itemName': item.itemName,
          'qty': (item.itemQty).toString(),
          'unit': item.unit,
        };
      }).toList();

      // Add at least one item if none exist
      if (_items.isEmpty) {
        _items.add({'itemCode': '', 'itemName': '', 'qty': '1', 'unit': 'PCS'});
      }
    } catch (e) {
      print('DEBUG EditMaterialRequestDialog: Error initializing data: $e');
      // Fallback initialization
      _items = [{'itemCode': '', 'itemName': '', 'qty': '1', 'unit': 'PCS'}];
    }
  }

  Future<void> _loadItems() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final items = await ItemService.getItems();
      setState(() {
        _availableItems = items;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading items: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _requestDateController.dispose();
    _dueDateController.dispose();
    _requestReasonController.dispose();
    super.dispose();
  }

  void _addItem() {
    setState(() {
      _items.add({'itemCode': '', 'itemName': '', 'qty': '', 'unit': 'PCS'});
    });
  }

  void _removeItem(int index) {
    if (_items.length > 1) {
      setState(() {
        _items.removeAt(index);
      });
    }
  }

  bool _validateForm() {
    if (!_formKey.currentState!.validate()) {
      return false;
    }

    if (_dueDateController.text.isEmpty) {
      _showErrorSnackBar('Please select a due date');
      return false;
    }

    if (_requestReasonController.text.trim().isEmpty) {
      _showErrorSnackBar('Please enter a request reason');
      return false;
    }

    // Validasi items dengan lebih detail
    for (int i = 0; i < _items.length; i++) {
      final item = _items[i];
      
      if (item['itemCode'] == null || item['itemCode'].toString().isEmpty) {
        _showErrorSnackBar('Please select item code for item ${i + 1}');
        return false;
      }
      
      if (item['itemName'] == null || item['itemName'].toString().isEmpty) {
        _showErrorSnackBar('Please select item name for item ${i + 1}');
        return false;
      }
      
      if (item['qty'] == null || item['qty'].toString().isEmpty) {
        _showErrorSnackBar('Please enter quantity for item ${i + 1}');
        return false;
      }
      
      // Validasi quantity adalah angka yang valid
      final qtyString = item['qty'].toString();
      final qty = int.tryParse(qtyString);
      if (qty == null || qty <= 0) {
        _showErrorSnackBar('Please enter a valid quantity for item ${i + 1}');
        return false;
      }
      
      if (item['unit'] == null || item['unit'].toString().isEmpty) {
        _showErrorSnackBar('Please select unit for item ${i + 1}');
        return false;
      }
    }

    return true;
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  Future<void> _submitForm() async {
    if (!_validateForm()) {
      return;
    }
  
    setState(() {
      _isSubmitting = true;
    });
  
    try {
      // Prepare items data dengan error handling yang lebih baik
      final List<Map<String, dynamic>> itemsData = [];
      
      for (var item in _items) {
        try {
          // Validasi dan parsing yang lebih aman
          final itemCode = item['itemCode']?.toString() ?? '';
          final itemName = item['itemName']?.toString() ?? '';
          final qtyString = item['qty']?.toString() ?? '0';
          final unit = item['unit']?.toString() ?? 'PCS';
          
          // Parse item_id dengan validasi
          int itemId = 0;
          if (itemCode.isNotEmpty) {
            itemId = int.tryParse(itemCode) ?? 0;
          }
          
          // Parse quantity dengan validasi
          int quantity = 0;
          if (qtyString.isNotEmpty) {
            quantity = int.tryParse(qtyString) ?? 0;
          }
          
          if (quantity <= 0) {
            throw Exception('Invalid quantity for item: $itemName');
          }
          
          itemsData.add({
            'item_id': itemId,
            'item_code': itemCode,
            'item_name': itemName,
            'item_qty': quantity,
            'unit': unit,
          });
        } catch (e) {
          throw Exception('Error processing item data: $e');
        }
      }
  
      // Validasi bahwa ada item yang valid
      if (itemsData.isEmpty) {
        throw Exception('No valid items to submit');
      }
  
      // Update material request
     await MaterialRequestService.updateMaterialRequest(
        widget.materialRequest.id,
        {
          'requested_date': widget.materialRequest.requestDate,
          'due_date': _dueDateController.text,
          'reason': _requestReasonController.text.trim(),
          'details': itemsData,
        },
      );
  
      if (mounted) {
        Navigator.of(context).pop(true); // Return true to indicate success
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Material request updated and submitted successfully',
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      print('DEBUG EditMaterialRequestDialog: Error updating material request: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating material request: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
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
        child: _isLoading
            ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Loading items...'),
                  ],
                ),
              )
            : Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header
                    MaterialRequestFormUtils.buildDialogHeader(
                      context,
                      'Edit Material Request',
                    ),

                    // Content
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Date Fields Row
                            MaterialRequestFormUtils.buildDateFields(
                              isMobile,
                              _requestDateController,
                              _dueDateController,
                              context,
                            ),

                            const SizedBox(height: 24),

                            // Items Section with loading state
                            _isLoading
                                ? Container(
                                    padding: const EdgeInsets.all(24),
                                    child: const Center(
                                      child: Column(
                                        children: [
                                          CircularProgressIndicator(
                                            color: Color(0xFFE91E63),
                                          ),
                                          SizedBox(height: 16),
                                          Text(
                                            'Loading items data...',
                                            style: TextStyle(
                                              color: Color(0xFF6B7280),
                                              fontSize: 14,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                : MaterialRequestFormUtils.buildItemsSection(
                                    isMobile,
                                    _items,
                                    _addItem,
                                    _removeItem,
                                    setState,
                                    availableItems: _availableItems,
                                  ),

                            const SizedBox(height: 24),

                            // Request Reason
                            MaterialRequestFormUtils.buildRequestReasonField(
                              _requestReasonController,
                            ),

                            const SizedBox(height: 24),

                            // Info Message
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF0F4FF),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: const Color(0xFFE0E7FF),
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.info_outline,
                                    color: Color(0xFF6366F1),
                                    size: 20,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      'Setelah menyimpan perubahan, status material request akan berubah menjadi "Pending" dan memerlukan persetujuan.',
                                      style: TextStyle(
                                        color: const Color(0xFF6366F1),
                                        fontSize: isMobile ? 12 : 14,
                                      ),
                                    ),
                                  ),
                                ],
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
                              style: TextStyle(color: Color(0xFF6B7280)),
                            ),
                          ),
                          const SizedBox(width: 12),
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
                                    width: 16,
                                    height: 16,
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
}
