import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../api.dart';
import '../models/position.dart';

class RoleService {
  static const String baseUrl = Api.baseUrl;

  // Helper method to parse roles from response data
  static Map<String, Role> _parseRolesFromResponse(dynamic responseData) {
    final Map<String, Role> rolesMap = {};

    if (responseData is List) {
      // Direct array response
      for (final json in responseData) {
        try {
          final role = Role.fromJson(json);
          if (role.roleId.isNotEmpty && role.roleName.isNotEmpty) {
            rolesMap[role.roleId] = role;
          }
        } catch (e) {
          debugPrint('Failed to parse role from JSON: $e');
        }
      }
    } else if (responseData is Map) {
      // Handle different response structures
      if (responseData.containsKey('data')) {
        final data = responseData['data'];
        if (data is List) {
          // Format: { "data": [...] }
          for (final json in data) {
            try {
              final role = Role.fromJson(json);
              if (role.roleId.isNotEmpty && role.roleName.isNotEmpty) {
                rolesMap[role.roleId] = role;
              }
            } catch (e) {
              debugPrint('Failed to parse role from JSON: $e');
            }
          }
        } else if (data is Map &&
            data.containsKey('data') &&
            data['data'] is List) {
          // Format: { "data": { "data": [...], "pagination": {...} } }
          final rolesList = data['data'] as List;
          for (final json in rolesList) {
            try {
              final role = Role.fromJson(json);
              if (role.roleId.isNotEmpty && role.roleName.isNotEmpty) {
                rolesMap[role.roleId] = role;
              }
            } catch (e) {
              debugPrint('Failed to parse role from JSON: $e');
            }
          }
        }
      } else if (responseData.containsKey('roles') &&
          responseData['roles'] is List) {
        // Format: { "roles": [...] }
        final roles = responseData['roles'] as List;
        for (final json in roles) {
          try {
            final role = Role.fromJson(json);
            if (role.roleId.isNotEmpty && role.roleName.isNotEmpty) {
              rolesMap[role.roleId] = role;
            }
          } catch (e) {
            debugPrint('Failed to parse role from JSON: $e');
          }
        }
      }
    }

    return rolesMap;
  }

  // Get all roles as Map
  static Future<Map<String, Role>> getRolesAsMap({
    int? page,
    int? perPage,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token == null) {
        throw Exception('Token tidak ditemukan');
      }

      final queryParams = <String, String>{};
      if (page != null) queryParams['page'] = page.toString();
      if (perPage != null) queryParams['per_page'] = perPage.toString();

      // If no pagination specified, request a large number to get all roles
      if (page == null && perPage == null) {
        queryParams['per_page'] = '1000';
      }

      final uri = Uri.parse(
        '$baseUrl/role',
      ).replace(queryParameters: queryParams);

      final response = await http
          .get(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        return _parseRolesFromResponse(responseData);
      } else if (response.statusCode == 401) {
        throw Exception('Token tidak valid atau expired');
      } else {
        throw Exception('Gagal mengambil data role: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('RoleService.getRolesAsMap error: $e');
      rethrow;
    }
  }

  // Get all roles as List (for backward compatibility)
  static Future<List<Role>> getRoles() async {
    try {
      final rolesMap = await getRolesAsMap();
      return rolesMap.values.toList();
    } catch (e) {
      debugPrint('RoleService.getRoles error: $e');
      rethrow;
    }
  }

  // Get all roles without pagination - optimized for complete list
  static Future<Map<String, Role>> getAllRoles() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token == null) {
        throw Exception('Token tidak ditemukan');
      }

      final uri = Uri.parse(
        '$baseUrl/role',
      ).replace(queryParameters: {'per_page': '1000', 'all': 'true'});

      final response = await http
          .get(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 60));

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        return _parseRolesFromResponse(responseData);
      } else if (response.statusCode == 401) {
        throw Exception('Token tidak valid atau expired');
      } else {
        throw Exception('Gagal mengambil semua role: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('RoleService.getAllRoles error: $e');
      rethrow;
    }
  }

  // Get role by ID
  static Future<Role?> getRoleById(String roleId) async {
    try {
      final rolesMap = await getRolesAsMap();
      return rolesMap[roleId];
    } catch (e) {
      debugPrint('RoleService.getRoleById error: $e');
      rethrow;
    }
  }

  // Search roles by name
  static Future<List<Role>> searchRolesByName(String searchTerm) async {
    try {
      final rolesMap = await getRolesAsMap();
      return rolesMap.values
          .where(
            (role) =>
                role.roleName.toLowerCase().contains(searchTerm.toLowerCase()),
          )
          .toList();
    } catch (e) {
      debugPrint('RoleService.searchRolesByName error: $e');
      rethrow;
    }
  }

  // Check if role exists
  static Future<bool> roleExists(String roleName) async {
    try {
      final rolesMap = await getRolesAsMap();
      return rolesMap.values.any(
        (role) => role.roleName.toLowerCase() == roleName.toLowerCase(),
      );
    } catch (e) {
      debugPrint('RoleService.roleExists error: $e');
      rethrow;
    }
  }

  // Get role by name
  static Future<Role?> getRoleByName(String roleName) async {
    try {
      final rolesMap = await getRolesAsMap();
      try {
        return rolesMap.values.firstWhere(
          (role) => role.roleName.toLowerCase() == roleName.toLowerCase(),
        );
      } catch (e) {
        return null; // Role tidak ditemukan
      }
    } catch (e) {
      debugPrint('RoleService.getRoleByName error: $e');
      rethrow;
    }
  }

  // Check if role exists by ID
  static Future<bool> roleExistsById(String roleId) async {
    try {
      final rolesMap = await getRolesAsMap();
      return rolesMap.containsKey(roleId);
    } catch (e) {
      debugPrint('RoleService.roleExistsById error: $e');
      rethrow;
    }
  }
}
