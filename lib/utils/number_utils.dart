import 'package:intl/intl.dart';

class NumberUtils {
  static double parseDouble(String? value) {
    if (value == null || value.isEmpty) return 0.0;

    final cleanValue = value.replaceAll(RegExp(r'[^\d.]'), '');
    if (cleanValue.isEmpty) return 0.0;

    try {
      return double.parse(cleanValue);
    } catch (e) {
      return 0.0;
    }
  }

  static int parseInt(String? value) {
    if (value == null || value.isEmpty) return 0;

    final cleanValue = value.replaceAll(RegExp(r'[^\d]'), '');
    if (cleanValue.isEmpty) return 0;

    try {
      return int.parse(cleanValue);
    } catch (e) {
      return 0;
    }
  }

  static String formatCurrency(dynamic value) {
    if (value == null) return 'Rp 0';

    final double numValue = switch (value) {
      String s => parseDouble(s),
      num n => n.toDouble(),
      _ => 0.0,
    };

    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return formatter.format(numValue);
  }
}
