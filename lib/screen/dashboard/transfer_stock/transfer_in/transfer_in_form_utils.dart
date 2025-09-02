import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import '../../../../widgets/itemRow/transfer_item_form_row.dart';

class TransferInFormUtils {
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
        child,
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
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFE5E7EB), width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFE5E7EB), width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF10B981), width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 16,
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
          borderSide: const BorderSide(color: Color(0xFF10B981), width: 2),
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

  // Build items section menggunakan komponen baru
  static Widget buildItemsSection(
    List<Map<String, dynamic>> items,
    Function(VoidCallback) setState,
    VoidCallback onAddItem,
  ) {
    final itemOptions = [
      'Sofa 3 Seater',
      'Sofa 2 Seater',
      'Coffee Table',
      'Dining Chair',
    ];
    final unitOptions = ['PCS', 'BOX', 'SET'];

    return TransferItemFormSection(
      title: 'Item',
      onAddItem: onAddItem,
      children: [
        ...items.asMap().entries.map((entry) {
          int index = entry.key;
          Map<String, dynamic> item = entry.value;
          return TransferItemFormRow(
            index: index,
            item: item,
            itemOptions: itemOptions,
            unitOptions: unitOptions,
            onDelete: items.length > 1
                ? () {
                    setState(() {
                      items.removeAt(index);
                    });
                  }
                : null,
            showDeleteButton: items.length > 1,
            onItemNameChanged: (value) {
              setState(() {
                item['itemName'] = value!;
              });
            },
            onQtyChanged: (value) {
              setState(() {
                if (item['qtyController'] is TextEditingController) {
                  item['qty'] = int.tryParse(value) ?? 0;
                } else {
                  item['qty'] = int.tryParse(value) ?? 0;
                }
              });
            },
            onUnitChanged: (value) {
              setState(() {
                item['unit'] = value!;
              });
            },
          );
        }),
      ],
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
                      : const Color(0xFF10B981),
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
                  const Icon(
                    Icons.attach_file,
                    color: Color(0xFF10B981),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      file.name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF374151),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      uploadedFiles.removeAt(index);
                    },
                    icon: const Icon(
                      Icons.close,
                      color: Color(0xFFEF4444),
                      size: 20,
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
}
