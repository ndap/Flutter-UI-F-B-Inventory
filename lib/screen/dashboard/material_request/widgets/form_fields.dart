import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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
    widget.controller.addListener(_onControllerChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    super.dispose();
  }

  void _onControllerChanged() {
    setState(() {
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
            _validateDateInput(value);
          },
          inputFormatters: [
            _DateInputFormatter(),
          ],
        ),
      ],
    );
  }

  void _validateDateInput(String value) {
    if (value.isNotEmpty) {
      final RegExp dateRegex = RegExp(r'^\d{4}-\d{2}-\d{2}$');
      if (!dateRegex.hasMatch(value)) {
        _autoCorrectDateInput(value);
      }
    }
  }

  void _autoCorrectDateInput(String value) {
    String cleaned = value.replaceAll(RegExp(r'[^\d-]'), '');

    if (cleaned.length <= 4) {
      widget.controller.value = TextEditingValue(
        text: cleaned,
        selection: TextSelection.collapsed(offset: cleaned.length),
      );
    } else if (cleaned.length <= 6) {
      final year = cleaned.substring(0, 4);
      final month = cleaned.substring(4);
      widget.controller.value = TextEditingValue(
        text: '$year-$month',
        selection: TextSelection.collapsed(offset: '$year-$month'.length),
      );
    } else if (cleaned.length <= 8) {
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
    DateTime initialDate = DateTime.now();
    if (widget.controller.text.isNotEmpty) {
      try {
        initialDate = DateTime.parse(widget.controller.text);
      } catch (e) {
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
      widget.controller.text = '$yyyy-$mm-$dd';
    }
  }
}

class _DateInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String text = newValue.text;

    text = text.replaceAll(RegExp(r'[^\d]'), '');

    if (text.length > 8) {
      text = text.substring(0, 8);
    }

    String formatted = '';
    if (text.isNotEmpty) {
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
