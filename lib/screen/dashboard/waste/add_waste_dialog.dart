import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import '../../../utils/responsive.dart';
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
  List<WasteItem> _wasteItems = [];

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

  final List<String> _uomOptions = [
    'PCS',
    'KG',
    'GRAM',
    'LITER',
    'ML',
  ];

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
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('File size must be less than 5MB'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error picking file: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isUploading = false;
      });
    }
  }

  void _removeFile() {
    setState(() {
      _selectedFile = null;
    });
  }

  void _addNewItem() {
    setState(() {
      _wasteItems.add(
        WasteItem(
          itemCode: 'BV-001',
          itemName: 'Bubuk Vanilla',
          qty: 1,
          uom: 'PCS',
          notes: 'Expired',
        ),
      );
    });
  }

  void _removeItem(int index) {
    if (_wasteItems.length > 1) {
      setState(() {
        _wasteItems.removeAt(index);
      });
    }
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      // Create waste data object
      final wasteData = {
        'noDoc': _noDocController.text,
        'wasteDate': _wasteDateController.text,
        'preparedBy': _preparedByController.text,
        'items': _wasteItems
            .map(
              (item) => {
                'itemCode': item.itemCode,
                'itemName': item.itemName,
                'qty': item.qty,
                'uom': item.uom,
                'notes': item.notes,
              },
            )
            .toList(),
        'remarks': _remarksController.text,
        'hasFile': _selectedFile != null,
        'fileName': _selectedFile?.name,
        'fileSize': _selectedFile?.size,
        'fileExtension': _selectedFile?.extension,
      };

      // Handle form submission - Here you would normally send data to API

      Navigator.of(context).pop();

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _selectedFile != null
                ? 'Waste record added successfully with file: ${_selectedFile!.name}'
                : 'Waste record added successfully',
          ),
          backgroundColor: const Color(0xFF16A34A),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isMobile = Responsive.isMobile(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final dialogWidth = isMobile ? screenWidth * 0.95 : 800.0;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.all(isMobile ? 12 : 20),
      child: Container(
        width: dialogWidth,
        height: isMobile
            ? MediaQuery.of(context).size.height * 0.92
            : MediaQuery.of(context).size.height * 0.9,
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
              isMobile: isMobile,
              title: 'Add New Waste',
              onClose: () => Navigator.of(context).pop(),
            ),

            // Form Content
            Expanded(
              child: Container(
                color: Colors.white,
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(isMobile ? 16 : 24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // No. Doc and Waste Date Row
                        if (isMobile) ...[
                          WasteFormUtils.buildTextField(
                            label: 'No. Doc',
                            controller: _noDocController,
                            isRequired: true,
                          ),
                          const SizedBox(height: 16),
                          WasteFormUtils.buildDateField(
                          label: 'Waste Date',
                          controller: _wasteDateController,
                          context: context,
                          isRequired: true,
                        ),
                          const SizedBox(height: 16),
                        ] else ...[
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
                        ],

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
                          isMobile: isMobile,
                          onAddItem: _addNewItem,
                          onRemoveItem: _removeItem,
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
                          onRemoveFile: _removeFile,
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
            ),

            // Footer
            WasteFormUtils.buildDialogFooter(
              isMobile: isMobile,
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