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

  // Get all positions (optional authentication)
  static Future<Map<String, dynamic>> getAllPositions({
    bool requireAuth = false,
  }) async {
    try {
      Map<String, String> headers = {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

      if (requireAuth) {
        final token = await _getAuthToken();
        if (token == null) {
          print('Error: No auth token found for getAllPositions');
          return {'success': false, 'message': 'No auth token found'};
        }
        headers['Authorization'] = 'Bearer $token';
      }

      print('Making request to: ${Api.baseUrl}/positions (requireAuth: $requireAuth)');

      final response = await http.get(
        Uri.parse('${Api.baseUrl}/positions'),
        headers: headers,
      );

      print('getAllPositions response status: ${response.statusCode}');
      print('getAllPositions response body: ${response.body}');

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true, 
          'data': responseData['data'] ?? responseData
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
      return {'success': false, 'message': 'Network error: $e'};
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
      // Validate input
      if (positionName.trim().isEmpty) {
        return {'success': false, 'message': 'Position name cannot be empty'};
      }

      final token = await _getAuthToken();
      if (token == null) {
        print('Error: No auth token found for createPosition');
        return {'success': false, 'message': 'No auth token found'};
      }

      // Get available roles first if none provided
      List<String> roleIds = roles ?? [];
      if (roleIds.isEmpty) {
        print('No roles provided, fetching available roles...');
        final rolesResult = await getRoles();
        if (rolesResult['success'] && rolesResult['data'] != null) {
          final List<dynamic> availableRoles = rolesResult['data'];
          if (availableRoles.isNotEmpty) {
            // Use the first available role as default
            roleIds = [availableRoles.first['role_id']];
            print('Using default role: ${roleIds.first}');
          }
        }
      }

      final requestData = {
        'position_name': positionName.trim(),
        'roles': roleIds,
      };

      print('Creating position with data: $requestData');

      final response = await http.post(
        Uri.parse('${Api.baseUrl}/positions/add'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(requestData),
      );

      print('createPosition response status: ${response.statusCode}');
      print('createPosition response body: ${response.body}');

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
          'status_code': response.statusCode,
        };
      }
    } catch (e) {
      print('Error in createPosition: $e');
      return {
        'success': false,
        'message': 'Network error: $e',
      };
    }
  }

  // Update position (authenticated) - Using POST method as per API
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

      print('Updating position $positionId with data: $requestData');

      final response = await http.post(
        Uri.parse('${Api.baseUrl}/positions/$positionId/update'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(requestData),
      );

      print('Update response status: ${response.statusCode}');
      print('Update response body: ${response.body}');

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': responseData['data'] ?? responseData,
          'message': responseData['message'] ?? 'Position updated successfully',
        };
      } else {
        return {
          'success': false,
          'message': responseData['message'] ?? 'Failed to update position',
          'errors': responseData['errors'],
        };
      }
    } catch (e) {
      print('Error in updatePosition: $e');
      return {
        'success': false,
        'message': 'Network error: $e',
      };
    }
  }

  // Deactivate position (authenticated) - Using DELETE method as per API
  static Future<Map<String, dynamic>> deactivatePosition({
    required String positionId,
  }) async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        return {'success': false, 'message': 'No auth token found'};
      }

      print('Deactivating position $positionId');

      final response = await http.delete(
        Uri.parse('${Api.baseUrl}/positions/$positionId/deactivate'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('Deactivate response status: ${response.statusCode}');
      print('Deactivate response body: ${response.body}');

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': responseData['data'] ?? responseData,
          'message': responseData['message'] ?? 'Position deactivated successfully',
        };
      } else {
        return {
          'success': false,
          'message': responseData['message'] ?? 'Failed to deactivate position',
          'errors': responseData['errors'],
        };
      }
    } catch (e) {
      print('Error in deactivatePosition: $e');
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
    if (isActive) {
      // For activation, use update method
      return updatePosition(
        positionId: positionId,
        isActive: true,
      );
    } else {
      // For deactivation, use deactivate method
      return deactivatePosition(positionId: positionId);
    }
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