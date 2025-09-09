import 'package:flutter/material.dart';
import 'material_request_form_utils.dart';
import 'widgets/index.dart' as widgets;
import '../../../services/material_request_service.dart';
import '../../../services/authService/auth_service.dart';
import '../../../services/masterDataService/item_service.dart';
import '../../../models/item.dart';
import '../../../widgets/itemRow/material_request_item_form_row.dart';
import '../../../widgets/itemRow/material_request_item_form_header.dart';

class MaterialRequestFormDialog extends StatefulWidget {
  final Map<String, dynamic>? materialRequest;

  const MaterialRequestFormDialog({super.key, this.materialRequest});

  // Getter untuk menentukan mode dialog
  bool get isEditMode => materialRequest != null;

  @override
  State<MaterialRequestFormDialog> createState() =>
      _MaterialRequestFormDialogState();
}

class _MaterialRequestFormDialogState extends State<MaterialRequestFormDialog> {
  // Form controllers
  final TextEditingController _requestDateController = TextEditingController();
  final TextEditingController _dueDateController = TextEditingController();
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
    if (widget.isEditMode) {
      // Edit mode: populate from existing data
      final mr = widget.materialRequest!;

      // Format date properly for display
      String requestDate = mr['date']?.toString() ?? '';
      String dueDate = mr['dueDate']?.toString() ?? '';

      // Convert date format if needed (from DD/MM/YYYY to YYYY-MM-DD)
      if (requestDate.isNotEmpty && requestDate.contains('/')) {
        final parts = requestDate.split('/');
        if (parts.length == 3) {
          requestDate =
              '${parts[2]}-${parts[1].padLeft(2, '0')}-${parts[0].padLeft(2, '0')}';
        }
      }
      if (dueDate.isNotEmpty && dueDate.contains('/')) {
        final parts = dueDate.split('/');
        if (parts.length == 3) {
          dueDate =
              '${parts[2]}-${parts[1].padLeft(2, '0')}-${parts[0].padLeft(2, '0')}';
        }
      }

      _requestDateController.text = requestDate;
      _dueDateController.text = dueDate;
      _notesController.text = mr['notes']?.toString() ?? '';

      if (mr['items'] is List) {
        for (final item in (mr['items'] as List)) {
          _items.add({
            'itemCode': item['itemCode']?.toString() ?? '',
            'itemName': item['itemName']?.toString() ?? '',
            'qtyController': TextEditingController(
              text: item['qty']?.toString() ?? '',
            ),
            'uom': item['uom']?.toString() ?? '',
            'item_id': item['itemCode']?.toString() ?? '',
          });
        }
      }

      if (_items.isEmpty) {
        _items.add({
          'itemCode': '',
          'itemName': '',
          'qtyController': TextEditingController(),
          'uom': '',
          'item_id': '',
        });
      }
    } else {
      // Add mode: set defaults
      final now = DateTime.now();
      final formattedDate =
          '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
      _requestDateController.text = formattedDate;
      _dueDateController.text = formattedDate;

      _items.add({
        'itemCode': '',
        'itemName': '',
        'qtyController': TextEditingController(),
        'uom': '',
        'item_id': '',
      });
    }
  }

  @override
  void dispose() {
    _requestDateController.dispose();
    _dueDateController.dispose();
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
        'item_id': '',
      });
    });
  }

  Future<bool> _validateItemsWithServer() async {
    // Periksa tiap item ke server untuk memastikan punya UoM & Transaction Type
    final uniqueIds = _items
        .map(
          (e) =>
              (e['item_id']?.toString().isNotEmpty == true
                      ? e['item_id']
                      : e['itemCode'])
                  ?.toString(),
        )
        .whereType<String>()
        .where((id) => id.isNotEmpty)
        .toSet()
        .toList();

    for (final id in uniqueIds) {
      final res = await ItemService.getItemById(id);
      if (res['success'] == true && res['data'] is ItemModel) {
        final item = res['data'] as ItemModel;
        if (!(item.hasUomConfig && item.hasTransactionType)) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Item $id belum memiliki konfigurasi UoM dan Transaction Type',
                ),
                backgroundColor: Colors.orange,
              ),
            );
          }
          return false;
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Gagal memeriksa item $id: ${res['message'] ?? 'Unknown error'}',
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
        return false;
      }
    }

    return true;
  }

  Future<void> _submitForm() async {
    if (!_validateForm()) return;

    setState(() {
      _isSubmitting = true;
    });

    try {
      // Server-side fallback validation for item config
      final ok = await _validateItemsWithServer();
      if (!ok) {
        setState(() => _isSubmitting = false);
        return;
      }

      final token = await AuthService.getValidToken();
      if (token == null) throw Exception('Token tidak valid');

      final service = MaterialRequestService(token);

      // Build details payload sesuai API: [{ item_id, quantity }]
      final details = _items.map((e) {
        final qtyText = (e['qtyController'] as TextEditingController).text;
        final qty = int.tryParse(qtyText) ?? 0;
        final id = e['item_id']?.toString().isNotEmpty == true
            ? e['item_id']
            : e['itemCode'];
        return {'item_id': id, 'quantity': qty};
      }).toList();

      final requestedDate = DateTime.parse(_requestDateController.text);
      final dueDate = DateTime.parse(_dueDateController.text);

      if (widget.isEditMode) {
        // Edit mode - update existing material request
        await service.update(
          id: widget.materialRequest!['id']?.toString() ?? '',
          requestedDate: requestedDate,
          dueDate: dueDate,
          reason: _notesController.text.trim(),
          details: details,
        );
      } else {
        // Create mode - create new material request
        await service.create(
          requestedDate: requestedDate,
          dueDate: dueDate,
          reason: _notesController.text.trim(),
          details: details,
        );
      }

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Material request created successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error creating material request: ${e.toString()}'),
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
    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('At least one item is required')),
      );
      return false;
    }

    for (int i = 0; i < _items.length; i++) {
      final item = _items[i];

      final itemId = (item['item_id']?.toString().isNotEmpty == true)
          ? item['item_id']
          : item['itemCode'];
      if (itemId == null || itemId.toString().trim().isEmpty) {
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

      if (int.tryParse(item['qtyController']?.text ?? '') == null ||
          int.parse(item['qtyController']!.text) <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Quantity must be > 0 for item ${i + 1}')),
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
            MaterialRequestFormUtils.buildDialogHeader(
              context,
              widget.isEditMode
                  ? 'Edit Material Request'
                  : 'Add New Material Request',
            ),
            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Form fields in clean grid
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            children: [
                              ...MaterialRequestFormUtils.buildDesktopFormFields(
                                _requestDateController,
                                _dueDateController,
                                context,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    // Items section
                    MaterialRequestFormUtils.buildItemsSection(
                      _items,
                      false,
                      _addItem,
                    ),
                    const SizedBox(height: 24),
                    // Request reason at the bottom
                    widgets.MaterialRequestTextAreaField(
                      label: 'Request Reason',
                      controller: _notesController,
                      hintText: 'Enter request reason',
                      maxLines: 3,
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0F9FF),
                        border: Border.all(color: const Color(0xFF0EA5E9)),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Icon(
                            Icons.info_outline,
                            color: Color(0xFF0EA5E9),
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Request will require approval from the area manager and supply chain before being processed',
                              style: TextStyle(
                                color: Color(0xFF0EA5E9),
                                fontWeight: FontWeight.w500,
                                height: 1.3,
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
