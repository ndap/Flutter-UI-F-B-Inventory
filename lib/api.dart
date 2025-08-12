import 'package:http/http.dart' as http;

class Api {
  
  static const String baseUrl = 'http://192.168.1.29:8000/api';

  static Map<String, String> getAuthHeaders(String token) {
    return {'Authorization': 'Bearer $token'};
  }

  // Fungsi untuk mengetes koneksi dasar (ping)
  static Future<bool> testConnection() async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/users'),
            headers: {'Content-Type': 'application/json'},
          )
          .timeout(const Duration(seconds: 10));

      return response.statusCode == 200;
    } catch (e) {
      print('Error testing connection: $e');
      return false;
    }
  }

  // Fungsi untuk mengetes koneksi dengan detail response
  static Future<Map<String, dynamic>> testConnectionDetailed() async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/users'),
            headers: {'Content-Type': 'application/json'},
          )
          .timeout(const Duration(seconds: 10));

      return {
        'success': response.statusCode == 200,
        'statusCode': response.statusCode,
        'body': response.body,
        'headers': response.headers,
        'error': null,
      };
    } catch (e) {
      return {
        'success': false,
        'statusCode': null,
        'body': null,
        'headers': null,
        'error': e.toString(),
      };
    }
  }

  // Fungsi untuk mengetes endpoint tertentu
  static Future<Map<String, dynamic>> testEndpoint(String endpoint) async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/$endpoint'),
            headers: {'Content-Type': 'application/json'},
          )
          .timeout(const Duration(seconds: 10));

      return {
        'success': response.statusCode >= 200 && response.statusCode < 300,
        'statusCode': response.statusCode,
        'body': response.body,
        'url': '$baseUrl/$endpoint',
        'error': null,
      };
    } catch (e) {
      return {
        'success': false,
        'statusCode': null,
        'body': null,
        'url': '$baseUrl/$endpoint',
        'error': e.toString(),
      };
    }
  }

  // Fungsi untuk mengetes koneksi dengan timeout yang bisa diatur
  static Future<bool> testConnectionWithTimeout(Duration timeout) async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/users'),
            headers: {'Content-Type': 'application/json'},
          )
          .timeout(timeout);

      return response.statusCode == 200;
    } catch (e) {
      print('Connection timeout or error: $e');
      return false;
    }
  }

  // Fungsi untuk mengetes koneksi tanpa endpoint (hanya base URL)
  static Future<bool> testBaseUrlConnection() async {
    try {
      final response = await http
          .get(
            Uri.parse(baseUrl.replaceAll('/api', '')),
            headers: {'Content-Type': 'application/json'},
          )
          .timeout(const Duration(seconds: 10));

      return response.statusCode >= 200 && response.statusCode < 500;
    } catch (e) {
      print('Error testing base URL: $e');
      return false;
    }
  }
}
