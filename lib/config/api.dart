import 'package:http/http.dart' as http;

class Api {
  static const String baseUrl = 'https://haus-be.idsdev.site/api';
  static const String storageUrl = 'https://haus-be.idsdev.site/storage';
  static const String serverUrl = 'https://haus-be.idsdev.site';

  static Map<String, String> getAuthHeaders(String token) => {
    'Authorization': 'Bearer $token',
  };

  static Map<String, String> getJsonHeaders() => {
    'Content-Type': 'application/json',
  };

  static String getProfileImageUrl(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) return '';
    if (imagePath.startsWith('http')) return imagePath;

    final filename = imagePath.contains('/')
        ? imagePath.split('/').last
        : imagePath;
    return '$serverUrl/profile-image/$filename';
  }

  static String getAttachmentUrl(String? attachmentPath) {
    if (attachmentPath == null || attachmentPath.isEmpty) return '';
    if (attachmentPath.startsWith('http')) return attachmentPath;

    final cleanPath = attachmentPath.startsWith('/')
        ? attachmentPath.substring(1)
        : attachmentPath;
    return '$storageUrl/$cleanPath';
  }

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
