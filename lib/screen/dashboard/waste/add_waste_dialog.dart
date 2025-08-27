import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'waste_form_utils.dart';

class AddWasteDialog extends StatefulWidget {
  const AddWasteDialog({super.key});

  @override
  State<AddWasteDialog> createState() => _AddWasteDialogState();
}

class _AddWasteDialogState extends State<AddWasteDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // Controllers
  final TextEditingController _noDocController = TextEditingController();
  final TextEditingController _wasteDateController = TextEditingController();
  final TextEditingController _preparedByController = TextEditingController();
  final TextEditingController _remarksController = TextEditingController();

  // File upload
  PlatformFile? _selectedFile;
  bool _isUploading = false;

  // Waste items
  final List<WasteItem> _wasteItems = [];

  // Sample data
  final List<String> _itemCodes = [
    'BV-001',
    'BV-002',
    'BV-003',
    'BV-004',
    'BV-005',
  ];

  final List<String> _itemNames = [
    'Bubuk Vanilla',
    'Bubuk Coklat',
    'Gula Pasir',
    'Tepung Terigu',
    'Mentega',
  ];

  final List<String> _uomOptions = ['PCS', 'KG', 'GRAM', 'LITER', 'ML'];

  @override
  void initState() {
    super.initState();

    // Initialize with current date
    _wasteDateController.text = DateTime.now().toString().split(' ')[0];

    // Initialize with one item
    _wasteItems.add(
      WasteItem(
        itemCode: 'BV-001',
        itemName: 'Bubuk Vanilla',
        qty: 1,
        uom: 'PCS',
        notes: 'Expired',
      ),
    );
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

  void _addWasteItem() {
    setState(() {
      _wasteItems.add(
        WasteItem(
          itemCode: 'BV-001',
          itemName: 'Bubuk Vanilla',
          qty: 1,
          uom: 'PCS',
          notes: '',
        ),
      );
    });
  }

  void _removeWasteItem(int index) {
    if (_wasteItems.length > 1) {
      setState(() {
        _wasteItems.removeAt(index);
      });
    }
  }

  void _updateWasteItem(int index, WasteItem item) {
    setState(() {
      _wasteItems[index] = item;
    });
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      // Handle form submission
      Navigator.of(context).pop();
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
              title: 'Add New Waste',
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
                      ),
                      const SizedBox(height: 24),

                      // Item Section
                      WasteFormUtils.buildItemSection(
                        wasteItems: _wasteItems,
                        itemCodes: _itemCodes,
                        itemNames: _itemNames,
                        uomOptions: _uomOptions,
                        onAddItem: _addWasteItem,
                        onRemoveItem: _removeWasteItem,
                        onItemChanged: (index, item) {
                          setState(() {
                            _wasteItems[index] = item;
                          });
                        },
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
            ),
          ],
        ),
      ),
    );
  }
}

class WasteItem {
  String itemCode;
  String itemName;
  int qty;
  String uom;
  String notes;

  WasteItem({
    required this.itemCode,
    required this.itemName,
    required this.qty,
    required this.uom,
    required this.notes,
  });
}
