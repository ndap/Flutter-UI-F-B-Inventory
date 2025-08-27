import 'package:flutter/material.dart';
import 'material_request_form_utils.dart';
import 'widgets/index.dart' as widgets;

class EditMaterialRequestDialog extends StatefulWidget {
  final Map<String, dynamic> materialRequest;

  const EditMaterialRequestDialog({super.key, required this.materialRequest});

  @override
  State<EditMaterialRequestDialog> createState() =>
      _EditMaterialRequestDialogState();
}

class _EditMaterialRequestDialogState extends State<EditMaterialRequestDialog> {
  // Form controllers
  final TextEditingController _requestNoController = TextEditingController();
  final TextEditingController _requestDateController = TextEditingController();
  final TextEditingController _dueDateController = TextEditingController();
  final TextEditingController _outletController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  // Items list
  final List<Map<String, dynamic>> _items = [];
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _initializeForm();
  }

  void _initializeForm() {
    // Populate form with existing data
    _requestNoController.text = widget.materialRequest['docNum'] ?? '';
    _requestDateController.text = widget.materialRequest['date'] ?? '';
    _dueDateController.text = widget.materialRequest['dueDate'] ?? '';
    _outletController.text = widget.materialRequest['outlet'] ?? '';
    _notesController.text = widget.materialRequest['notes'] ?? '';

    // Populate items
    if (widget.materialRequest['items'] != null) {
      for (var item in widget.materialRequest['items']) {
        _items.add({
          'itemCode': item['itemCode'] ?? '',
          'itemName': item['itemName'] ?? '',
          'qtyController': TextEditingController(
            text: item['qty']?.toString() ?? '',
          ),
          'uom': item['uom'] ?? '',
        });
      }
    }

    // Add initial item if no items exist
    if (_items.isEmpty) {
      _items.add({
        'itemCode': '',
        'itemName': '',
        'qtyController': TextEditingController(),
        'uom': '',
      });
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
      });
    });
  }

  void _removeItem(int index) {
    setState(() {
      final item = _items[index];
      (item['qtyController'] as TextEditingController).dispose();
      _items.removeAt(index);
    });
  }

  Future<void> _submitForm() async {
    if (!_validateForm()) return;

    setState(() {
      _isSubmitting = true;
    });

    try {
      // Simulate API call
      await Future.delayed(const Duration(seconds: 2));

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Material request updated successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating material request: ${e.toString()}'),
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

  bool _validateForm() {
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
      ).showSnackBar(const SnackBar(content: Text('Outlet is required')));
      return false;
    }

    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('At least one item is required')),
      );
      return false;
    }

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
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        width: 800,
        height: 600,
        margin: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            // Header
            widgets.MaterialRequestDialogHeader(
              title: 'Edit Material Request',
              subtitle: widget.materialRequest['docNum'] ?? 'MR-000000',
              icon: Icons.edit,
              onClose: () => Navigator.of(context).pop(),
              isMobile: false,
            ),
            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Form fields
                    ...MaterialRequestFormUtils.buildDesktopFormFields(
                      _requestNoController,
                      _requestDateController,
                      _dueDateController,
                      _outletController,
                      _notesController,
                      context,
                    ),
                    const SizedBox(height: 24),
                    // Items section
                    MaterialRequestFormUtils.buildItemsSection(
                      _items,
                      false,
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
              false,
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
