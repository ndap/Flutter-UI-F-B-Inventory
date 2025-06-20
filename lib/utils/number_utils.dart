import 'package:intl/intl.dart';

class NumberUtils {
  /// Safely parses a string to double, handling various formats
  static double parseDouble(String? value) {
    if (value == null || value.isEmpty) {
      return 0.0;
    }
    
    // Remove any non-numeric characters except decimal point
    String cleanValue = value.replaceAll(RegExp(r'[^\d.]'), '');
    
    try {
      return double.parse(cleanValue);
    } catch (e) {
      print('Error parsing value: $value to double: $e');
      return 0.0;
    }
  }
  
  /// Safely parses a string to int, handling various formats
  static int parseInt(String? value) {
    if (value == null || value.isEmpty) {
      return 0;
    }
    
    // Remove any non-numeric characters
    String cleanValue = value.replaceAll(RegExp(r'[^\d]'), '');
    
    try {
      return int.parse(cleanValue);
    } catch (e) {
      print('Error parsing value: $value to int: $e');
      return 0;
    }
  }
  
  /// Format a number as currency (Rupiah)
  static String formatCurrency(dynamic value) {
    if (value == null) return 'Rp 0';
    
    double numValue;
    if (value is String) {
      numValue = parseDouble(value);
    } else if (value is num) {
      numValue = value.toDouble();
    } else {
      return 'Rp 0';
    }
    
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    
    return formatter.format(numValue);
  }
}