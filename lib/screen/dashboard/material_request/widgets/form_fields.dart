import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class MaterialRequestFormField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final bool enabled;
  final String? hintText;
  final TextInputType? keyboardType;
  final int? maxLines;
  final Widget? suffixIcon;

  const MaterialRequestFormField({
    super.key,
    required this.label,
    required this.controller,
    this.enabled = true,
    this.hintText,
    this.keyboardType,
    this.maxLines = 1,
    this.suffixIcon,
  });

  @override
  Widget build(BuildContext context) {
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
        TextField(
          controller: controller,
          enabled: enabled,
          keyboardType: keyboardType,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: const TextStyle(color: Color(0xFF9CA3AF)),
            filled: true,
            fillColor: enabled
                ? const Color(0xFFF9FAFB)
                : const Color(0xFFF3F4F6),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            suffixIcon: suffixIcon,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0), width: 2),
            ),
          ),
        ),
      ],
    );
  }
}

class MaterialRequestDateField extends StatefulWidget {
  final String label;
  final TextEditingController controller;
  final bool enabled;
  final BuildContext context;

  const MaterialRequestDateField({
    super.key,
    required this.label,
    required this.controller,
    this.enabled = true,
    required this.context,
  });

  @override
  State<MaterialRequestDateField> createState() =>
      _MaterialRequestDateFieldState();
}

class _MaterialRequestDateFieldState extends State<MaterialRequestDateField> {
  @override
  void initState() {
    super.initState();
    // Listen to controller changes to update UI
    widget.controller.addListener(_onControllerChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    super.dispose();
  }

  void _onControllerChanged() {
    setState(() {
      // Trigger rebuild when controller text changes
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: widget.controller,
          enabled: widget.enabled,
          keyboardType: TextInputType.datetime,
          decoration: InputDecoration(
            hintText: 'YYYY-MM-DD',
            hintStyle: const TextStyle(color: Color(0xFF9CA3AF)),
            filled: true,
            fillColor: widget.enabled
                ? const Color(0xFFF9FAFB)
                : const Color(0xFFF3F4F6),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            suffixIcon: IconButton(
              icon: Icon(
                Icons.calendar_today,
                color: widget.enabled
                    ? const Color(0xFF6B7280)
                    : const Color(0xFF9CA3AF),
                size: 20,
              ),
              onPressed: widget.enabled ? () => _selectDate(context) : null,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0), width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.red),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.red, width: 2),
            ),
          ),
          onChanged: (value) {
            // Validate date format as user types
            _validateDateInput(value);
          },
          inputFormatters: [
            // Add input formatter to help with date format
            _DateInputFormatter(),
          ],
        ),
      ],
    );
  }

  void _validateDateInput(String value) {
    // Basic validation for date format
    if (value.isNotEmpty) {
      final RegExp dateRegex = RegExp(r'^\d{4}-\d{2}-\d{2}$');
      if (!dateRegex.hasMatch(value)) {
        // If format is incorrect, try to auto-correct
        _autoCorrectDateInput(value);
      }
    }
  }

  void _autoCorrectDateInput(String value) {
    // Remove non-numeric characters except dashes
    String cleaned = value.replaceAll(RegExp(r'[^\d-]'), '');

    // Auto-format as user types
    if (cleaned.length <= 4) {
      // Just year
      widget.controller.value = TextEditingValue(
        text: cleaned,
        selection: TextSelection.collapsed(offset: cleaned.length),
      );
    } else if (cleaned.length <= 6) {
      // Year + month
      final year = cleaned.substring(0, 4);
      final month = cleaned.substring(4);
      widget.controller.value = TextEditingValue(
        text: '$year-$month',
        selection: TextSelection.collapsed(offset: '$year-$month'.length),
      );
    } else if (cleaned.length <= 8) {
      // Year + month + day
      final year = cleaned.substring(0, 4);
      final month = cleaned.substring(4, 6);
      final day = cleaned.substring(6);
      widget.controller.value = TextEditingValue(
        text: '$year-$month-$day',
        selection: TextSelection.collapsed(offset: '$year-$month-$day'.length),
      );
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    // Try to parse current date from controller
    DateTime initialDate = DateTime.now();
    if (widget.controller.text.isNotEmpty) {
      try {
        initialDate = DateTime.parse(widget.controller.text);
      } catch (e) {
        // If parsing fails, use current date
        initialDate = DateTime.now();
      }
    }

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      final yyyy = picked.year.toString().padLeft(4, '0');
      final mm = picked.month.toString().padLeft(2, '0');
      final dd = picked.day.toString().padLeft(2, '0');
      // Format sesuai API: YYYY-MM-DD
      widget.controller.text = '$yyyy-$mm-$dd';
    }
  }
}

// Input formatter untuk membantu format date
class _DateInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String text = newValue.text;

    // Remove all non-numeric characters
    text = text.replaceAll(RegExp(r'[^\d]'), '');

    // Limit to 8 digits (YYYYMMDD)
    if (text.length > 8) {
      text = text.substring(0, 8);
    }

    // Format as YYYY-MM-DD
    String formatted = '';
    if (text.length >= 1) {
      formatted = text.substring(0, 1);
    }
    if (text.length >= 2) {
      formatted = text.substring(0, 2);
    }
    if (text.length >= 3) {
      formatted = text.substring(0, 3);
    }
    if (text.length >= 4) {
      formatted = text.substring(0, 4);
    }
    if (text.length >= 5) {
      formatted = '${text.substring(0, 4)}-${text.substring(4, 5)}';
    }
    if (text.length >= 6) {
      formatted = '${text.substring(0, 4)}-${text.substring(4, 6)}';
    }
    if (text.length >= 7) {
      formatted =
          '${text.substring(0, 4)}-${text.substring(4, 6)}-${text.substring(6, 7)}';
    }
    if (text.length >= 8) {
      formatted =
          '${text.substring(0, 4)}-${text.substring(4, 6)}-${text.substring(6, 8)}';
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

class MaterialRequestDropdownField extends StatelessWidget {
  final String label;
  final String? value;
  final List<String> options;
  final String? placeholder;
  final Function(String?) onChanged;
  final bool enabled;

  const MaterialRequestDropdownField({
    super.key,
    required this.label,
    this.value,
    required this.options,
    this.placeholder,
    required this.onChanged,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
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
        DropdownButtonFormField<String>(
          value: value,
          onChanged: enabled ? onChanged : null,
          decoration: InputDecoration(
            filled: true,
            fillColor: enabled
                ? const Color(0xFFF9FAFB)
                : const Color(0xFFF3F4F6),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0), width: 2),
            ),
          ),
          items: [
            if (placeholder != null)
              DropdownMenuItem<String>(
                value: null,
                child: Text(
                  placeholder!,
                  style: const TextStyle(color: Color(0xFF9CA3AF)),
                ),
              ),
            ...options.map(
              (option) =>
                  DropdownMenuItem<String>(value: option, child: Text(option)),
            ),
          ],
        ),
      ],
    );
  }
}

class MaterialRequestTextAreaField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final bool enabled;
  final String? hintText;
  final int maxLines;

  const MaterialRequestTextAreaField({
    super.key,
    required this.label,
    required this.controller,
    this.enabled = true,
    this.hintText,
    this.maxLines = 3,
  });

  @override
  Widget build(BuildContext context) {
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
        TextField(
          controller: controller,
          enabled: enabled,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: const TextStyle(color: Color(0xFF9CA3AF)),
            filled: true,
            fillColor: enabled
                ? const Color(0xFFF9FAFB)
                : const Color(0xFFF3F4F6),
            contentPadding: const EdgeInsets.all(16),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0), width: 2),
            ),
          ),
        ),
      ],
    );
  }
}
