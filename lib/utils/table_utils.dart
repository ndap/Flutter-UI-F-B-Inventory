class TableUtils {
  /// Format date string to DD/MM/YYYY format
  static String formatDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) return 'N/A';
    try {
      final date = DateTime.parse(dateString);
      return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
    } catch (e) {
      return 'Invalid Date';
    }
  }

  /// Format currency string to Indonesian Rupiah format
  static String formatCurrency(String? amount) {
    if (amount == null || amount.isEmpty) return 'Rp 0';
    try {
      final value = double.parse(amount);
      return 'Rp ${value.toStringAsFixed(0)}';
    } catch (e) {
      return 'Rp 0';
    }
  }

  /// Format number with thousand separator
  static String formatNumber(dynamic number) {
    if (number == null) return '0';
    try {
      final value = int.parse(number.toString());
      return value.toString().replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (Match m) => '${m[1]},',
      );
    } catch (e) {
      return '0';
    }
  }

  /// Format percentage
  static String formatPercentage(dynamic value) {
    if (value == null) return '0%';
    try {
      final numValue = double.parse(value.toString());
      return '${numValue.toStringAsFixed(1)}%';
    } catch (e) {
      return '0%';
    }
  }

  /// Truncate text if too long
  static String truncateText(String text, {int maxLength = 30}) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...';
  }

  /// Capitalize first letter of each word
  static String capitalizeWords(String text) {
    if (text.isEmpty) return text;
    return text
        .split(' ')
        .map((word) {
          if (word.isEmpty) return word;
          return word[0].toUpperCase() + word.substring(1).toLowerCase();
        })
        .join(' ');
  }

  /// Format status text
  static String formatStatus(String status) {
    if (status.isEmpty) return 'N/A';
    return capitalizeWords(status);
  }
}
