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
    {
      'itemCode': '',
      'itemName': '',
      'qty': '',
      'unit': '',
    },
  ];

  List<Map<String, dynamic>> _availableItems = [];
  bool _isLoading = false;
  bool _isSubmitting = false;
  bool _isDraftSubmitting = false;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    // Set default dates
    _requestDateController.text = '15/03/2024';
    _dueDateController.text = '20/03/2025';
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
            content: Text('Please fill all fields for item ${i + 1} with valid quantity'),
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
          'item_code': item['itemCode'],
          'item_qty': int.parse(item['qty'].toString()),
        };
      }).toList();

      // Prepare request data
      final requestData = {
        'due_date': _dueDateController.text,
        'request_reason': _requestReasonController.text.trim(),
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
          'item_code': item['itemCode'],
          'item_qty': int.parse(item['qty'].toString()),
        };
      }).toList();

      // Prepare request data
      final requestData = {
        'due_date': _dueDateController.text,
        'request_reason': _requestReasonController.text.trim(),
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

                            // Items Section
                            MaterialRequestFormUtils.buildItemsSection(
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