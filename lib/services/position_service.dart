import 'dart:convert';
import 'package:http/http.dart' as http;
import '../api.dart';
import '../models/position.dart';
import 'auth_service.dart';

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
    int? isActive, // Changed from bool? to int?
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
      if (positionId != null && positionId.isNotEmpty)
        queryParams['position_id'] = positionId;
      if (positionName != null && positionName.isNotEmpty)
        queryParams['position_name'] = positionName;
      if (isActive != null)
        queryParams['isActive'] = isActive
            .toString(); // Send as string "1" or "0"
      if (createdByUser != null && createdByUser.isNotEmpty)
        queryParams['created_by_user'] = createdByUser;
      if (startDate != null && startDate.isNotEmpty)
        queryParams['start_date'] = startDate;
      if (endDate != null && endDate.isNotEmpty)
        queryParams['end_date'] = endDate;
      if (sortBy != null) queryParams['sort_by'] = sortBy;
      if (sortOrder != null) queryParams['sort_order'] = sortOrder;
      if (perPage != null) queryParams['per_page'] = perPage.toString();

      final uri = Uri.parse(
        '${Api.baseUrl}/positions',
      ).replace(queryParameters: queryParams);

      print('Making request to: $uri');

      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('getAllPositions response status: ${response.statusCode}');
      print('getAllPositions response body: ${response.body}');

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
      print('Error in getAllPositions: $e');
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

      print('getPositionById response status: ${response.statusCode}');
      print('getPositionById response body: ${response.body}');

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
      print('Error in getPositionById: $e');
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  // Create new position (POST /positions/add)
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
        return {'success': false, 'message': 'No auth token found'};
      }

      final requestData = {
        'position_name': positionName.trim(),
        if (roles != null && roles.isNotEmpty) 'roles': roles,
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
      print('Error in createPosition: $e');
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
      if (isActive != null)
        requestData['isActive'] = isActive; // Send as tinyint (0 or 1)
      if (roles != null && roles.isNotEmpty) requestData['roles'] = roles;

      print('Updating position $positionId with data: $requestData');

      // Use POST method for updates as backend expects POST /{id}/update
      final response = await http.post(
        Uri.parse('${Api.baseUrl}/positions/$positionId/update'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(requestData),
      );

      print('updatePosition response status: ${response.statusCode}');
      print('updatePosition response body: ${response.body}');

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
      print('Error in updatePosition: $e');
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

      print('Deactivating position $positionId');

      final response = await http.delete(
        Uri.parse('${Api.baseUrl}/positions/$positionId/deactivate'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('deactivatePosition response status: ${response.statusCode}');
      print('deactivatePosition response body: ${response.body}');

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
      print('Error in deactivatePosition: $e');
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  // Toggle position status (activate/deactivate)
  static Future<Map<String, dynamic>> togglePositionStatus({
    required String positionId,
    required int isActive, // Changed from bool to int
  }) async {
    if (isActive == 1) {
      // For activation, use update method
      return updatePosition(positionId: positionId, isActive: 1);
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

      print('getRoles response status: ${response.statusCode}');
      print('getRoles response body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        final List<Role> roles = (responseData['data'] as List)
            .map((json) => Role.fromJson(json))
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
      print('Error in getRoles: $e');
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  // Search positions with filters
  static Future<Map<String, dynamic>> searchPositions({
    String? search,
    String? positionId,
    String? positionName,
    int? isActive, // Changed from bool? to int?
    String? createdByUser,
    String? startDate,
    String? endDate,
    String? sortBy = 'position_name',
    String? sortOrder = 'asc',
    int? perPage = 15,
  }) async {
    return getAllPositions(
      search: search,
      positionId: positionId,
      positionName: positionName,
      isActive: isActive,
      createdByUser: createdByUser,
      startDate: startDate,
      endDate: endDate,
      sortBy: sortBy,
      sortOrder: sortOrder,
      perPage: perPage,
    );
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
