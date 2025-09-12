import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../../../../config/theme_config.dart';
import 'transfer_out_form_utils.dart';
import '../../../../services/transfer_out_service.dart';
import '../../../../services/masterDataService/item_service.dart';
import '../../../../models/item.dart';

class AddTransferOutDialog extends StatefulWidget {
  final VoidCallback? onCreated;
  const AddTransferOutDialog({super.key, this.onCreated});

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
  bool _submitting = false;

  // Item list for form
  final List<Map<String, dynamic>> _formItems = [];

  // File picker state
  final List<PlatformFile> _uploadedFiles = [];
  bool _isPickingFile = false;
  // Catalog items from API
  List<ItemModel> _catalogItems = [];
  List<String> _itemOptions = [];
  final Map<String, String> _itemNameToId = {};
  List<String> _itemCodeOptions = [];
  final Map<String, String> _itemCodeToId = {};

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
  void initState() {
    super.initState();
    // Default one row visible
    _formItems.add({
      'itemId': 0,
      'itemName': '',
      'qty': 0,
      'unit': 'PCS',
      'qtyController': TextEditingController(),
    });
    _loadItemOptions();
  }

  Future<void> _loadItemOptions() async {
    try {
      final res = await ItemService.getItems(perPage: 200, sortBy: 'item_name', sortOrder: 'asc');
      if (res['success'] == true) {
        final items = (res['data'] as List<ItemModel>);
        setState(() {
          _catalogItems = items;
          _itemOptions = items.map((e) => e.itemName).toList();
          _itemNameToId.clear();
          for (final it in items) {
            _itemNameToId[it.itemName] = it.itemId;
          }
          _itemCodeOptions = items.map((e) => (e.itemCode ?? '')).where((e) => e.isNotEmpty).toList();
          _itemCodeToId.clear();
          for (final it in items) {
            final code = (it.itemCode ?? '').toString();
            if (code.isNotEmpty) _itemCodeToId[code] = it.itemId;
          }
        });
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(40),
      child: Container(
        width: 800,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.9,
          maxWidth: 800,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF000000).withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Stack(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildHeader(),
                _buildContent(),
                _buildFooter(),
              ],
            ),
            if (_submitting)
              Container(
                color: Colors.white.withOpacity(0.8),
                child: const Center(
                  child: SizedBox(
                    width: 32,
                    height: 32,
                    child: CircularProgressIndicator(strokeWidth: 3),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFE5E7EB))),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppTheme.primaryColor,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryColor.withOpacity(0.25),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(Icons.add, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 12),
          const Text(
            'Add Transfer Out',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF111827),
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close, color: Color(0xFF64748B)),
            style: IconButton.styleFrom(
              backgroundColor: const Color(0xFFF1F5F9),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return Expanded(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildBasicInfo(),
            const SizedBox(height: 24),
            _buildItemsSection(),
            const SizedBox(height: 24),
            _buildUploadSection(),
            const SizedBox(height: 24),
            _buildNotesSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildBasicInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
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
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TransferOutFormUtils.buildFormField(
                label: 'Source Location',
                child: TransferOutFormUtils.buildDropdownField(
                  _sourceLocationController.text,
                  const ['1','2','3'],
                  (value) {
                    setState(() {
                      _sourceLocationController.text = value ?? '';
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
                  const ['4','5','6'],
                  (value) {
                    setState(() {
                      _destinationLocationController.text = value ?? '';
                    });
                  },
                  placeholder: 'Select destination location',
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildItemsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Items',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 8),
        TransferOutFormUtils.buildItemsHeader(),
        const SizedBox(height: 8),
        ..._formItems.asMap().entries.map((entry) {
          int index = entry.key;
          Map<String, dynamic> item = entry.value;
          return TransferOutFormUtils.buildItemRow(
            item,
            index,
            (fn) => setState(fn),
            () {
              setState(() {
                _formItems.removeAt(index);
              });
            },
            availableItemNames: _itemOptions,
            availableItemCodes: _itemCodeOptions,
            onItemChanged: (name) {
              final id = _itemNameToId[name ?? ''];
              final itm = _catalogItems.firstWhere(
                (e) => e.itemName == (name ?? ''),
                orElse: () => ItemModel(itemId: '', itemName: ''),
              );
              setState(() {
                item['itemId'] = int.tryParse(id ?? '0') ?? 0;
                item['itemCode'] = (itm.itemCode ?? '').toString();
                // Optionally auto set UoM if available
                final uom = itm.getUomNameForTransactionType('transfer_out') ?? itm.uomName;
                if (uom != null && uom.isNotEmpty) {
                  item['unit'] = uom;
                }
              });
            },
            onItemCodeChanged: (code) {
              final id = _itemCodeToId[code ?? ''];
              final itm = _catalogItems.firstWhere(
                (e) => (e.itemCode ?? '') == (code ?? ''),
                orElse: () => ItemModel(itemId: '', itemName: ''),
              );
              setState(() {
                item['itemId'] = int.tryParse(id ?? '0') ?? 0;
                item['itemName'] = itm.itemName;
                item['itemCode'] = (itm.itemCode ?? '').toString();
                final uom = itm.getUomNameForTransactionType('transfer_out') ?? itm.uomName;
                if (uom != null && uom.isNotEmpty) {
                  item['unit'] = uom;
                }
              });
            },
          );
        }),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () {
              setState(() {
                _formItems.add({
                  'itemId': 0,
                  'itemName': '',
                  'qty': 0,
                  'unit': 'PCS',
                  'qtyController': TextEditingController(),
                });
              });
            },
            icon: Icon(Icons.add, color: AppTheme.primaryColor),
            label: Text('Add Item', style: TextStyle(color: AppTheme.primaryColor)),
          ),
        ),
      ],
    );
  }

  Widget _buildUploadSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header with label + pill add button
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Upload Purchase proof',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF374151),
              ),
            ),
            ElevatedButton.icon(
              onPressed: _isPickingFile ? null : _pickFile,
              icon: const Icon(Icons.video_file_outlined, size: 14),
              label: const Text('Tambah File'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                shape: const StadiumBorder(),
                textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        // Placeholder area when no files
        if (_uploadedFiles.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Icon(Icons.image_outlined, size: 32, color: Color(0xFF9CA3AF)),
                SizedBox(height: 8),
                Text('Belum ada file dipilih', style: TextStyle(color: Color(0xFF6B7280))),
                SizedBox(height: 6),
                Text(
                  'Format yang didukung: JPG, JPEG, PNG (max 5MB per file)',
                  style: TextStyle(fontSize: 12, color: Color(0xFF9CA3AF)),
                ),
              ],
            ),
          ),
        if (_uploadedFiles.isNotEmpty) ...[
          const SizedBox(height: 12),
          Row(
            children: [
              const Text(
                'Jumlah File',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Text(
                  '${_uploadedFiles.length}',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
            ),
            constraints: const BoxConstraints(maxHeight: 240),
            child: Scrollbar(
              thumbVisibility: true,
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: _uploadedFiles.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, i) {
                  final file = _uploadedFiles[i];
                  final ext = (file.extension ?? '').toUpperCase();
                  return InkWell(
                    onTap: () => _showPreview(file),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      child: Row(
                        children: [
                          Icon(
                            _iconForExt(ext.toLowerCase()),
                            size: 18,
                            color: const Color(0xFF64748B),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              file.name,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 13, color: Color(0xFF374151)),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            ext.isNotEmpty ? '.$ext' : '',
                            style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            tooltip: 'Remove',
                            onPressed: () {
                              setState(() => _uploadedFiles.removeAt(i));
                            },
                            icon: const Icon(Icons.delete_outline, color: Color(0xFFEF4444), size: 20),
                          )
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildNotesSection() {
    return TransferOutFormUtils.buildFormField(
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
            borderSide: BorderSide(color: AppTheme.primaryColor, width: 2),
          ),
          contentPadding: const EdgeInsets.all(12),
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0xFFE5E7EB))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TextButton(
            onPressed: _submitting ? null : () => Navigator.of(context).pop(),
            child: const Text('Close', style: TextStyle(color: Color(0xFF6B7280))),
          ),
          const SizedBox(width: 12),
          ElevatedButton(
            onPressed: _submitting ? null : _handleCreateTransferOut,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: _submitting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                  )
                : const Text('Create'),
          ),
        ],
      ),
    );
  }

  Widget _buildTransferOutForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Top Row - Transfer Number and Date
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

        const SizedBox(height: 16),

        // Location Row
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
                  icon: Icon(Icons.add, color: AppTheme.primaryColor),
                  label: Text(
                    'Add Item',
                    style: TextStyle(color: AppTheme.primaryColor),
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
                borderSide: BorderSide(color: AppTheme.primaryColor, width: 2),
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
        withData: true,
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
              backgroundColor: AppTheme.primaryColor,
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

  void _showPreview(PlatformFile file) {
    final ext = (file.extension ?? '').toLowerCase();
    if (ext == 'jpg' || ext == 'jpeg' || ext == 'png') {
      showDialog(
        context: context,
        builder: (_) => Dialog(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 800, maxHeight: 600),
            color: Colors.black,
            child: InteractiveViewer(
              child: file.bytes != null
                  ? Image.memory(file.bytes!, fit: BoxFit.contain)
                  : (file.path != null
                      ? Image.asset(file.path!, fit: BoxFit.contain)
                      : const Center(child: Text('No preview'))),
            ),
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Preview tersedia untuk gambar JPG/PNG')),
      );
    }
  }

  IconData _iconForExt(String ext) {
    switch (ext) {
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'jpg':
      case 'jpeg':
      case 'png':
        return Icons.image;
      default:
        return Icons.insert_drive_file;
    }
  }

  Future<void> _handleCreateTransferOut() async {
    if (_submitting) return;
    setState(() => _submitting = true);

    try {
      // Build payload for API
      final details = _formItems
          .map<Map<String, dynamic>>((it) => {
                'item_id': it['itemId'] ?? 0,
                'transfer_qty': it['qty'] ?? 0,
              })
          .where((m) => (m['item_id'] ?? 0) != 0 && (m['transfer_qty'] ?? 0) > 0)
          .toList();

      if (details.isEmpty) {
        throw Exception('Please add at least one item with quantity.');
      }

      // Convert date to backend expected format if needed (assume dd/MM/yyyy from UI)
      String transferDate = _transferDateController.text;
      if (transferDate.contains('/')) {
        final parts = transferDate.split('/');
        if (parts.length == 3) {
          transferDate = '${parts[2]}-${parts[1].padLeft(2, '0')}-${parts[0].padLeft(2, '0')}';
        }
      }

      final sourceId = int.tryParse(_sourceLocationController.text) ?? 0;
      final destId = int.tryParse(_destinationLocationController.text) ?? 0;
      if (sourceId == 0 || destId == 0) {
        throw Exception('Please select valid source and destination locations.');
      }

      // Call service
      final service = TransferOutService();
      await service.create(
        transferDate: transferDate,
        sourceLocationId: sourceId,
        destinationLocationId: destId,
        notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
        details: details,
      );

      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Transfer Out created successfully'),
          backgroundColor: Color(0xFF10B981),
        ),
      );
      widget.onCreated?.call();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to create: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }
}
