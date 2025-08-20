import 'package:flutter/material.dart';
import 'material_request_form_utils.dart';
import '../../../services/material_request_service.dart';
import '../../../services/item_service.dart';

class AddMaterialRequestDialog extends StatefulWidget {
  const AddMaterialRequestDialog({super.key});

  @override
  State<AddMaterialRequestDialog> createState() =>
      _AddMaterialRequestDialogState();
}

class _AddMaterialRequestDialogState extends State<AddMaterialRequestDialog> {
  final TextEditingController _requestDateController = TextEditingController();
  final TextEditingController _dueDateController = TextEditingController();
  final TextEditingController _requestReasonController =
      TextEditingController();

  final List<Map<String, dynamic>> _items = [
    {'itemCode': '', 'itemName': '', 'qty': '', 'unit': ''},
  ];

  List<Map<String, dynamic>> _availableItems = [];
  bool _isLoading = false;
  bool _isSubmitting = false;
  bool _isDraftSubmitting = false;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    // Set default dates to current date and 7 days from now
    final now = DateTime.now();
    _requestDateController.text =
        '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}';

    final dueDate = now.add(const Duration(days: 7));
    _dueDateController.text =
        '${dueDate.day.toString().padLeft(2, '0')}/${dueDate.month.toString().padLeft(2, '0')}/${dueDate.year}';

    _loadItems();
  }

  Future<void> _loadItems() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final items = await ItemService.getItems();
      print('Loaded ${items.length} items from API');
      if (items.isNotEmpty) {
        print('Sample item: ${items.first}');
        print('Available item codes: ${items.map((e) => e['code']).toList()}');
        print('Available item names: ${items.map((e) => e['name']).toList()}');
      }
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

    // Validate request reason
    if (_requestReasonController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Request reason is required'),
          backgroundColor: Colors.red,
        ),
      );
      return false;
    }

    // Validate items
    for (int i = 0; i < _items.length; i++) {
      final item = _items[i];
      if (item['itemCode'].toString().isEmpty ||
          item['qty'].toString().isEmpty ||
          double.tryParse(item['qty'].toString()) == null ||
          double.parse(item['qty'].toString()) <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Please fill all fields for item ${i + 1} with valid quantity',
            ),
            backgroundColor: Colors.red,
          ),
        );
        return false;
      }
    }

    return true;
  }

  Future<void> _submitForm() async {
    if (!_validateForm()) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      // Prepare items data
      final List<Map<String, dynamic>> itemsData = _items.map((item) {
        return {
          'item_id': int.tryParse(item['itemCode']) ?? 0,
          'item_code': item['itemCode'],
          'item_name': item['itemName'],
          'item_qty': int.parse(item['qty'].toString()),
          'unit': item['unit'],
        };
      }).toList();

      // Prepare request data
      final requestData = {
        'requested_date': _requestDateController.text,
        'due_date': _dueDateController.text,
        'reason': _requestReasonController.text.trim(),
        'items': itemsData,
      };

      print('DEBUG: Sending request data: $requestData');
      print('DEBUG: Items data: $itemsData');

      await MaterialRequestService.createMaterialRequest(requestData);

      if (mounted) {
        Navigator.of(context).pop(true); // Return true to indicate success
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Material request created successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error creating material request: $e'),
            backgroundColor: Colors.red,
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

  Future<void> _submitDraftForm() async {
    if (!_validateForm()) {
      return;
    }

    setState(() {
      _isDraftSubmitting = true;
    });

    try {
      // Prepare items data
      final List<Map<String, dynamic>> itemsData = _items.map((item) {
        return {
          'item_id': int.tryParse(item['itemCode']) ?? 0,
          'item_code': item['itemCode'],
          'item_name': item['itemName'],
          'item_qty': int.parse(item['qty'].toString()),
          'unit': item['unit'],
        };
      }).toList();

      // Prepare request data
      final requestData = {
        'requested_date': _requestDateController.text,
        'due_date': _dueDateController.text,
        'reason': _requestReasonController.text.trim(),
        'items': itemsData,
      };

      print('DEBUG: Sending draft request data: $requestData');
      print('DEBUG: Items data: $itemsData');

      await MaterialRequestService.createMaterialRequestDraft(requestData);

      if (mounted) {
        Navigator.of(context).pop(true); // Return true to indicate success
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Material request saved as draft successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving material request as draft: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isDraftSubmitting = false;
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
                      'Add New Material Request',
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

                            // Debug info (remove in production)
                            if (_availableItems.isNotEmpty) ...[
                              const SizedBox(height: 16),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: Colors.grey.shade300,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Debug Info:',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                    Text(
                                      'Available Items: ${_availableItems.length}',
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                    Text(
                                      'Item Codes: ${_availableItems.take(5).map((e) => e['code']).toList()}',
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                    Text(
                                      'Item Names: ${_availableItems.take(5).map((e) => e['name']).toList()}',
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),
                            ],

                            const SizedBox(height: 24),

                            // Request Reason
                            MaterialRequestFormUtils.buildRequestReasonField(
                              _requestReasonController,
                            ),

                            const SizedBox(height: 24),

                            // Info Message
                            MaterialRequestFormUtils.buildInfoMessage(isMobile),
                          ],
                        ),
                      ),
                    ),

                    // Footer
                    MaterialRequestFormUtils.buildDialogFooter(
                      context,
                      _submitForm,
                      isSubmitting: _isSubmitting,
                      onDraftPressed: _submitDraftForm,
                      isDraftSubmitting: _isDraftSubmitting,
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
