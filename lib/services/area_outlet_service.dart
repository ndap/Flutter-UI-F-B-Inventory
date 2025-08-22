import 'dart:convert';
import 'package:http/http.dart' as http;
import '../api.dart';

class AreaOutletService {
  static const String baseUrl = 'http://127.0.0.1:8000/api';

  // Get all area outlets
  static Future<Map<String, dynamic>> getAllAreaOutlets() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/area-outlets'),
        headers: await _getHeaders(),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return {'success': true, 'data': data['data'] ?? []};
      } else {
        return {'success': false, 'message': 'Failed to fetch area outlets'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  // Get area outlet by ID
  static Future<Map<String, dynamic>> getAreaOutletById(String id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/area-outlets/$id'),
        headers: await _getHeaders(),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return {'success': true, 'data': data['data']};
      } else {
        return {'success': false, 'message': 'Failed to fetch area outlet'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  // Create new area outlet
  static Future<Map<String, dynamic>> createAreaOutlet(
    Map<String, dynamic> data,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/area-outlets'),
        headers: await _getHeaders(),
        body: json.encode(data),
      );

      if (response.statusCode == 201) {
        final responseData = json.decode(response.body);
        return {
          'success': true,
          'data': responseData['data'],
          'message': 'Area outlet created successfully',
        };
      } else {
        final errorData = json.decode(response.body);
        return {
          'success': false,
          'message': errorData['message'] ?? 'Failed to create area outlet',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  // Update area outlet
  static Future<Map<String, dynamic>> updateAreaOutlet(
    String id,
    Map<String, dynamic> data,
  ) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/area-outlets/$id'),
        headers: await _getHeaders(),
        body: json.encode(data),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        return {
          'success': true,
          'data': responseData['data'],
          'message': 'Area outlet updated successfully',
        };
      } else {
        final errorData = json.decode(response.body);
        return {
          'success': false,
          'message': errorData['message'] ?? 'Failed to update area outlet',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  // Delete area outlet
  static Future<Map<String, dynamic>> deleteAreaOutlet(String id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/area-outlets/$id'),
        headers: await _getHeaders(),
      );

      if (response.statusCode == 200) {
        return {'success': true, 'message': 'Area outlet deleted successfully'};
      } else {
        final errorData = json.decode(response.body);
        return {
          'success': false,
          'message': errorData['message'] ?? 'Failed to delete area outlet',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  // Toggle area outlet status
  static Future<Map<String, dynamic>> toggleAreaOutletStatus(String id) async {
    try {
      final response = await http.patch(
        Uri.parse('$baseUrl/area-outlets/$id/toggle-status'),
        headers: await _getHeaders(),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        return {
          'success': true,
          'data': responseData['data'],
          'message': 'Area outlet status updated successfully',
        };
      } else {
        final errorData = json.decode(response.body);
        return {
          'success': false,
          'message':
              errorData['message'] ?? 'Failed to update area outlet status',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  // Get headers with authentication token
  static Future<Map<String, String>> _getHeaders() async {
    // You might want to get this from your auth service
    // For now, returning basic headers
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      // 'Authorization': 'Bearer $token', // Add when auth is implemented
    };
  }
}
