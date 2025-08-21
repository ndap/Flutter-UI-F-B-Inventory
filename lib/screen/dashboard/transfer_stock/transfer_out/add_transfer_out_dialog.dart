import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'transfer_out_form_utils.dart';

class AddTransferOutDialog extends StatefulWidget {
  final bool isMobile;

  const AddTransferOutDialog({super.key, required this.isMobile});

  @override
  State<AddTransferOutDialog> createState() => _AddTransferOutDialogState();
}

class _AddTransferOutDialogState extends State<AddTransferOutDialog> {
  // Form controllers
  final TextEditingController _transferNumberController =
      TextEditingController();
  final TextEditingController _transferDateController = TextEditingController();
  final TextEditingController _sourceLocationController =
      TextEditingController();
  final TextEditingController _destinationLocationController =
      TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  // Item list for form
  final List<Map<String, dynamic>> _formItems = [];

  // File picker state
  final List<PlatformFile> _uploadedFiles = [];
  bool _isPickingFile = false;

  @override
  void dispose() {
    _transferNumberController.dispose();
    _transferDateController.dispose();
    _sourceLocationController.dispose();
    _destinationLocationController.dispose();
    _notesController.dispose();

    // Dispose item controllers
    for (var item in _formItems) {
      item['qtyController']?.dispose();
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      backgroundColor: Colors.white,
      child: Container(
        width: widget.isMobile ? MediaQuery.of(context).size.width * 0.95 : 800,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.9,
          maxWidth: widget.isMobile
              ? MediaQuery.of(context).size.width * 0.95
              : 800,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: EdgeInsets.all(widget.isMobile ? 16 : 24),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: Color(0xFFF1F5F9))),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Add Transfer Out',
                    style: TextStyle(
                      fontSize: widget.isMobile ? 18 : 20,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF111827),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, color: Color(0xFF6B7280)),
                  ),
                ],
              ),
            ),

            // Form Content
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(widget.isMobile ? 12 : 24),
                child: _buildTransferOutForm(),
              ),
            ),

            // Footer Buttons
            Container(
              padding: EdgeInsets.all(widget.isMobile ? 16 : 24),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: Color(0xFFF1F5F9))),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text(
                      'Close',
                      style: TextStyle(
                        color: Color(0xFF6B7280),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _handleCreateTransferOut,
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
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Create'),
                        if (_uploadedFiles.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.attach_file,
                                  size: 12,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  '${_uploadedFiles.length}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransferOutForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Top Row - Transfer Number and Date
        if (widget.isMobile) ...[
          TransferOutFormUtils.buildFormField(
            label: 'No. Transfer Out',
            child: TransferOutFormUtils.buildDropdownField(
              _transferNumberController.text,
              ['TO-2024-0125', 'TO-2024-0126', 'TO-2024-0127'],
              (value) {
                setState(() {
                  _transferNumberController.text = value!;
                });
              },
              placeholder: 'Select transfer number',
            ),
          ),
          const SizedBox(height: 16),
          TransferOutFormUtils.buildFormField(
            label: 'Transfer Date',
            child: TransferOutFormUtils.buildDateField(
              context,
              _transferDateController,
            ),
          ),
        ] else ...[
          Row(
            children: [
              Expanded(
                child: TransferOutFormUtils.buildFormField(
                  label: 'No. Transfer Out',
                  child: TransferOutFormUtils.buildDropdownField(
                    _transferNumberController.text,
                    ['TO-2024-0125', 'TO-2024-0126', 'TO-2024-0127'],
                    (value) {
                      setState(() {
                        _transferNumberController.text = value!;
                      });
                    },
                    placeholder: 'Select transfer number',
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TransferOutFormUtils.buildFormField(
                  label: 'Transfer Date',
                  child: TransferOutFormUtils.buildDateField(
                    context,
                    _transferDateController,
                  ),
                ),
              ),
            ],
          ),
        ],

        const SizedBox(height: 16),

        // Location Row
        if (widget.isMobile) ...[
          TransferOutFormUtils.buildFormField(
            label: 'Source Location',
            child: TransferOutFormUtils.buildDropdownField(
              _sourceLocationController.text,
              [
                'HAUS Jakarta',
                'HAUS Senopati',
                'HAUS Kemang',
                'HAUS Tangerang',
              ],
              (value) {
                setState(() {
                  _sourceLocationController.text = value!;
                });
              },
              placeholder: 'Select source location',
            ),
          ),
          const SizedBox(height: 16),
          TransferOutFormUtils.buildFormField(
            label: 'Destination Location',
            child: TransferOutFormUtils.buildDropdownField(
              _destinationLocationController.text,
              [
                'HAUS Tangerang',
                'HAUS Jakarta',
                'HAUS Senopati',
                'HAUS Kemang',
              ],
              (value) {
                setState(() {
                  _destinationLocationController.text = value!;
                });
              },
              placeholder: 'Select destination location',
            ),
          ),
        ] else ...[
          Row(
            children: [
              Expanded(
                child: TransferOutFormUtils.buildFormField(
                  label: 'Source Location',
                  child: TransferOutFormUtils.buildDropdownField(
                    _sourceLocationController.text,
                    [
                      'HAUS Jakarta',
                      'HAUS Senopati',
                      'HAUS Kemang',
                      'HAUS Tangerang',
                    ],
                    (value) {
                      setState(() {
                        _sourceLocationController.text = value!;
                      });
                    },
                    placeholder: 'Select source location',
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TransferOutFormUtils.buildFormField(
                  label: 'Destination Location',
                  child: TransferOutFormUtils.buildDropdownField(
                    _destinationLocationController.text,
                    [
                      'HAUS Tangerang',
                      'HAUS Jakarta',
                      'HAUS Senopati',
                      'HAUS Kemang',
                    ],
                    (value) {
                      setState(() {
                        _destinationLocationController.text = value!;
                      });
                    },
                    placeholder: 'Select destination location',
                  ),
                ),
              ),
            ],
          ),
        ],

        const SizedBox(height: 24),

        // Items Section
        TransferOutFormUtils.buildFormField(
          label: 'Item',
          child: Column(
            children: [
              // Item List
              ..._formItems.asMap().entries.map((entry) {
                int index = entry.key;
                Map<String, dynamic> item = entry.value;
                return TransferOutFormUtils.buildItemRow(
                  item,
                  index,
                  widget.isMobile,
                  (fn) => setState(fn),
                  () {
                    setState(() {
                      _formItems.removeAt(index);
                    });
                  },
                );
              }),

              // Add Item Button
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () {
                    setState(() {
                      _formItems.add({
                        'itemName': '',
                        'qty': 0,
                        'unit': '',
                        'qtyController': TextEditingController(),
                      });
                    });
                  },
                  icon: const Icon(Icons.add, color: Color(0xFFE91E63)),
                  label: const Text(
                    'Add Item',
                    style: TextStyle(color: Color(0xFFE91E63)),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // Upload File Section
        TransferOutFormUtils.buildFormField(
          label: _uploadedFiles.isEmpty ? 'Upload File' : 'Add More Files',
          child: TransferOutFormUtils.buildFileUploadSection(
            _uploadedFiles,
            _isPickingFile,
            _pickFile,
          ),
        ),

        const SizedBox(height: 24),

        // Notes Section
        TransferOutFormUtils.buildFormField(
          label: 'Notes',
          child: TextField(
            controller: _notesController,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: 'Enter notes / remarks',
              hintStyle: const TextStyle(color: Color(0xFF9CA3AF)),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(
                  color: Color(0xFFE5E7EB),
                  width: 1,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(
                  color: Color(0xFFE5E7EB),
                  width: 1,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(
                  color: Color(0xFFE91E63),
                  width: 2,
                ),
              ),
              contentPadding: const EdgeInsets.all(12),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _pickFile() async {
    if (_isPickingFile) return;

    setState(() {
      _isPickingFile = true;
    });

    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
        allowMultiple: true,
      );

      if (result != null) {
        setState(() {
          _uploadedFiles.addAll(result.files);
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '${result.files.length} file${result.files.length > 1 ? 's' : ''} added successfully!',
              ),
              backgroundColor: const Color(0xFF10B981),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error selecting file: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() {
        _isPickingFile = false;
      });
    }
  }

  void _handleCreateTransferOut() {
    // Handle create action
    Navigator.of(context).pop();

    // Show success message
    String fileInfo = '';
    if (_uploadedFiles.isNotEmpty) {
      fileInfo =
          ' with ${_uploadedFiles.length} file${_uploadedFiles.length > 1 ? 's' : ''}';
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text('Transfer Out created successfully$fileInfo!'),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF10B981),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}
