import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import 'add_waste_dialog.dart';

class WasteFormUtils {
  // Constants
  static const double spacing = 16.0;
  static const double borderRadius = 8.0;
  static const Color primaryColor = Color(0xFFE91E63);
  static const Color borderColor = Color(0xFFE5E7EB);
  static const Color fillColor = Color(0xFFF9FAFB);
  static const Color textColor = Color(0xFF374151);
  static const Color hintColor = Color(0xFF6B7280);

  // Build dialog header
  static Widget buildDialogHeader({
    required bool isMobile,
    required String title,
    required VoidCallback onClose,
  }) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
        border: Border(
          bottom: BorderSide(color: borderColor, width: 1),
        ),
      ),
      child: Row(
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: isMobile ? 18 : 20,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF111827),
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: onClose,
            icon: const Icon(Icons.close, color: hintColor),
            style: IconButton.styleFrom(
              backgroundColor: const Color(0xFFF3F4F6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(borderRadius),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Build dialog footer
  static Widget buildDialogFooter({
    required bool isMobile,
    required VoidCallback onCancel,
    required VoidCallback onSubmit,
  }) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(16),
          bottomRight: Radius.circular(16),
        ),
        border: Border(
          top: BorderSide(color: borderColor, width: 1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          OutlinedButton(
            onPressed: onCancel,
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: borderColor),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(borderRadius),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: const Text(
              'Cancel',
              style: TextStyle(color: hintColor),
            ),
          ),
          const SizedBox(width: 12),
          ElevatedButton(
            onPressed: onSubmit,
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(borderRadius),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              elevation: 0,
            ),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  // Build text field
  static Widget buildTextField({
    required String label,
    required TextEditingController controller,
    bool isRequired = false,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: textColor,
            ),
            children: isRequired
                ? [
                    const TextSpan(
                      text: ' *',
                      style: TextStyle(color: Colors.red),
                    ),
                  ]
                : [],
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          validator: isRequired
              ? (value) {
                  if (value == null || value.isEmpty) {
                    return '$label is required';
                  }
                  return null;
                }
              : null,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(borderRadius),
              borderSide: const BorderSide(color: borderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(borderRadius),
              borderSide: const BorderSide(color: primaryColor),
            ),
            contentPadding: const EdgeInsets.all(12),
            filled: true,
            fillColor: fillColor,
          ),
        ),
      ],
    );
  }

  // Build date field
  static Widget buildDateField({
    required String label,
    required TextEditingController controller,
    required BuildContext context,
    bool isRequired = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: textColor,
            ),
            children: isRequired
                ? [
                    const TextSpan(
                      text: ' *',
                      style: TextStyle(color: Colors.red),
                    ),
                  ]
                : [],
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          readOnly: true,
          validator: isRequired
              ? (value) {
                  if (value == null || value.isEmpty) {
                    return '$label is required';
                  }
                  return null;
                }
              : null,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(borderRadius),
              borderSide: const BorderSide(color: borderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(borderRadius),
              borderSide: const BorderSide(color: primaryColor),
            ),
            contentPadding: const EdgeInsets.all(12),
            filled: true,
            fillColor: fillColor,
            suffixIcon: const Icon(Icons.calendar_today, color: hintColor),
          ),
          onTap: () async {
            final DateTime? picked = await showDatePicker(
              context: context,
              initialDate: controller.text.isNotEmpty
                  ? DateTime.tryParse(controller.text.split(' ')[0]) ??
                      DateTime.now()
                  : DateTime.now(),
              firstDate: DateTime(2000),
              lastDate: DateTime(2101),
            );
            if (picked != null) {
              controller.text = picked.toString().split(' ')[0];
            }
          },
        ),
      ],
    );
  }

  // Build dropdown field
  static Widget buildDropdownField({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: textColor,
          ),
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          value: value,
          isExpanded: true,
          items: items.map((String item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(
                item,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 14),
              ),
            );
          }).toList(),
          onChanged: onChanged,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(borderRadius),
              borderSide: const BorderSide(color: borderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(borderRadius),
              borderSide: const BorderSide(color: primaryColor),
            ),
            contentPadding: const EdgeInsets.all(12),
            filled: true,
            fillColor: fillColor,
          ),
        ),
      ],
    );
  }

  // Build number field
  static Widget buildNumberField({
    required String label,
    required int value,
    required ValueChanged<int> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: textColor,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          initialValue: value.toString(),
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(borderRadius),
              borderSide: const BorderSide(color: borderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(borderRadius),
              borderSide: const BorderSide(color: primaryColor),
            ),
            contentPadding: const EdgeInsets.all(12),
            filled: true,
            fillColor: fillColor,
          ),
          onChanged: (value) {
            final intValue = int.tryParse(value) ?? 0;
            onChanged(intValue);
          },
        ),
      ],
    );
  }

  // Build item section
  static Widget buildItemSection({
    required List<WasteItem> wasteItems,
    required List<String> itemCodes,
    required List<String> itemNames,
    required List<String> uomOptions,
    required bool isMobile,
    required VoidCallback onAddItem,
    required Function(int) onRemoveItem,
    required Function(int, WasteItem) onItemChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Item',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF111827),
          ),
        ),
        const SizedBox(height: 16),

        // Item List
        ...List.generate(wasteItems.length, (index) {
          return ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: isMobile
                  ? double.infinity
                  : double.infinity,
            ),
            child: _buildItemRow(
              index: index,
              item: wasteItems[index],
              itemCodes: itemCodes,
              itemNames: itemNames,
              uomOptions: uomOptions,
              isMobile: isMobile,
              onRemoveItem: onRemoveItem,
              onItemChanged: onItemChanged,
            ),
          );
        }),

        // Add Item Button
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: onAddItem,
          icon: const Icon(
            Icons.add,
            size: 20,
            color: primaryColor,
          ),
          label: const Text(
            'Add Item',
            style: TextStyle(color: primaryColor),
          ),
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: primaryColor),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(borderRadius),
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
          ),
        ),
      ],
    );
  }

  // Build item row
  static Widget _buildItemRow({
    required int index,
    required WasteItem item,
    required List<String> itemCodes,
    required List<String> itemNames,
    required List<String> uomOptions,
    required bool isMobile,
    required Function(int) onRemoveItem,
    required Function(int, WasteItem) onItemChanged,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(borderRadius),
        color: const Color(0xFFFAFAFA),
      ),
      child: isMobile
          ? Column(
              children: [
                buildDropdownField(
                  label: 'Item Code',
                  value: item.itemCode,
                  items: itemCodes,
                  onChanged: (value) {
                    if (value != null) {
                      final updatedItem = WasteItem(
                        itemCode: value,
                        itemName: item.itemName,
                        qty: item.qty,
                        uom: item.uom,
                        notes: item.notes,
                      );
                      onItemChanged(index, updatedItem);
                    }
                  },
                ),
                const SizedBox(height: 12),
                buildDropdownField(
                  label: 'Item Name',
                  value: item.itemName,
                  items: itemNames,
                  onChanged: (value) {
                    if (value != null) {
                      final updatedItem = WasteItem(
                        itemCode: item.itemCode,
                        itemName: value,
                        qty: item.qty,
                        uom: item.uom,
                        notes: item.notes,
                      );
                      onItemChanged(index, updatedItem);
                    }
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: buildNumberField(
                        label: 'Qty',
                        value: item.qty,
                        onChanged: (value) {
                          final updatedItem = WasteItem(
                            itemCode: item.itemCode,
                            itemName: item.itemName,
                            qty: value,
                            uom: item.uom,
                            notes: item.notes,
                          );
                          onItemChanged(index, updatedItem);
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: buildDropdownField(
                        label: 'UOM',
                        value: item.uom,
                        items: uomOptions,
                        onChanged: (value) {
                          if (value != null) {
                            final updatedItem = WasteItem(
                              itemCode: item.itemCode,
                              itemName: item.itemName,
                              qty: item.qty,
                              uom: value,
                              notes: item.notes,
                            );
                            onItemChanged(index, updatedItem);
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                buildTextField(
                  label: 'Notes',
                  controller: TextEditingController(text: item.notes)
                    ..addListener(() {
                      final updatedItem = WasteItem(
                        itemCode: item.itemCode,
                        itemName: item.itemName,
                        qty: item.qty,
                        uom: item.uom,
                        notes: TextEditingController(text: item.notes).text,
                      );
                      onItemChanged(index, updatedItem);
                    }),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: IconButton(
                    onPressed: () => onRemoveItem(index),
                    icon: const Icon(
                      Icons.delete,
                      color: Colors.red,
                      size: 20,
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor: const Color(0xFFFEE2E2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(borderRadius),
                      ),
                    ),
                  ),
                ),
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: buildDropdownField(
                    label: 'Item Code',
                    value: item.itemCode,
                    items: itemCodes,
                    onChanged: (value) {
                      if (value != null) {
                        final updatedItem = WasteItem(
                          itemCode: value,
                          itemName: item.itemName,
                          qty: item.qty,
                          uom: item.uom,
                          notes: item.notes,
                        );
                        onItemChanged(index, updatedItem);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 3,
                  child: buildDropdownField(
                    label: 'Item Name',
                    value: item.itemName,
                    items: itemNames,
                    onChanged: (value) {
                      if (value != null) {
                        final updatedItem = WasteItem(
                          itemCode: item.itemCode,
                          itemName: value,
                          qty: item.qty,
                          uom: item.uom,
                          notes: item.notes,
                        );
                        onItemChanged(index, updatedItem);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 1,
                  child: buildNumberField(
                    label: 'Qty',
                    value: item.qty,
                    onChanged: (value) {
                      final updatedItem = WasteItem(
                        itemCode: item.itemCode,
                        itemName: item.itemName,
                        qty: value,
                        uom: item.uom,
                        notes: item.notes,
                      );
                      onItemChanged(index, updatedItem);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 1,
                  child: buildDropdownField(
                    label: 'UOM',
                    value: item.uom,
                    items: uomOptions,
                    onChanged: (value) {
                      if (value != null) {
                        final updatedItem = WasteItem(
                          itemCode: item.itemCode,
                          itemName: item.itemName,
                          qty: item.qty,
                          uom: value,
                          notes: item.notes,
                        );
                        onItemChanged(index, updatedItem);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: buildTextField(
                    label: 'Notes',
                    controller: TextEditingController(text: item.notes)
                      ..addListener(() {
                        final updatedItem = WasteItem(
                          itemCode: item.itemCode,
                          itemName: item.itemName,
                          qty: item.qty,
                          uom: item.uom,
                          notes: TextEditingController(text: item.notes).text,
                        );
                        onItemChanged(index, updatedItem);
                      }),
                  ),
                ),
                const SizedBox(width: 12),
                Padding(
                  padding: const EdgeInsets.only(top: 24),
                  child: SizedBox(
                    width: 48,
                    height: 48,
                    child: IconButton(
                      onPressed: () => onRemoveItem(index),
                      icon: const Icon(
                        Icons.delete,
                        color: Colors.red,
                        size: 20,
                      ),
                      style: IconButton.styleFrom(
                        backgroundColor: const Color(0xFFFEE2E2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(borderRadius),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  // Build file upload section
  static Widget buildFileUploadSection({
    required PlatformFile? selectedFile,
    required bool isUploading,
    required VoidCallback onPickFile,
    required VoidCallback onRemoveFile,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Upload file',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF111827),
          ),
        ),
        const SizedBox(height: 8),

        // File Upload Container
        if (selectedFile == null) ...[
          Container(
            width: double.infinity,
            height: 120,
            decoration: BoxDecoration(
              border: Border.all(color: borderColor),
              borderRadius: BorderRadius.circular(borderRadius),
              color: const Color(0xFFF9FAFB),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  isUploading
                      ? Icons.hourglass_empty
                      : Icons.cloud_upload_outlined,
                  size: 32,
                  color: hintColor,
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: isUploading ? null : onPickFile,
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: borderColor),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  child: Text(
                    isUploading ? 'Selecting...' : 'Choose File',
                    style: const TextStyle(color: hintColor),
                  ),
                ),
              ],
            ),
          ),
        ] else ...[
          // Selected File Display
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: borderColor),
              borderRadius: BorderRadius.circular(borderRadius),
              color: const Color(0xFFF0FDF4),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF16A34A).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(
                    _getFileIcon(selectedFile.extension ?? ''),
                    color: const Color(0xFF16A34A),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        selectedFile.name,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF111827),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _formatFileSize(selectedFile.size),
                        style: const TextStyle(
                          fontSize: 12,
                          color: hintColor,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: onRemoveFile,
                  icon: const Icon(
                    Icons.close,
                    color: hintColor,
                    size: 20,
                  ),
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: onPickFile,
            icon: const Icon(
              Icons.refresh,
              size: 16,
              color: primaryColor,
            ),
            label: const Text(
              'Change File',
              style: TextStyle(
                color: primaryColor,
                fontSize: 12,
              ),
            ),
          ),
        ],

        const SizedBox(height: 8),
        const Text(
          'Supported formats: JPG, PNG, PDF (Max. 5MB)',
          style: TextStyle(
            fontSize: 12,
            color: hintColor,
          ),
        ),
      ],
    );
  }

  // Helper functions
  static String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  static IconData _getFileIcon(String extension) {
    switch (extension.toLowerCase()) {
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
}