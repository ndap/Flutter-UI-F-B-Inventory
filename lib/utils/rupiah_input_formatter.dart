import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class RupiahInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final raw = newValue.text;
    final numericOnly = raw.replaceAll(RegExp(r'[^0-9]'), '');

    // Jika kosong, tampilkan Rp 0
    if (numericOnly.isEmpty) {
      const displayed = 'Rp 0';
      return TextEditingValue(
        text: displayed,
        selection: const TextSelection.collapsed(offset: displayed.length),
      );
    }

    // Format dengan titik sebagai pemisah ribuan
    final number = int.tryParse(numericOnly) ?? 0;
    final formatter = NumberFormat('#,###', 'id_ID');
    final formatted = 'Rp ${formatter.format(number)}';

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
