import 'package:flutter/material.dart';
import '../../../../config/theme_config.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';

class TransferOutFormUtils {
  static Widget buildFormField({required String label, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 8),
        DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF111827).withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: child,
        ),
      ],
    );
  }

  static Widget buildDropdownField(
    String value,
    List<String> items,
    ValueChanged<String?> onChanged, {
    String placeholder = 'Select option',
  }) {
    return DropdownButtonFormField<String>(
      value: value.isEmpty ? null : value,
      decoration: InputDecoration(
        hintText: placeholder,
        hintStyle: const TextStyle(color: Color(0xFF9CA3AF)),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE5E7EB), width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE5E7EB), width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE91E63), width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 14,
        ),
      ),
      items: items.map((String item) {
        return DropdownMenuItem<String>(value: item, child: Text(item));
      }).toList(),
      onChanged: onChanged,
    );
  }

  static Widget buildDateField(
    BuildContext context,
    TextEditingController controller,
  ) {
    return TextField(
      controller: controller,
      readOnly: true,
      decoration: InputDecoration(
        hintText: 'Select date',
        hintStyle: const TextStyle(color: Color(0xFF9CA3AF)),
        filled: true,
        fillColor: Colors.white,
        suffixIcon: const Icon(
          Icons.calendar_today,
          color: Color(0xFF6B7280),
          size: 20,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFE5E7EB), width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFE5E7EB), width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFE91E63), width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 16,
        ),
      ),
      onTap: () async {
        final DateTime? picked = await showDatePicker(
          context: context,
          initialDate: DateTime.now(),
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
        );
        if (picked != null) {
          controller.text =
              '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
        }
      },
    );
  }

  static Widget buildItemRow(
    Map<String, dynamic> item,
    int index,
    Function(VoidCallback) setState,
    VoidCallback onDelete, {
    List<String>? availableItemNames,
    ValueChanged<String?>? onItemChanged,
    List<String>? availableItemCodes,
    ValueChanged<String?>? onItemCodeChanged,
  }
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
      ),
      child: Row(
        children: [
          // Item Code dropdown
          Expanded(
            flex: 2,
            child: buildDropdownField(
              (item['itemCode'] ?? '').toString(),
              availableItemCodes ?? const [],
              (value) {
                setState(() {
                  item['itemCode'] = value ?? '';
                });
                onItemCodeChanged?.call(value);
              },
              placeholder: 'Select code',
            ),
          ),
          const SizedBox(width: 8),
          // Item Name dropdown
          Expanded(
            flex: 4,
            child: buildDropdownField(
              item['itemName'] ?? '',
              availableItemNames ?? const [],
              (value) {
                setState(() {
                  item['itemName'] = value ?? '';
                });
                onItemChanged?.call(value);
              },
              placeholder: 'Select item',
            ),
          ),
          const SizedBox(width: 8),
          // Qty
          Expanded(
            flex: 2,
            child: TextField(
              controller: item['qtyController'],
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                hintText: 'Qty',
                hintStyle: const TextStyle(color: Color(0xFF9CA3AF)),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFFE5E7EB), width: 1),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFFE5E7EB), width: 1),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFFE91E63), width: 2),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              ),
              onChanged: (value) {
                setState(() {
                  item['qty'] = int.tryParse(value) ?? 0;
                });
              },
            ),
          ),
          const SizedBox(width: 8),
          // UOM
          Expanded(
            flex: 2,
            child: buildDropdownField(
              item['unit'] ?? '',
              const ['PCS', 'BOX', 'SET'],
              (value) {
                setState(() {
                  item['unit'] = value ?? '';
                });
              },
              placeholder: 'Unit',
            ),
          ),
          const SizedBox(width: 8),
          // Remove button
          SizedBox(
            width: 40,
            child: IconButton(
              tooltip: 'Remove',
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline, color: Color(0xFFEF4444), size: 20),
            ),
          ),
        ],
      ),
    );
  }

  static Widget buildItemsHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
      ),
      child: Row(
        children: const [
          Expanded(flex: 2, child: Text('Item Code', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13))),
          SizedBox(width: 8),
          Expanded(flex: 4, child: Text('Item Name', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13))),
          SizedBox(width: 8),
          Expanded(flex: 2, child: Text('Qty', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13))),
          SizedBox(width: 8),
          Expanded(flex: 2, child: Text('UoM', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13))),
          SizedBox(width: 8),
          SizedBox(width: 40, child: Text('')),
        ],
      ),
    );
  }

  static Widget _buildReadonlyBox(String text, {String hint = '-'}) {
    final show = text.isNotEmpty;
    return Container(
      height: 40,
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
      ),
      child: Text(
        show ? text : hint,
        style: TextStyle(
          fontSize: 13,
          color: show ? const Color(0xFF374151) : const Color(0xFF9CA3AF),
        ),
      ),
    );
  }

  static Widget buildFileUploadSection(
    List<PlatformFile> uploadedFiles,
    bool isPickingFile,
    VoidCallback onPickFile,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Upload Button
        InkWell(
          onTap: isPickingFile ? null : onPickFile,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.cloud_upload_outlined,
                  size: 32,
                  color: isPickingFile
                      ? const Color(0xFF9CA3AF)
                      : const Color(0xFFE91E63),
                ),
                const SizedBox(height: 8),
                Text(
                  isPickingFile
                      ? 'Selecting files...'
                      : 'Click to upload files',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: isPickingFile
                        ? const Color(0xFF9CA3AF)
                        : const Color(0xFF374151),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Supported formats: JPG, PNG, PDF (Max 10MB each)',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Uploaded Files List
        if (uploadedFiles.isNotEmpty) ...[
          const SizedBox(height: 12),
          ...uploadedFiles.asMap().entries.map((entry) {
            int index = entry.key;
            PlatformFile file = entry.value;
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
              ),
              child: Row(
                children: [
                  Icon(
                    _getFileIcon(file.extension ?? ''),
                    color: const Color(0xFFE91E63),
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          file.name,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF374151),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          _formatFileSize(file.size),
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      uploadedFiles.removeAt(index);
                    },
                    icon: const Icon(
                      Icons.close,
                      color: Color(0xFF6B7280),
                      size: 18,
                    ),
                    constraints: const BoxConstraints(),
                    padding: EdgeInsets.zero,
                  ),
                ],
              ),
            );
          }),
        ],
      ],
    );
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

  static String _formatFileSize(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    } else if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    } else {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
  }
}
