import 'dart:convert';
import 'package:http/http.dart' as http;
import '../api.dart';
import '../models/position.dart';
import 'authService/auth_service.dart';

class PositionService {
  // Helper untuk mendapatkan token yang valid menggunakan AuthService
  static Future<String?> _getAuthToken() async {
    return await AuthService.getValidToken();
  }

  // Get all positions (GET /positions)
  static Future<Map<String, dynamic>> getAllPositions({
    String? search,
    String? positionId,
    String? positionName,
    int? isActive,
    String? createdByUser,
    String? startDate,
    String? endDate,
    String? sortBy = 'position_name',
    String? sortOrder = 'asc',
    int? perPage = 15,
  }) async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        return {'success': false, 'message': 'No auth token found'};
      }

      // Build query parameters
      final queryParams = <String, String>{};
      if (search != null && search.isNotEmpty) queryParams['search'] = search;
      if (positionId != null && positionId.isNotEmpty) {
        queryParams['position_id'] = positionId;
      }
      if (positionName != null && positionName.isNotEmpty) {
        queryParams['position_name'] = positionName;
      }
      if (isActive != null) {
        queryParams['isActive'] = isActive.toString();
      }
      if (createdByUser != null && createdByUser.isNotEmpty) {
        queryParams['created_by_user'] = createdByUser;
      }
      if (startDate != null && startDate.isNotEmpty) {
        queryParams['start_date'] = startDate;
      }
      if (endDate != null && endDate.isNotEmpty) {
        queryParams['end_date'] = endDate;
      }
      if (sortBy != null) {
        queryParams['sort_by'] = sortBy;
      }
      if (sortOrder != null) {
        queryParams['sort_order'] = sortOrder;
      }
      if (perPage != null) {
        queryParams['per_page'] = perPage.toString();
      }

      final uri = Uri.parse(
        '${Api.baseUrl}/positions',
      ).replace(queryParameters: queryParams);

      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        final List<Position> positions = (responseData['data'] as List)
            .map((json) => Position.fromJson(json))
            .toList();

        return {
          'success': true,
          'data': positions,
          'pagination': responseData['pagination'],
        };
      } else {
        final responseData = jsonDecode(response.body);
        return {
          'success': false,
          'message': responseData['message'] ?? 'Failed to get positions',
          'status_code': response.statusCode,
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  // Get single position by ID (GET /positions/{id})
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

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        final Position position = Position.fromJson(
          responseData['data'] ?? responseData,
        );
        return {'success': true, 'data': position};
      } else {
        final responseData = jsonDecode(response.body);
        return {
          'success': false,
          'message': responseData['message'] ?? 'Failed to get position',
          'status_code': response.statusCode,
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  // Create new position (POST /positions/add)
  static Future<Map<String, dynamic>> createPosition({
    required String positionName,
    List<String>? roles,
  }) async {
    try {
      if (positionName.trim().isEmpty) {
        return {'success': false, 'message': 'Position name cannot be empty'};
      }

      final token = await _getAuthToken();
      if (token == null) {
        return {'success': false, 'message': 'No auth token found'};
      }

      final requestData = {
        'position_name': positionName.trim(),
        if (roles != null && roles.isNotEmpty) 'roles': roles,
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

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = jsonDecode(response.body);
        final Position position = Position.fromJson(responseData['data']);
        return {
          'success': true,
          'data': position,
          'message': responseData['message'] ?? 'Position created successfully',
        };
      } else {
        final responseData = jsonDecode(response.body);
        return {
          'success': false,
          'message': responseData['message'] ?? 'Failed to create position',
          'errors': responseData['errors'],
          'status_code': response.statusCode,
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  // Update position (POST /positions/{id}/update)
  static Future<Map<String, dynamic>> updatePosition({
    required String positionId,
    String? positionName,
    int? isActive,
    List<String>? roles,
  }) async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        return {'success': false, 'message': 'No auth token found'};
      }

      final requestData = <String, dynamic>{};
      if (positionName != null) requestData['position_name'] = positionName;
      if (isActive != null) requestData['isActive'] = isActive;
      if (roles != null && roles.isNotEmpty) requestData['roles'] = roles;

      final response = await http.post(
        Uri.parse('${Api.baseUrl}/positions/$positionId/update'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(requestData),
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        final Position position = Position.fromJson(responseData['data']);
        return {
          'success': true,
          'data': position,
          'message': responseData['message'] ?? 'Position updated successfully',
        };
      } else {
        final responseData = jsonDecode(response.body);
        return {
          'success': false,
          'message': responseData['message'] ?? 'Failed to update position',
          'errors': responseData['errors'],
          'status_code': response.statusCode,
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  // Deactivate position (DELETE /positions/{id}/deactivate)
  static Future<Map<String, dynamic>> deactivatePosition({
    required String positionId,
  }) async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        return {'success': false, 'message': 'No auth token found'};
      }

      final response = await http.delete(
        Uri.parse('${Api.baseUrl}/positions/$positionId/deactivate'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        final Position position = Position.fromJson(responseData['data']);
        return {
          'success': true,
          'data': position,
          'message':
              responseData['message'] ?? 'Position deactivated successfully',
        };
      } else {
        final responseData = jsonDecode(response.body);
        return {
          'success': false,
          'message': responseData['message'] ?? 'Failed to deactivate position',
          'errors': responseData['errors'],
          'status_code': response.statusCode,
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  // Toggle position status (activate/deactivate)
  static Future<Map<String, dynamic>> togglePositionStatus({
    required String positionId,
    required int isActive,
  }) async {
    if (isActive == 1) {
      return updatePosition(positionId: positionId, isActive: 1);
    } else {
      return deactivatePosition(positionId: positionId);
    }
  }

  // Get roles for dropdown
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

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        final List<dynamic> rolesData = responseData['data'] as List;
        final List<Map<String, dynamic>> roles = rolesData
            .map((json) => json as Map<String, dynamic>)
            .toList();
        return {'success': true, 'data': roles};
      } else {
        final responseData = jsonDecode(response.body);
        return {
          'success': false,
          'message': responseData['message'] ?? 'Failed to get roles',
          'status_code': response.statusCode,
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  // Get active positions only
  static Future<Map<String, dynamic>> getActivePositions() async {
    return getAllPositions(isActive: 1);
  }

  // Get inactive positions only
  static Future<Map<String, dynamic>> getInactivePositions() async {
    return getAllPositions(isActive: 0);
  }
}
