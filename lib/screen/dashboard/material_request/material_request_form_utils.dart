import 'package:flutter/material.dart';

class MaterialRequestFormUtils {
  static Widget buildDialogHeader(BuildContext context, String title) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFE5E7EB))),
      ),
      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF111827),
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close),
            style: IconButton.styleFrom(
              backgroundColor: Colors.grey[100],
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget buildDateFields(
    bool isMobile,
    TextEditingController requestDateController,
    TextEditingController dueDateController,
    BuildContext context,
  ) {
    if (isMobile) {
      return Column(
        children: [
          _buildDateField('Request Date', requestDateController, context),
          const SizedBox(height: 16),
          _buildDateField('Due Date', dueDateController, context),
        ],
      );
    } else {
      return Row(
        children: [
          Expanded(
            child: _buildDateField(
              'Request Date',
              requestDateController,
              context,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _buildDateField('Due Date', dueDateController, context),
          ),
        ],
      );
    }
  }

  static Widget _buildDateField(
    String label,
    TextEditingController controller,
    BuildContext context,
  ) {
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
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          readOnly: true,
          decoration: InputDecoration(
            hintText: label == 'Request Date'
                ? 'Select request date'
                : 'Select due date',
            hintStyle: const TextStyle(color: Color(0xFF9CA3AF)),
            suffixIcon: const Icon(
              Icons.calendar_today,
              size: 20,
              color: Color(0xFF9CA3AF),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE91E63)),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
          ),
          onTap: () async {
            DateTime? pickedDate = await showDatePicker(
              context: context,
              initialDate: DateTime.now(),
              firstDate: DateTime(2020),
              lastDate: DateTime(2030),
            );
            if (pickedDate != null) {
              // Format date as YYYY-MM-DD for API
              controller.text =
                  '${pickedDate.year}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.day.toString().padLeft(2, '0')}';
            }
          },
        ),
      ],
    );
  }

  static Widget buildItemsSection(
    bool isMobile,
    List<Map<String, dynamic>> items,
    VoidCallback addItem,
    Function(int) removeItem,
    Function(VoidCallback) setState, {
    List<Map<String, dynamic>>? availableItems,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Item',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 16),

        // Items Table Header (Desktop/Tablet only)
        if (!isMobile) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: const Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Text(
                    'Item Code',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  flex: 3,
                  child: Text(
                    'Item Name',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  flex: 1,
                  child: Text(
                    'Qty',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  flex: 1,
                  child: Text(
                    'Unit',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                SizedBox(width: 8),
                SizedBox(width: 40),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],

        // Items List
        ...items.asMap().entries.map((entry) {
          int index = entry.key;
          Map<String, dynamic> item = entry.value;
          return _buildItemRow(
            index,
            item,
            isMobile,
            removeItem,
            setState,
            availableItems: availableItems,
          );
        }),

        const SizedBox(height: 16),

        // Add Item Button
        TextButton.icon(
          onPressed: addItem,
          icon: const Icon(Icons.add, color: Color(0xFFE91E63)),
          label: const Text(
            'Add Item',
            style: TextStyle(color: Color(0xFFE91E63)),
          ),
        ),
      ],
    );
  }

  static Widget _buildItemRow(
    int index,
    Map<String, dynamic> item,
    bool isMobile,
    Function(int) removeItem,
    Function(VoidCallback) setState, {
    List<Map<String, dynamic>>? availableItems,
  }) {
    // Ensure we have valid data for dropdowns with proper null checks
    final List<String> itemCodes = availableItems != null && availableItems.isNotEmpty
        ? availableItems
            .where((e) => e['code'] != null && e['code'].toString().isNotEmpty)
            .map((e) => e['code'].toString())
            .toList()
        : [];

    final List<String> itemNames = availableItems != null && availableItems.isNotEmpty
        ? availableItems
            .where((e) => e['name'] != null && e['name'].toString().isNotEmpty)
            .map((e) => e['name'].toString())
            .toList()
        : [];

    final List<String> units = ['PCS', 'KG', 'LITER', 'GRAM', 'ML'];

    // Add units from available items if they exist with proper null checks
    if (availableItems != null && availableItems.isNotEmpty) {
      for (var availableItem in availableItems) {
        if (availableItem['unit'] != null &&
            availableItem['unit'].toString().isNotEmpty &&
            !units.contains(availableItem['unit'].toString())) {
          units.add(availableItem['unit'].toString());
        }
      }
    }
    if (isMobile) {
      return Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFE5E7EB)),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildDropdownField(
                    'Item Code',
                    item['itemCode'],
                    itemCodes,
                    (value) {
                      setState(() {
                        item['itemCode'] = value;
                        // Auto-fill item name and unit when code is selected
                        if (availableItems != null && availableItems.isNotEmpty && value.isNotEmpty) {
                          try {
                            final selectedItem = availableItems.firstWhere(
                              (e) =>
                                  e['code'] != null &&
                                  e['code'].toString() == value,
                              orElse: () => <String, dynamic>{},
                            );
                            if (selectedItem.isNotEmpty && selectedItem['name'] != null) {
                              item['itemName'] =
                                  selectedItem['name']?.toString() ?? '';
                              item['unit'] =
                                  selectedItem['unit']?.toString() ?? 'PCS';
                              print(
                                'Auto-filled: ${selectedItem['name']} - ${selectedItem['unit']}',
                              );
                            }
                          } catch (e) {
                            print('Error in auto-fill item name: $e');
                            // Set default values on error
                            item['itemName'] = '';
                            item['unit'] = 'PCS';
                          }
                        }
                      });
                    },
                    isRequired: true,
                    hintText: 'Select item code',
                  ),
                ),
                const SizedBox(width: 8),
                if (index > 0) // Only show delete button if not the first item
                  IconButton(
                    onPressed: () => removeItem(index),
                    icon: const Icon(Icons.delete, color: Colors.red),
                    style: IconButton.styleFrom(
                      backgroundColor: Color.fromRGBO(255, 0, 0, 0.1),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            _buildDropdownField(
              'Item Name',
              item['itemName'],
              itemNames,
              (value) {
                setState(() {
                  item['itemName'] = value;
                  // Auto-fill item code and unit when name is selected
                    if (availableItems != null && availableItems.isNotEmpty && value.isNotEmpty) {
                      try {
                        final selectedItem = availableItems.firstWhere(
                          (e) =>
                              e['name'] != null && e['name'].toString() == value,
                          orElse: () => <String, dynamic>{},
                        );
                        if (selectedItem.isNotEmpty && selectedItem['code'] != null) {
                          item['itemCode'] =
                              selectedItem['code']?.toString() ?? '';
                          item['unit'] =
                              selectedItem['unit']?.toString() ?? 'PCS';
                          print(
                            'Auto-filled: ${selectedItem['code']} - ${selectedItem['unit']}',
                          );
                        }
                      } catch (e) {
                        print('Error in auto-fill item code: $e');
                        // Set default values on error
                        item['itemCode'] = '';
                        item['unit'] = 'PCS';
                      }
                    }
                });
              },
              isRequired: true,
              hintText: 'Select item name',
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    'Qty',
                    item['qty'],
                    (value) {
                      setState(() {
                        item['qty'] = value;
                      });
                    },
                    isRequired: true,
                    isNumeric: true,
                    hintText: 'Enter quantity',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildDropdownField(
                    'Unit',
                    item['unit'],
                    units,
                    (value) {
                      setState(() {
                        item['unit'] = value;
                      });
                    },
                    isRequired: true,
                    hintText: 'Select unit',
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    } else {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFE5E7EB)),
          borderRadius: BorderRadius.circular(8),
        ),
        margin: const EdgeInsets.only(bottom: 8),
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: _buildDropdownField(
                '',
                item['itemCode'],
                itemCodes,
                (value) {
                  setState(() {
                    item['itemCode'] = value;
                    // Auto-fill item name and unit when code is selected
                    if (availableItems != null && availableItems.isNotEmpty && value.isNotEmpty) {
                      try {
                        final selectedItem = availableItems.firstWhere(
                          (e) =>
                              e['code'] != null &&
                              e['code'].toString() == value,
                          orElse: () => <String, dynamic>{},
                        );
                        if (selectedItem.isNotEmpty && selectedItem['name'] != null) {
                          item['itemName'] =
                              selectedItem['name']?.toString() ?? '';
                          item['unit'] =
                              selectedItem['unit']?.toString() ?? 'PCS';
                          print(
                            'Auto-filled: ${selectedItem['name']} - ${selectedItem['unit']}',
                          );
                        }
                      } catch (e) {
                        print('Error in auto-fill item name: $e');
                        // Set default values on error
                        item['itemName'] = '';
                        item['unit'] = 'PCS';
                      }
                    }
                  });
                },
                isRequired: true,
                hintText: 'Item code',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 3,
              child: _buildDropdownField(
                '',
                item['itemName'],
                itemNames,
                (value) {
                  setState(() {
                    item['itemName'] = value;
                    // Auto-fill item code and unit when name is selected
                    if (availableItems != null && availableItems.isNotEmpty && value.isNotEmpty) {
                      try {
                        final selectedItem = availableItems.firstWhere(
                          (e) =>
                              e['name'] != null &&
                              e['name'].toString() == value,
                          orElse: () => <String, dynamic>{},
                        );
                        if (selectedItem.isNotEmpty && selectedItem['code'] != null) {
                          item['itemCode'] =
                              selectedItem['code']?.toString() ?? '';
                          item['unit'] =
                              selectedItem['unit']?.toString() ?? 'PCS';
                          print(
                            'Auto-filled: ${selectedItem['code']} - ${selectedItem['unit']}',
                          );
                        }
                      } catch (e) {
                        print('Error in auto-fill item code: $e');
                        // Set default values on error
                        item['itemCode'] = '';
                        item['unit'] = 'PCS';
                      }
                    }
                  });
                },
                isRequired: true,
                hintText: 'Item name',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 1,
              child: _buildTextField(
                '',
                item['qty'],
                (value) {
                  setState(() {
                    item['qty'] = value;
                  });
                },
                isRequired: true,
                isNumeric: true,
                hintText: 'Enter quantity',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 1,
              child: _buildDropdownField(
                '',
                item['unit'],
                units,
                (value) {
                  setState(() {
                    item['unit'] = value;
                  });
                },
                isRequired: true,
                hintText: 'Unit',
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 40,
              child:
                  index >
                      0 // Only show delete button if not the first item
                  ? IconButton(
                      onPressed: () => removeItem(index),
                      icon: const Icon(
                        Icons.delete,
                        color: Colors.white,
                        size: 16,
                      ),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.red,
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(32, 32),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    )
                  : null,
            ),
          ],
        ),
      );
    }
  }

  static Widget _buildDropdownField(
    String label,
    String value,
    List<String> options,
    Function(String) onChanged, {
    bool isRequired = false,
    String? hintText,
  }) {
    // Handle empty options case
    final bool hasOptions = options.isNotEmpty;
    final String displayHint = hasOptions 
        ? (hintText ?? (label.isEmpty ? 'Select option' : 'Select ${label.toLowerCase()}'))
        : 'Loading options...';
    
    // Ensure value is valid - check if it exists in options or set to null
    String? validValue;
    if (hasOptions && value.isNotEmpty) {
      validValue = options.contains(value) ? value : null;
    }
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty) ...[
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Color(0xFF374151),
            ),
          ),
          const SizedBox(height: 6),
        ],
        DropdownButtonFormField<String>(
          value: validValue,
          decoration: InputDecoration(
            hintText: displayHint,
            hintStyle: TextStyle(
              color: hasOptions ? const Color(0xFF9CA3AF) : const Color(0xFFFF9800),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: hasOptions ? const Color(0xFFE5E7EB) : const Color(0xFFFF9800),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: hasOptions ? const Color(0xFFE5E7EB) : const Color(0xFFFF9800),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE91E63)),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
          ),
          validator: isRequired
              ? (value) {
                  if (!hasOptions) {
                    return 'Options are loading, please wait';
                  }
                  if (value == null || value.isEmpty) {
                    return 'This field is required';
                  }
                  return null;
                }
              : null,
          items: hasOptions 
              ? options.map((String option) {
                  return DropdownMenuItem<String>(value: option, child: Text(option));
                }).toList()
              : [DropdownMenuItem<String>(
                  value: null,
                  enabled: false,
                  child: Text(
                    'Loading...',
                    style: TextStyle(color: Colors.grey[400]),
                  ),
                )],
          onChanged: hasOptions 
              ? (String? newValue) {
                  if (newValue != null) {
                    onChanged(newValue);
                  }
                }
              : null,
        ),
      ],
    );
  }

  static Widget _buildTextField(
    String label,
    String value,
    Function(String) onChanged, {
    bool isRequired = false,
    bool isNumeric = false,
    String? hintText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty) ...[
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Color(0xFF374151),
            ),
          ),
          const SizedBox(height: 6),
        ],
        TextFormField(
          initialValue: value,
          keyboardType: isNumeric ? TextInputType.number : TextInputType.text,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE91E63)),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
          ),
          validator: (value) {
            if (isRequired && (value == null || value.trim().isEmpty)) {
              return 'This field is required';
            }
            if (isNumeric && value != null && value.isNotEmpty) {
              final number = double.tryParse(value);
              if (number == null) {
                return 'Please enter a valid number';
              }
              if (number <= 0) {
                return 'Please enter a positive number';
              }
            }
            return null;
          },
          onChanged: onChanged,
        ),
      ],
    );
  }

  static Widget buildRequestReasonField(
    TextEditingController requestReasonController,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Request Reason',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: requestReasonController,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: 'Enter reason / remarks',
            hintStyle: const TextStyle(color: Color(0xFF9CA3AF)),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE91E63)),
            ),
            contentPadding: const EdgeInsets.all(12),
          ),
        ),
      ],
    );
  }

  static Widget buildInfoMessage(bool isMobile) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F4FF),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE0E7FF)),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: Color(0xFF6366F1), size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Request will require approval from the Area Manager and Supply Chain before being processed.',
              style: TextStyle(
                color: const Color(0xFF6366F1),
                fontSize: isMobile ? 12 : 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget buildDialogFooter(
    BuildContext context,
    VoidCallback onCreatePressed, {
    bool isSubmitting = false,
    VoidCallback? onDraftPressed,
    bool isDraftSubmitting = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0xFFE5E7EB))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(
              'Close',
              style: TextStyle(color: Color(0xFF6B7280)),
            ),
          ),
          const SizedBox(width: 12),
          if (onDraftPressed != null) ...[
            ElevatedButton(
              onPressed: (isSubmitting || isDraftSubmitting)
                  ? null
                  : onDraftPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6B7280),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: isDraftSubmitting
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Text('Save as Draft'),
            ),
            const SizedBox(width: 12),
          ],
          ElevatedButton(
            onPressed: (isSubmitting || isDraftSubmitting)
                ? null
                : onCreatePressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE91E63),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: isSubmitting
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Text('Create'),
          ),
        ],
      ),
    );
  }
}
