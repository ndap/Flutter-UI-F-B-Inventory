import 'package:flutter/material.dart';
import 'package:haus/utils/responsive.dart';
import 'package:haus/screen/dashboard/material_request/material_request_form_utils.dart';
import 'package:haus/screen/dashboard/material_request/widgets/index.dart'
    as widgets;

class EditMaterialRequestDialog extends StatefulWidget {
  final Map<String, dynamic> materialRequest;

  const EditMaterialRequestDialog({super.key, required this.materialRequest});

  @override
  State<EditMaterialRequestDialog> createState() =>
      _EditMaterialRequestDialogState();
}

class _EditMaterialRequestDialogState extends State<EditMaterialRequestDialog> {
  final TextEditingController _requestNoController = TextEditingController();
  final TextEditingController _requestDateController = TextEditingController();
  final TextEditingController _dueDateController = TextEditingController();
  final TextEditingController _outletController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  final List<Map<String, dynamic>> _items = [];
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _initializeForm();
  }

  void _initializeForm() {
    // Initialize form with existing data
    _requestNoController.text = widget.materialRequest['docNum'] ?? '';
    _requestDateController.text = widget.materialRequest['date'] ?? '';
    _dueDateController.text = widget.materialRequest['dueDate'] ?? '';
    _outletController.text = widget.materialRequest['outlet'] ?? '';
    _notesController.text = widget.materialRequest['notes'] ?? '';

    // Initialize items
    if (widget.materialRequest['items'] != null) {
      for (var item in widget.materialRequest['items']) {
        _items.add({
          'itemCode': item['itemCode'] ?? '',
          'itemName': item['itemName'] ?? '',
          'qtyController': TextEditingController(
            text: (item['qty'] ?? '').toString(),
          ),
          'uom': item['uom'] ?? '',
          'notesController': TextEditingController(text: item['notes'] ?? ''),
        });
      }
    }

    // Ensure at least one item exists
    if (_items.isEmpty) {
      _addItem();
    }
  }

  @override
  void dispose() {
    _requestNoController.dispose();
    _requestDateController.dispose();
    _dueDateController.dispose();
    _outletController.dispose();
    _notesController.dispose();
    for (var item in _items) {
      item['qtyController']?.dispose();
      item['notesController']?.dispose();
    }
    super.dispose();
  }

  void _addItem() {
    setState(() {
      _items.add({
        'itemCode': '',
        'itemName': '',
        'qtyController': TextEditingController(),
        'uom': '',
        'notesController': TextEditingController(),
      });
    });
  }

  void _removeItem(int index) {
    if (_items.length > 1) {
      setState(() {
        final item = _items.removeAt(index);
        item['qtyController']?.dispose();
        item['notesController']?.dispose();
      });
    }
  }

  Future<void> _submitForm() async {
    if (!_validateForm()) return;

    setState(() => _isSubmitting = true);

    try {
      // TODO: Implement form submission for editing
      await Future.delayed(const Duration(seconds: 2)); // Simulate API call

      if (mounted) {
        Navigator.of(context).pop(true); // Return true to indicate success
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Material request updated successfully'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  bool _validateForm() {
    // Basic validation
    if (_requestNoController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Request number is required')),
      );
      return false;
    }

    if (_requestDateController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Request date is required')));
      return false;
    }

    if (_dueDateController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Due date is required')));
      return false;
    }

    if (_outletController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Outlet/Store is required')));
      return false;
    }

    // Validate items
    for (int i = 0; i < _items.length; i++) {
      final item = _items[i];
      if (item['itemCode']?.toString().trim().isEmpty ?? true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Item code is required for item ${i + 1}')),
        );
        return false;
      }

      if (item['itemName']?.toString().trim().isEmpty ?? true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Item name is required for item ${i + 1}')),
        );
        return false;
      }

      if (item['qtyController']?.text.trim().isEmpty ?? true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Quantity is required for item ${i + 1}')),
        );
        return false;
      }

      if (item['uom']?.toString().trim().isEmpty ?? true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Unit is required for item ${i + 1}')),
        );
        return false;
      }
    }

    return true;
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);

    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        width: isMobile ? double.infinity : 800,
        height: isMobile ? double.infinity : 600,
        margin: isMobile ? EdgeInsets.zero : const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: isMobile ? null : BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            // Header
            widgets.MaterialRequestDialogHeader(
              title: 'Edit Material Request',
              subtitle: widget.materialRequest['docNum'] ?? 'MR-000000',
              icon: Icons.edit,
              onClose: () => Navigator.of(context).pop(),
              isMobile: isMobile,
            ),
            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(isMobile ? 16 : 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Form fields
                    if (isMobile) ...[
                      ...MaterialRequestFormUtils.buildMobileFormFields(
                        _requestNoController,
                        _requestDateController,
                        _dueDateController,
                        _outletController,
                        _notesController,
                        context,
                      ),
                    ] else ...[
                      ...MaterialRequestFormUtils.buildDesktopFormFields(
                        _requestNoController,
                        _requestDateController,
                        _dueDateController,
                        _outletController,
                        _notesController,
                        context,
                      ),
                    ],
                    const SizedBox(height: 24),
                    // Items section
                    MaterialRequestFormUtils.buildItemsSection(
                      _items,
                      isMobile,
                      _removeItem,
                      _addItem,
                    ),
                  ],
                ),
              ),
            ),
            // Actions
            MaterialRequestFormUtils.buildDialogActions(
              context,
              isMobile,
              () => Navigator.of(context).pop(),
              _submitForm,
              null,
              _isSubmitting,
            ),
          ],
        ),
      ),
    );
  }
}
