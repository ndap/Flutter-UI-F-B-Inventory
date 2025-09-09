import 'package:flutter/material.dart';

class StockOpnameFormField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final bool enabled;
  final String? hintText;
  final TextInputType? keyboardType;
  final int? maxLines;
  final Widget? suffixIcon;
  final String? helperText;
  final Color? disabledBackgroundColor;

  const StockOpnameFormField({
    super.key,
    required this.label,
    required this.controller,
    this.enabled = true,
    this.hintText,
    this.keyboardType,
    this.maxLines = 1,
    this.suffixIcon,
    this.helperText,
    this.disabledBackgroundColor,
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
        Container(
          height: 48,
          clipBehavior: Clip.hardEdge,
          decoration: BoxDecoration(
            color: enabled
                ? const Color(0xFFF9FAFB)
                : (disabledBackgroundColor ?? const Color(0xFFF3F4F6)),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
          ),
          child: TextField(
            controller: controller,
            enabled: enabled,
            keyboardType: keyboardType,
            maxLines: maxLines,
            decoration: InputDecoration(
              hintText: hintText ?? 'Masukkan ${label.toLowerCase()}',
              hintStyle: const TextStyle(color: Color(0xFF9CA3AF)),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              disabledBorder: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 14,
              ),
              suffixIcon: suffixIcon,
            ),
          ),
        ),
        if (helperText != null) ...[
          const SizedBox(height: 6),
          Text(
            helperText!,
            style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
          ),
        ],
      ],
    );
  }
}

class StockOpnameDateField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final bool enabled;
  final BuildContext context;
  final String? placeholder;

  const StockOpnameDateField({
    super.key,
    required this.label,
    required this.controller,
    this.enabled = true,
    required this.context,
    this.placeholder,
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
        Container(
          height: 48,
          clipBehavior: Clip.hardEdge,
          decoration: BoxDecoration(
            color: enabled ? const Color(0xFFF9FAFB) : const Color(0xFFF3F4F6),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
          ),
          child: InkWell(
            onTap: enabled ? () => _selectDate(context) : null,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      controller.text.isEmpty
                          ? (placeholder ?? 'Pilih tanggal')
                          : controller.text,
                      style: TextStyle(
                        color: controller.text.isEmpty
                            ? const Color(0xFF9CA3AF)
                            : const Color(0xFF111827),
                      ),
                    ),
                  ),
                  Icon(
                    Icons.calendar_today,
                    color: enabled
                        ? const Color(0xFF6B7280)
                        : const Color(0xFF9CA3AF),
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      final formattedDate =
          '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
      controller.text = formattedDate;
    }
  }
}
