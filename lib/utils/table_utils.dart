import 'package:intl/intl.dart';

class TableUtils {
  static String formatDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) return 'N/A';
    try {
      final date = DateTime.parse(dateString);
      return DateFormat('dd/MM/yyyy').format(date);
    } catch (e) {
      return 'Invalid Date';
    }
  }

  static String formatNumber(dynamic number) {
    if (number == null) return '0';
    try {
      final value = int.parse(number.toString());
      return NumberFormat('#,###').format(value);
    } catch (e) {
      return '0';
    }
  }

  static String formatPercentage(dynamic value) {
    if (value == null) return '0%';
    try {
      final numValue = double.parse(value.toString());
      return '${numValue.toStringAsFixed(1)}%';
    } catch (e) {
      return '0%';
    }
  }

  static String truncateText(String text, {int maxLength = 30}) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...';
  }

  static String capitalizeWords(String text) {
    if (text.isEmpty) return text;
    return text
        .split(' ')
        .map(
          (word) => word.isEmpty
              ? word
              : word[0].toUpperCase() + word.substring(1).toLowerCase(),
        )
        .join(' ');
  }

  static String formatStatus(String status) {
    if (status.isEmpty) return 'N/A';
    return capitalizeWords(status);
  }
}
