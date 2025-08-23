import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../api.dart';
import '../models/position.dart';

class RoleService {
  static const String baseUrl = Api.baseUrl;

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

      // Build query parameters - if no pagination specified, get all roles
      final queryParams = <String, String>{};
      if (page != null) queryParams['page'] = page.toString();
      if (perPage != null) queryParams['per_page'] = perPage.toString();

      // If no pagination specified, request a large number to get all roles
      if (page == null && perPage == null) {
        queryParams['per_page'] = '1000'; // Request up to 1000 roles to get all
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
        final dynamic responseData = jsonDecode(response.body);
        debugPrint(
          'RoleService response data type: ${responseData.runtimeType}',
        );
        debugPrint('RoleService response data: $responseData');

        final Map<String, Role> rolesMap = {};

        // Handle different response structures
        if (responseData is List) {
          // Response berupa array langsung
          for (final json in responseData) {
            try {
              final role = Role.fromJson(json);
              // Only add role if it has valid ID and name
              if (role.roleId.isNotEmpty && role.roleName.isNotEmpty) {
                rolesMap[role.roleId] = role;
                print('DEBUG: Added role: ${role.roleId} = ${role.roleName}');
              } else {
                print(
                  'WARNING: Skipping invalid role: ${role.roleId} = ${role.roleName}',
                );
              }
            } catch (e) {
              print('ERROR: Failed to parse role from JSON: $json, Error: $e');
            }
          }
        } else if (responseData is Map) {
          // Response berupa object dengan key 'data' atau struktur lain
          if (responseData.containsKey('data') && responseData['data'] is Map) {
            // Response dengan format { "data": { "data": [...], "pagination": {...} } }
            final dataObject = responseData['data'];
            if (dataObject.containsKey('data') && dataObject['data'] is List) {
              final List<dynamic> rolesList = dataObject['data'];
              print(
                'DEBUG: Found nested data structure with ${rolesList.length} roles',
              );

              for (final json in rolesList) {
                try {
                  final role = Role.fromJson(json);
                  // Only add role if it has valid ID and name
                  if (role.roleId.isNotEmpty && role.roleName.isNotEmpty) {
                    rolesMap[role.roleId] = role;
                    print(
                      'DEBUG: Added role: ${role.roleId} = ${role.roleName}',
                    );
                  } else {
                    print(
                      'WARNING: Skipping invalid role: ${role.roleId} = ${role.roleName}',
                    );
                  }
                } catch (e) {
                  print(
                    'ERROR: Failed to parse role from JSON: $json, Error: $e',
                  );
                }
              }
            } else if (dataObject['data'] is List) {
              // Response dengan format { "data": [...] }
              final List<dynamic> data = dataObject['data'];
              for (final json in data) {
                try {
                  final role = Role.fromJson(json);
                  // Only add role if it has valid ID and name
                  if (role.roleId.isNotEmpty && role.roleName.isNotEmpty) {
                    rolesMap[role.roleId] = role;
                    print(
                      'DEBUG: Added role: ${role.roleId} = ${role.roleName}',
                    );
                  } else {
                    print(
                      'WARNING: Skipping invalid role: ${role.roleId} = ${role.roleName}',
                    );
                  }
                } catch (e) {
                  print(
                    'ERROR: Failed to parse role from JSON: $json, Error: $e',
                  );
                }
              }
            }
          } else if (responseData.containsKey('data') &&
              responseData['data'] is List) {
            // Response dengan format { "data": [...] }
            final List<dynamic> data = responseData['data'];
            for (final json in data) {
              try {
                final role = Role.fromJson(json);
                // Only add role if it has valid ID and name
                if (role.roleId.isNotEmpty && role.roleName.isNotEmpty) {
                  rolesMap[role.roleId] = role;
                  print('DEBUG: Added role: ${role.roleId} = ${role.roleName}');
                } else {
                  print(
                    'WARNING: Skipping invalid role: ${role.roleId} = ${role.roleName}',
                  );
                }
              } catch (e) {
                print(
                  'ERROR: Failed to parse role from JSON: $json, Error: $e',
                );
              }
            }
          } else if (responseData.containsKey('roles') &&
              responseData['roles'] is List) {
            // Response dengan format { "roles": [...] }
            final List<dynamic> data = responseData['roles'];
            for (final json in data) {
              try {
                final role = Role.fromJson(json);
                // Only add role if it has valid ID and name
                if (role.roleId.isNotEmpty && role.roleName.isNotEmpty) {
                  rolesMap[role.roleId] = role;
                  print('DEBUG: Added role: ${role.roleId} = ${role.roleName}');
                } else {
                  print(
                    'WARNING: Skipping invalid role: ${role.roleId} = ${role.roleName}',
                  );
                }
              } catch (e) {
                print(
                  'ERROR: Failed to parse role from JSON: $json, Error: $e',
                );
              }
            }
          } else {
            // Response dengan format lain, coba parse langsung
            print(
              'Unexpected response format, attempting to parse as role list',
            );
            for (final entry in responseData.entries) {
              if (entry.value is Map) {
                try {
                  final role = Role.fromJson(entry.value);
                  // Only add role if it has valid ID and name
                  if (role.roleId.isNotEmpty && role.roleName.isNotEmpty) {
                    rolesMap[role.roleId] = role;
                    print(
                      'DEBUG: Added role: ${role.roleId} = ${role.roleName}',
                    );
                  } else {
                    print(
                      'WARNING: Skipping invalid role: ${role.roleId} = ${role.roleName}',
                    );
                  }
                } catch (e) {
                  print(
                    'ERROR: Failed to parse role from entry: ${entry.key}, Error: $e',
                  );
                }
              }
            }
          }
        }

        debugPrint('Parsed ${rolesMap.length} roles');
        return rolesMap;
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

      // Request all roles in one call
      final uri = Uri.parse('$baseUrl/role').replace(
        queryParameters: {
          'per_page': '1000', // Request large number to get all roles
          'all': 'true', // Signal to backend to return all roles
        },
      );

      print('DEBUG: getAllRoles calling URL: $uri');

      final response = await http
          .get(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(
            const Duration(seconds: 60),
          ); // Longer timeout for large data

      print('DEBUG: getAllRoles response status: ${response.statusCode}');
      print('DEBUG: getAllRoles response body: ${response.body}');

      if (response.statusCode == 200) {
        final dynamic responseData = jsonDecode(response.body);
        debugPrint(
          'getAllRoles response data type: ${responseData.runtimeType}',
        );
        debugPrint('getAllRoles response data: $responseData');

        final Map<String, Role> rolesMap = {};

        // Handle different response structures - same logic as getRolesAsMap
        if (responseData is List) {
          // Response berupa array langsung
          print('DEBUG: Response is List with ${responseData.length} items');
          for (final json in responseData) {
            try {
              final role = Role.fromJson(json);
              if (role.roleId.isNotEmpty && role.roleName.isNotEmpty) {
                rolesMap[role.roleId] = role;
                print('DEBUG: Added role: ${role.roleId} = ${role.roleName}');
              } else {
                print(
                  'WARNING: Skipping invalid role: ${role.roleId} = ${role.roleName}',
                );
              }
            } catch (e) {
              print('ERROR: Failed to parse role from JSON: $json, Error: $e');
            }
          }
        } else if (responseData is Map) {
          // Response berupa object dengan key 'data' atau struktur lain
          print(
            'DEBUG: Response is Map with keys: ${responseData.keys.toList()}',
          );

          if (responseData.containsKey('data') && responseData['data'] is Map) {
            // Response dengan format { "data": { "data": [...], "pagination": {...} } }
            final dataObject = responseData['data'];
            if (dataObject.containsKey('data') && dataObject['data'] is List) {
              final List<dynamic> rolesList = dataObject['data'];
              print(
                'DEBUG: Found nested data structure with ${rolesList.length} roles',
              );

              for (final json in rolesList) {
                try {
                  final role = Role.fromJson(json);
                  if (role.roleId.isNotEmpty && role.roleName.isNotEmpty) {
                    rolesMap[role.roleId] = role;
                    print(
                      'DEBUG: Added role: ${role.roleId} = ${role.roleName}',
                    );
                  } else {
                    print(
                      'WARNING: Skipping invalid role: ${role.roleId} = ${role.roleName}',
                    );
                  }
                } catch (e) {
                  print(
                    'ERROR: Failed to parse role from JSON: $json, Error: $e',
                  );
                }
              }
            } else if (dataObject['data'] is List) {
              // Response dengan format { "data": [...] }
              final List<dynamic> data = dataObject['data'];
              print('DEBUG: Found data array with ${data.length} items');
              for (final json in data) {
                try {
                  final role = Role.fromJson(json);
                  if (role.roleId.isNotEmpty && role.roleName.isNotEmpty) {
                    rolesMap[role.roleId] = role;
                    print(
                      'DEBUG: Added role: ${role.roleId} = ${role.roleName}',
                    );
                  } else {
                    print(
                      'WARNING: Skipping invalid role: ${role.roleId} = ${role.roleName}',
                    );
                  }
                } catch (e) {
                  print(
                    'ERROR: Failed to parse role from JSON: $json, Error: $e',
                  );
                }
              }
            }
          } else if (responseData.containsKey('data') &&
              responseData['data'] is List) {
            // Response dengan format { "data": [...] }
            final List<dynamic> data = responseData['data'];
            print('DEBUG: Found data array with ${data.length} items');
            for (final json in data) {
              try {
                final role = Role.fromJson(json);
                if (role.roleId.isNotEmpty && role.roleName.isNotEmpty) {
                  rolesMap[role.roleId] = role;
                  print('DEBUG: Added role: ${role.roleId} = ${role.roleName}');
                } else {
                  print(
                    'WARNING: Skipping invalid role: ${role.roleId} = ${role.roleName}',
                  );
                }
              } catch (e) {
                print(
                  'ERROR: Failed to parse role from JSON: $json, Error: $e',
                );
              }
            }
          } else if (responseData.containsKey('roles') &&
              responseData['roles'] is List) {
            // Response dengan format { "roles": [...] }
            final List<dynamic> data = responseData['roles'];
            print('DEBUG: Found roles array with ${data.length} items');
            for (final json in data) {
              try {
                final role = Role.fromJson(json);
                if (role.roleId.isNotEmpty && role.roleName.isNotEmpty) {
                  rolesMap[role.roleId] = role;
                  print('DEBUG: Added role: ${role.roleId} = ${role.roleName}');
                } else {
                  print(
                    'WARNING: Skipping invalid role: ${role.roleId} = ${role.roleName}',
                  );
                }
              } catch (e) {
                print(
                  'ERROR: Failed to parse role from JSON: $json, Error: $e',
                );
              }
            }
          } else {
            // Response dengan format lain, coba parse langsung
            print(
              'DEBUG: Unexpected response format, attempting to parse as role list',
            );
            for (final entry in responseData.entries) {
              if (entry.value is Map) {
                try {
                  final role = Role.fromJson(entry.value);
                  if (role.roleId.isNotEmpty && role.roleName.isNotEmpty) {
                    rolesMap[role.roleId] = role;
                    print(
                      'DEBUG: Added role: ${role.roleId} = ${role.roleName}',
                    );
                  } else {
                    print(
                      'WARNING: Skipping invalid role: ${role.roleId} = ${role.roleName}',
                    );
                  }
                } catch (e) {
                  print(
                    'ERROR: Failed to parse role from entry: ${entry.key}, Error: $e',
                  );
                }
              }
            }
          }
        }

        debugPrint('getAllRoles: Parsed ${rolesMap.length} roles');
        return rolesMap;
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

  // Test method to debug API response
  static Future<void> testRoleAPI() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token == null) {
        print('DEBUG: No auth token found');
        return;
      }

      print('DEBUG: Testing role API with token: ${token.substring(0, 10)}...');

      // Test different endpoints
      final endpoints = [
        '/role',
        '/role?per_page=1000',
        '/role?per_page=1000&all=true',
        '/roles',
        '/user/roles',
      ];

      for (final endpoint in endpoints) {
        try {
          final uri = Uri.parse('$baseUrl$endpoint');
          print('DEBUG: Testing endpoint: $uri');

          final response = await http
              .get(
                uri,
                headers: {
                  'Content-Type': 'application/json',
                  'Accept': 'application/json',
                  'Authorization': 'Bearer $token',
                },
              )
              .timeout(const Duration(seconds: 10));

          print('DEBUG: $endpoint - Status: ${response.statusCode}');
          print(
            'DEBUG: $endpoint - Body: ${response.body.substring(0, response.body.length > 200 ? 200 : response.body.length)}...',
          );

          if (response.statusCode == 200) {
            final data = jsonDecode(response.body);
            print('DEBUG: $endpoint - Data type: ${data.runtimeType}');
            if (data is Map) {
              print('DEBUG: $endpoint - Keys: ${data.keys.toList()}');
            } else if (data is List) {
              print('DEBUG: $endpoint - List length: ${data.length}');
            }
          }
        } catch (e) {
          print('DEBUG: Error testing $endpoint: $e');
        }
      }
    } catch (e) {
      print('DEBUG: Error in testRoleAPI: $e');
    }
  }
}
