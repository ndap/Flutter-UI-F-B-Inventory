import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../api.dart';

class PositionService {
  // Helper untuk mendapatkan token dari SharedPreferences
  static Future<String?> _getAuthToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  // Get all positions (public endpoint but with optional auth for better data)
  static Future<Map<String, dynamic>> getAllPositions() async {
    try {
      // Try to get auth token for better data access
      final token = await _getAuthToken();
      
      Map<String, String> headers = {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };
      
      // Add auth header if token exists
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
      
      print('Making request to: ${Api.baseUrl}/positions');
      print('Headers: $headers');
      
      final response = await http.get(
        Uri.parse('${Api.baseUrl}/positions'),
        headers: headers,
      );
      
      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': responseData['data'] ?? responseData,
        };
      } else {
        return {
          'success': false,
          'message': responseData['message'] ?? 'Failed to get positions',
          'status_code': response.statusCode,
        };
      }
    } catch (e) {
      print('Error in getAllPositions: $e');
      return {
        'success': false,
        'message': 'Network error: $e',
      };
    }
  }

  // Get single position by ID (authenticated)
  static Future<Map<String, dynamic>> getPositionById(String positionId) async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        return {'success': false, 'message': 'No auth token found'};
      }

      final response = await http.get(
        Uri.parse('${Api.baseUrl}/positions/$positionId'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': responseData['data'] ?? responseData,
        };
      } else {
        return {
          'success': false,
          'message': responseData['message'] ?? 'Failed to get position',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: $e',
      };
    }
  }

  // Create new position (authenticated)
  static Future<Map<String, dynamic>> createPosition({
    required String positionName,
    List<String>? roles,
  }) async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        return {'success': false, 'message': 'No auth token found'};
      }

      // Get available roles first if none provided
      List<String> roleIds = roles ?? [];
      if (roleIds.isEmpty) {
        final rolesResult = await getRoles();
        if (rolesResult['success'] && rolesResult['data'] != null) {
          final List<dynamic> availableRoles = rolesResult['data'];
          if (availableRoles.isNotEmpty) {
            // Use the first available role as default
            roleIds = [availableRoles.first['role_id']];
          }
        }
      }

      final requestData = {
        'position_name': positionName,
        'roles': roleIds,
      };

      final response = await http.post(
        Uri.parse('${Api.baseUrl}/positions/add'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(requestData),
      );

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'data': responseData['data'],
          'message': responseData['message'] ?? 'Position created successfully',
        };
      } else {
        return {
          'success': false,
          'message': responseData['message'] ?? 'Failed to create position',
          'errors': responseData['errors'],
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: $e',
      };
    }
  }

  // Update position (authenticated)
  static Future<Map<String, dynamic>> updatePosition({
    required String positionId,
    String? positionName,
    bool? isActive,
  }) async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        return {'success': false, 'message': 'No auth token found'};
      }

      final requestData = <String, dynamic>{};
      if (positionName != null) requestData['position_name'] = positionName;
      if (isActive != null) requestData['isActive'] = isActive;

      final response = await http.put(
        Uri.parse('${Api.baseUrl}/positions/$positionId/update'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(requestData),
      );

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': responseData,
          'message': 'Position updated successfully',
        };
      } else {
        return {
          'success': false,
          'message': responseData['message'] ?? 'Failed to update position',
          'errors': responseData['errors'],
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: $e',
      };
    }
  }

  // Toggle position status (activate/deactivate)
  static Future<Map<String, dynamic>> togglePositionStatus({
    required String positionId,
    required bool isActive,
  }) async {
    return updatePosition(
      positionId: positionId,
      isActive: isActive,
    );
  }

  // Get roles for dropdown (if needed)
  static Future<Map<String, dynamic>> getRoles() async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        return {'success': false, 'message': 'No auth token found'};
      }

      final response = await http.get(
        Uri.parse('${Api.baseUrl}/role'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': responseData['data'] ?? responseData,
        };
      } else {
        return {
          'success': false,
          'message': responseData['message'] ?? 'Failed to get roles',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: $e',
      };
    }
  }
}