import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../api.dart';
import 'auth_service.dart';

class RoleService {
  static Future<String?> _getAuthToken() async {
    return await AuthService.getValidToken();
  }

  // Get all roles
  static Future<Map<String, dynamic>> getAllRoles() async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) {
        print('Error: No auth token found for getAllRoles');
        return {'success': false, 'message': 'No auth token found'};
      }

      print('Making request to: ${Api.baseUrl}/role');
      
      final response = await http.get(
        Uri.parse('${Api.baseUrl}/role'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('getAllRoles response status: ${response.statusCode}');
      print('getAllRoles response body: ${response.body}');

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true, 
          'data': responseData['data'] ?? responseData
        };
      } else {
        return {
          'success': false,
          'message': responseData['message'] ?? 'Failed to get roles',
          'status_code': response.statusCode,
        };
      }
    } catch (e) {
      print('Error in getAllRoles: $e');
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  // Create new role
  static Future<Map<String, dynamic>> createRole({
    required String roleName,
    List<Map<String, dynamic>>? actions,
  }) async {
    try {
      // Validate input
      if (roleName.trim().isEmpty) {
        return {'success': false, 'message': 'Role name cannot be empty'};
      }

      final token = await _getAuthToken();
      if (token == null) {
        print('Error: No auth token found for createRole');
        return {'success': false, 'message': 'No auth token found'};
      }

      final requestData = {
        'role_name': roleName.trim(),
        'actions': actions ?? []
      };
      
      print('Creating role with data: $requestData');

      final response = await http.post(
        Uri.parse('${Api.baseUrl}/role/add'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(requestData),
      );

      print('createRole response status: ${response.statusCode}');
      print('createRole response body: ${response.body}');

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'data': responseData['data'],
          'message': responseData['message'] ?? 'Role created successfully',
        };
      } else {
        return {
          'success': false,
          'message': responseData['message'] ?? 'Failed to create role',
          'errors': responseData['errors'],
          'status_code': response.statusCode,
        };
      }
    } catch (e) {
      print('Error in createRole: $e');
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  // Update role
  static Future<Map<String, dynamic>> updateRole({
    required String roleId,
    required String roleName,
  }) async {
    try {
      // Validate input
      if (roleId.trim().isEmpty) {
        return {'success': false, 'message': 'Role ID cannot be empty'};
      }
      if (roleName.trim().isEmpty) {
        return {'success': false, 'message': 'Role name cannot be empty'};
      }

      final token = await _getAuthToken();
      if (token == null) {
        print('Error: No auth token found for updateRole');
        return {'success': false, 'message': 'No auth token found'};
      }

      final requestData = {'role_name': roleName.trim()};
      
      print('Updating role $roleId with data: $requestData');

      final response = await http.put(
        Uri.parse('${Api.baseUrl}/role/$roleId/update'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(requestData),
      );

      print('updateRole response status: ${response.statusCode}');
      print('updateRole response body: ${response.body}');

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': responseData['data'],
          'message': responseData['message'] ?? 'Role updated successfully',
        };
      } else {
        return {
          'success': false,
          'message': responseData['message'] ?? 'Failed to update role',
          'errors': responseData['errors'],
          'status_code': response.statusCode,
        };
      }
    } catch (e) {
      debugPrint('Error in updateRole: $e');
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  // Delete role
  static Future<Map<String, dynamic>> deleteRole({
    required String roleId,
  }) async {
    try {
      // Validate input
      if (roleId.trim().isEmpty) {
        return {'success': false, 'message': 'Role ID cannot be empty'};
      }

      final token = await _getAuthToken();
      if (token == null) {
        print('Error: No auth token found for deleteRole');
        return {'success': false, 'message': 'No auth token found'};
      }

      print('Deleting role with ID: $roleId');

      final response = await http.delete(
        Uri.parse('${Api.baseUrl}/role/$roleId/delete'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('deleteRole response status: ${response.statusCode}');
      print('deleteRole response body: ${response.body}');

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': responseData['message'] ?? 'Role deleted successfully',
        };
      } else {
        return {
          'success': false,
          'message': responseData['message'] ?? 'Failed to delete role',
          'status_code': response.statusCode,
          'errors': responseData['errors'],
        };
      }
    } catch (e) {
      print('Error in deleteRole: $e');
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  // Get role by ID
  static Future<Map<String, dynamic>> getRoleById({
    required String roleId,
  }) async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        return {'success': false, 'message': 'No auth token found'};
      }

      final response = await http.get(
        Uri.parse('${Api.baseUrl}/role/$roleId'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'data': responseData['data']};
      } else {
        return {
          'success': false,
          'message': responseData['message'] ?? 'Failed to get role',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  // Get available actions
  static Future<Map<String, dynamic>> getActions() async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        return {'success': false, 'message': 'No auth token found'};
      }

      final response = await http.get(
        Uri.parse('${Api.baseUrl}/role-actions'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'data': responseData['data'] ?? responseData};
      } else {
        return {
          'success': false,
          'message': responseData['message'] ?? 'Failed to get actions',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }
}
