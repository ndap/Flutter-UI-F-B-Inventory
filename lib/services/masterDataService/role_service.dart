import 'dart:convert';
import '../../utils/http_client_optimizer.dart';
import '../../models/position.dart';

class RoleService {
  static Map<String, Role> _parseRolesFromResponse(dynamic responseData) {
    final Map<String, Role> rolesMap = {};

    if (responseData is List) {
      for (final json in responseData) {
        try {
          final role = Role.fromJson(json);
          if (role.roleId.isNotEmpty && role.roleName.isNotEmpty) {
            rolesMap[role.roleId] = role;
          }
        } catch (e) {
          print('Error parsing role: $e');
        }
      }
    } else if (responseData is Map) {
      if (responseData.containsKey('data')) {
        final data = responseData['data'];
        if (data is List) {
          for (final json in data) {
            try {
              final role = Role.fromJson(json);
              if (role.roleId.isNotEmpty && role.roleName.isNotEmpty) {
                rolesMap[role.roleId] = role;
              }
            } catch (e) {
              print('Error parsing role: $e');
            }
          }
        } else if (data is Map &&
            data.containsKey('data') &&
            data['data'] is List) {
          final rolesList = data['data'] as List;
          for (final json in rolesList) {
            try {
              final role = Role.fromJson(json);
              if (role.roleId.isNotEmpty && role.roleName.isNotEmpty) {
                rolesMap[role.roleId] = role;
              }
            } catch (e) {
              print('Error parsing role: $e');
            }
          }
        }
      } else if (responseData.containsKey('roles') &&
          responseData['roles'] is List) {
        final roles = responseData['roles'] as List;
        for (final json in roles) {
          try {
            final role = Role.fromJson(json);
            if (role.roleId.isNotEmpty && role.roleName.isNotEmpty) {
              rolesMap[role.roleId] = role;
            }
          } catch (e) {
            print('Error parsing role: $e');
          }
        }
      }
    }

    return rolesMap;
  }

  static Future<Map<String, Role>> getRolesAsMap({
    int? page,
    int? perPage,
  }) async {
    try {
      final queryParams = <String, String>{};
      if (page != null) queryParams['page'] = page.toString();
      if (perPage != null) queryParams['per_page'] = perPage.toString();

      if (page == null && perPage == null) {
        queryParams['per_page'] = '1000';
      }

      final queryString = queryParams.entries
          .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
          .join('&');

      final response = await HttpClientOptimizer.makeRequest(
        'GET',
        '/role?$queryString',
        requireAuth: true,
        enableDeduplication: true,
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        return _parseRolesFromResponse(responseData);
      } else if (response.statusCode == 401) {
        throw Exception('Token tidak valid atau expired');
      } else {
        throw Exception('Gagal mengambil data role: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }

  static Future<List<Role>> getRoles() async {
    try {
      final rolesMap = await getRolesAsMap();
      return rolesMap.values.toList();
    } catch (e) {
      rethrow;
    }
  }

  static Future<Map<String, Role>> getAllRoles() async {
    try {
      final response = await HttpClientOptimizer.makeRequest(
        'GET',
        '/role?per_page=1000&all=true',
        requireAuth: true,
        enableDeduplication: true,
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        return _parseRolesFromResponse(responseData);
      } else if (response.statusCode == 401) {
        throw Exception('Token tidak valid atau expired');
      } else {
        throw Exception('Gagal mengambil semua role: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }

  static Future<Role?> getRoleById(String roleId) async {
    try {
      final rolesMap = await getRolesAsMap();
      return rolesMap[roleId];
    } catch (e) {
      rethrow;
    }
  }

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
      rethrow;
    }
  }

  static Future<bool> roleExists(String roleName) async {
    try {
      final rolesMap = await getRolesAsMap();
      return rolesMap.values.any(
        (role) => role.roleName.toLowerCase() == roleName.toLowerCase(),
      );
    } catch (e) {
      rethrow;
    }
  }

  static Future<Role?> getRoleByName(String roleName) async {
    try {
      final rolesMap = await getRolesAsMap();
      try {
        return rolesMap.values.firstWhere(
          (role) => role.roleName.toLowerCase() == roleName.toLowerCase(),
        );
      } catch (e) {
        return null;
      }
    } catch (e) {
      rethrow;
    }
  }

  static Future<bool> roleExistsById(String roleId) async {
    try {
      final rolesMap = await getRolesAsMap();
      return rolesMap.containsKey(roleId);
    } catch (e) {
      rethrow;
    }
  }
}
