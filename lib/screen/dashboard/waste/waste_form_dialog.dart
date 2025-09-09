import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'waste_form_utils.dart';
import '../../../models/waste.dart' as model;
import '../../../services/waste_service.dart';
import '../../../widgets/itemRow/waste_item_form_row.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class WasteFormDialog extends StatefulWidget {
  final model.Waste? initialData;
  const WasteFormDialog({super.key, this.initialData});

  @override
  State<WasteFormDialog> createState() => _WasteFormDialogState();
}

class _WasteFormDialogState extends State<WasteFormDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // Controllers
  final TextEditingController _noDocController = TextEditingController();
  final TextEditingController _wasteDateController = TextEditingController();
  final TextEditingController _preparedByController = TextEditingController();
  final TextEditingController _remarksController = TextEditingController();

  // File upload
  PlatformFile? _selectedFile;
  bool _isUploading = false;
  bool _isSubmitting = false;

  // Items for custom row widget
  final List<Map<String, dynamic>> _items = [];

  @override
  void initState() {
    super.initState();

    if (widget.initialData != null) {
      final data = widget.initialData!;
      _noDocController.text = data.wasteId;
      _wasteDateController.text = data.wasteDate;
      _preparedByController.text = data.createdBy.fullName;
      _remarksController.text = data.remarks;
      _items.clear();
      if (data.wasteDetails.isNotEmpty) {
        for (final it in data.wasteDetails) {
          _items.add({
            'itemId': it.item.itemId,
            'itemName': it.item.itemName,
            'qty': it.quantity,
            'uom': (it.item.uomTypeTrans != null && it.item.uomTypeTrans!.isNotEmpty)
                ? it.item.uomTypeTrans!.first.uom?.uomName ?? 'PCS'
                : 'PCS',
            'description': it.wasteReason?.wasteName ?? '',
          });
        }
      }
    } else {
      _wasteDateController.text = DateTime.now().toString().split(' ')[0];
      // start with empty items, no dummy
    }

    // Prefill current user to Prepared by
    _prefillCurrentUser();
  }

  Future<void> _prefillCurrentUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userString = prefs.getString('user');
      if (userString != null) {
        final userData = json.decode(userString);
        final user = userData['user'] ?? userData;
        final name =
            (user['name'] ?? user['full_name'] ?? user['username'] ?? '')
                .toString();
        if (name.isNotEmpty && mounted) {
          setState(() {
            _preparedByController.text = name;
          });
        }
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _noDocController.dispose();
    _wasteDateController.dispose();
    _preparedByController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    setState(() {
      _isUploading = true;
    });

    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
        allowMultiple: false,
      );

      if (result != null) {
        PlatformFile file = result.files.first;

        // Check file size (max 5MB)
        if (file.size <= 5 * 1024 * 1024) {
          setState(() {
            _selectedFile = file;
          });
        } else {
          _showErrorSnackBar('File size must be less than 5MB');
        }
      }
    } catch (e) {
      _showErrorSnackBar('Error picking file: $e');
    } finally {
      setState(() {
        _isUploading = false;
      });
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _addItem() {
    setState(() {
      _items.add({
        'itemId': '',
        'itemName': '',
        'qty': '',
        'uom': 'PCS',
        'description': '',
      });
    });
  }

  void _removeItem(int index) {
    setState(() {
      _items.removeAt(index);
    });
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    final payload = {
      'waste_number': _noDocController.text.trim(),
      'waste_date': _wasteDateController.text.trim(),
      'prepared_by': _preparedByController.text.trim(),
      'remarks': _remarksController.text.trim(),
      'items': _items
          .map(
            (e) => {
              'item_code': (e['itemId'] ?? '').toString(),
              'item_name': (e['itemName'] ?? '').toString(),
              'quantity':
                  int.tryParse((e['qty'] ?? '').toString()) ??
                  (e['qty'] is int ? e['qty'] as int : 0),
              'unit': (e['uom'] ?? '').toString(),
              'reason': (e['description'] ?? e['notes'] ?? '').toString(),
            },
          )
          .toList(),
    };

    try {
      setState(() {
        _isSubmitting = true;
      });
      if (widget.initialData == null) {
        await WasteService.createWaste(payload);
      } else {
        await WasteService.updateWaste(
          widget.initialData!.wasteId,
          payload,
        );
      }
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      _showErrorSnackBar('Gagal menyimpan: $e');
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
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: Container(
        width: 800.0,
        height: MediaQuery.of(context).size.height * 0.9,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          children: [
            // Header
            WasteFormUtils.buildDialogHeader(
              title: widget.initialData == null
                  ? 'Add New Waste'
                  : 'Edit Waste',
              onClose: () => Navigator.of(context).pop(),
            ),

            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // No. Doc and Waste Date Row
                      Row(
                        children: [
                          Expanded(
                            child: WasteFormUtils.buildTextField(
                              label: 'No. Doc',
                              controller: _noDocController,
                              isRequired: true,
                              enabled: false,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: WasteFormUtils.buildDateField(
                              label: 'Waste Date',
                              controller: _wasteDateController,
                              context: context,
                              isRequired: true,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Prepared by
                      WasteFormUtils.buildTextField(
                        label: 'Prepared by',
                        controller: _preparedByController,
                        isRequired: true,
                        enabled: false,
                      ),
                      const SizedBox(height: 24),

                      // Item Section (custom)
                      WasteItemFormSection(
                        title: 'Items',
                        onAddItem: _addItem,
                        children: [
                          const WasteItemFormHeader(),
                          ..._items.asMap().entries.map((entry) {
                            final index = entry.key;
                            final item = entry.value;
                            return WasteItemFormRow(
                              index: index,
                              item: item,
                              onDelete: () => _removeItem(index),
                              onUnitChanged: (val) {
                                setState(() {
                                  item['uom'] = val;
                                });
                              },
                              onItemNameChanged: (val) {
                                setState(() {
                                  item['itemName'] = val;
                                });
                              },
                              onDescriptionChanged: (val) {
                                setState(() {
                                  item['description'] = val;
                                });
                              },
                              onQtyChanged: (val) {
                                setState(() {
                                  item['qty'] = val;
                                });
                              },
                            );
                          }),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // Upload File Section
                      WasteFormUtils.buildFileUploadSection(
                        selectedFile: _selectedFile,
                        isUploading: _isUploading,
                        onPickFile: _pickFile,
                        onRemoveFile: () {
                          setState(() {
                            _selectedFile = null;
                          });
                        },
                      ),

                      const SizedBox(height: 24),

                      // Remarks Section
                      WasteFormUtils.buildTextField(
                        label: 'Remarks',
                        controller: _remarksController,
                        maxLines: 3,
                        hintText: 'Tambahkan catatan (opsional)',
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Footer
            WasteFormUtils.buildDialogFooter(
              onCancel: () => Navigator.of(context).pop(),
              onSubmit: _submitForm,
              submitLabel: widget.initialData == null ? 'Submit' : 'Update',
              isSubmitting: _isSubmitting,
            ),
          ],
        ),
      ),
    );
  }
}
