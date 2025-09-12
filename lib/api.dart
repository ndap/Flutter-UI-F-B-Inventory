import 'package:http/http.dart' as http;

class Api {
  static const String baseUrl = 'http://192.168.1.30:8000/api';
  static const String storageUrl = 'http://192.168.1.30:8000/storage';
  static const String serverUrl = 'http://192.168.1.30:8000';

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

  // Attachment URL helper
  static String getAttachmentUrl(String? attachmentPath) {
    if (attachmentPath == null || attachmentPath.isEmpty) return '';
    if (attachmentPath.startsWith('http')) return attachmentPath;

    // Remove leading slash if present
    final cleanPath = attachmentPath.startsWith('/')
        ? attachmentPath.substring(1)
        : attachmentPath;
    return '$storageUrl/$cleanPath';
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
