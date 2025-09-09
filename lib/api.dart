import 'package:http/http.dart' as http;

class Api {
  // Base URLs
  static const String baseUrl = 'https://haus-be.idsdev.site/api';
  static const String storageUrl = 'https://haus-be.idsdev.site/storage';
  static const String serverUrl = 'https://haus-be.idsdev.site';

  // Headers
  static Map<String, String> getAuthHeaders(String token) => {
    'Authorization': 'Bearer $token',
  };

  static Map<String, String> getJsonHeaders() => {
    'Content-Type': 'application/json',
  };

  // Image URL helper
  static String getProfileImageUrl(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) return '';
    if (imagePath.startsWith('http')) return imagePath;

    final filename = imagePath.contains('/')
        ? imagePath.split('/').last
        : imagePath;
    return '$serverUrl/profile-image/$filename';
  }

  // Connection test
  static Future<bool> isConnected({
    Duration timeout = const Duration(seconds: 10),
  }) async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/users'), headers: getJsonHeaders())
          .timeout(timeout);
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (e) {
      return false;
    }
  }

  // Detailed connection test (if needed)
  static Future<Map<String, dynamic>> testConnection({
    String? endpoint,
    Duration timeout = const Duration(seconds: 10),
  }) async {
    try {
      final url = endpoint != null ? '$baseUrl/$endpoint' : '$baseUrl/users';
      final response = await http
          .get(Uri.parse(url), headers: getJsonHeaders())
          .timeout(timeout);

      return {
        'success': response.statusCode >= 200 && response.statusCode < 300,
        'statusCode': response.statusCode,
        'body': response.body,
        'url': url,
        'error': null,
      };
    } catch (e) {
      return {
        'success': false,
        'statusCode': null,
        'body': null,
        'url': endpoint != null ? '$baseUrl/$endpoint' : '$baseUrl/users',
        'error': e.toString(),
      };
    }
  }
}
