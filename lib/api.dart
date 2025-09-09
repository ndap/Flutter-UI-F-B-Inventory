import 'package:http/http.dart' as http;

class Api {
  
  static const String baseUrl = 'http://192.168.1.30:8000/api';
  static const String storageUrl = 'http://192.168.1.30:8000/storage';

  static Map<String, String> getAuthHeaders(String token) {
    return {'Authorization': 'Bearer $token'};
  }

  // Helper method to get full URL for profile images
  static String getProfileImageUrl(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) {
      return '';
    }

    // If it's already a full URL, return as is
    if (imagePath.startsWith('http://') || imagePath.startsWith('https://')) {
      return imagePath;
    }

    // Extract filename from path if it contains slashes
    final filename = imagePath.contains('/') ? imagePath.split('/').last : imagePath;

    // Use the profile-image endpoint for better security and caching
    final baseApiUrl = baseUrl.replaceAll('/api', '');
    return '$baseApiUrl/profile-image/$filename';
  }

  // Unified connection test method
  static Future<Map<String, dynamic>> testConnection({
    String? endpoint,
    Duration timeout = const Duration(seconds: 10),
  }) async {
    try {
      final url = endpoint != null ? '$baseUrl/$endpoint' : '$baseUrl/users';
      final response = await http
          .get(
            Uri.parse(url),
            headers: {'Content-Type': 'application/json'},
          )
          .timeout(timeout);

      final isSuccess = response.statusCode >= 200 && response.statusCode < 300;
      
      return {
        'success': isSuccess,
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

  // Simple connection test that returns boolean
  static Future<bool> isConnected() async {
    final result = await testConnection();
    return result['success'] as bool;
  }
}
