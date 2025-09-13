import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../config/api.dart';
import '../../models/position.dart';
import '../../utils/http_client_optimizer.dart';
import '../user/auth_service.dart';

class PositionService {
  static Future<String?> _getAuthToken() async {
    return await AuthService.getValidToken();
  }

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

      final queryString = queryParams.entries
          .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
          .join('&');

      final response = await HttpClientOptimizer.makeRequest(
        'GET',
        '/positions?$queryString',
        requireAuth: true,
        enableDeduplication: true,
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
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  static Future<Map<String, dynamic>> getPositionById(String positionId) async {
    try {
      final response = await HttpClientOptimizer.makeRequest(
        'GET',
        '/positions/$positionId',
        requireAuth: true,
        enableDeduplication: true,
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
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  static Future<Map<String, dynamic>> createPosition({
    required String positionName,
    List<String>? roles,
  }) async {
    try {
      if (positionName.trim().isEmpty) {
        return {'success': false, 'message': 'Position name cannot be empty'};
      }

      final requestData = {
        'position_name': positionName.trim(),
        if (roles != null && roles.isNotEmpty) 'roles': roles,
      };

      final response = await HttpClientOptimizer.makeRequest(
        'POST',
        '/positions/add',
        body: jsonEncode(requestData),
        requireAuth: true,
        enableDeduplication: false,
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
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  static Future<Map<String, dynamic>> updatePosition({
    required String positionId,
    String? positionName,
    int? isActive,
    List<String>? roles,
  }) async {
    try {
      final requestData = <String, dynamic>{};
      if (positionName != null) requestData['position_name'] = positionName;
      if (isActive != null) requestData['isActive'] = isActive;
      if (roles != null && roles.isNotEmpty) requestData['roles'] = roles;

      final response = await HttpClientOptimizer.makeRequest(
        'POST',
        '/positions/$positionId/update',
        body: jsonEncode(requestData),
        requireAuth: true,
        enableDeduplication: false,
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
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  static Future<Map<String, dynamic>> deactivatePosition({
    required String positionId,
  }) async {
    try {
      final response = await HttpClientOptimizer.makeRequest(
        'DELETE',
        '/positions/$positionId/deactivate',
        requireAuth: true,
        enableDeduplication: false,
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
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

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

  static Future<Map<String, dynamic>> getRoles() async {
    try {
      final response = await HttpClientOptimizer.makeRequest(
        'GET',
        '/role',
        requireAuth: true,
        enableDeduplication: true,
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
      return {'success': false, 'message': 'Network error: ${e.toString()}'};
    }
  }

  static Future<Map<String, dynamic>> getActivePositions() async {
    return getAllPositions(isActive: 1);
  }

  static Future<Map<String, dynamic>> getInactivePositions() async {
    return getAllPositions(isActive: 0);
  }
}
