import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import '../api.dart';
import '../models/material_request.dart';
import 'auth_service.dart';

/// Service class for handling material request operations
///
/// This service provides methods to manage material requests including
/// creating, updating, retrieving, and approving material requests.
/// All methods include proper error handling and authentication.
class MaterialRequestService {
  static const String _baseUrl = Api.baseUrl;

  /// Timeout duration for API requests
  static const Duration _requestTimeout = Duration(seconds: 30);

  /// Get all material requests from the API
  ///
  /// [status] Filter by status (pending, approved area manager, rejected, draft, completed)
  /// [search] Search term for request number or reason
  /// [startDate] Filter from this date (YYYY-MM-DD format)
  /// [endDate] Filter until this date (YYYY-MM-DD format)
  /// [sortBy] Field to sort by (created_at, requested_date, status)
  /// [sortOrder] Sort order (asc, desc)
  /// [page] Page number for pagination
  /// [perPage] Number of items per page
  ///
  /// Returns a list of [MaterialRequest] objects
  ///
  /// Throws [Exception] if the API request fails
  static Future<List<MaterialRequest>> getMaterialRequests({
    String? status,
    String? search,
    String? startDate,
    String? endDate,
    String? sortBy,
    String? sortOrder,
    int? page,
    int? perPage,
  }) async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      // Build query parameters
      final queryParams = <String, String>{};
      if (status != null && status.isNotEmpty) queryParams['status'] = status;
      if (search != null && search.isNotEmpty) queryParams['search'] = search;
      if (startDate != null && startDate.isNotEmpty)
        queryParams['start_date'] = startDate;
      if (endDate != null && endDate.isNotEmpty)
        queryParams['end_date'] = endDate;
      if (sortBy != null && sortBy.isNotEmpty) queryParams['sort_by'] = sortBy;
      if (sortOrder != null && sortOrder.isNotEmpty)
        queryParams['sort_order'] = sortOrder;
      if (page != null) queryParams['page'] = page.toString();
      if (perPage != null) queryParams['per_page'] = perPage.toString();

      final uri = Uri.parse(
        '$_baseUrl/material-requests',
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
          .timeout(_requestTimeout);

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);

        if (responseData['data'] != null) {
          final List<dynamic> requestsData = responseData['data'];
          return requestsData
              .map((json) => MaterialRequest.fromJson(json))
              .toList();
        } else {
          throw Exception(
            responseData['message'] ?? 'Failed to fetch material requests',
          );
        }
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      debugPrint('MaterialRequestService.getMaterialRequests error: $e');
      rethrow;
    }
  }

  /// Get a specific material request by ID
  ///
  /// [requestId] The ID of the material request to retrieve
  ///
  /// Returns a [MaterialRequest] object or null if not found
  ///
  /// Throws [Exception] if the API request fails
  static Future<MaterialRequest?> getMaterialRequestById(int requestId) async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await http
          .get(
            Uri.parse('$_baseUrl/material-requests/$requestId'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(_requestTimeout);

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);

        if (responseData['data'] != null) {
          return MaterialRequest.fromJson(responseData['data']);
        } else {
          throw Exception(
            responseData['message'] ?? 'Failed to fetch material request',
          );
        }
      } else if (response.statusCode == 404) {
        return null;
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      debugPrint('MaterialRequestService.getMaterialRequestById error: $e');
      rethrow;
    }
  }

  /// Create a new material request
  ///
  /// [requestData] Map containing material request data:
  /// - requested_date: Date of request (YYYY-MM-DD)
  /// - due_date: Due date (YYYY-MM-DD)
  /// - reason: Reason for the request
  /// - details: List of requested items with item_id and quantity
  ///
  /// Returns a map with success status and created request data
  ///
  /// Throws [Exception] if the API request fails or validation fails
  static Future<Map<String, dynamic>> createMaterialRequest(
    Map<String, dynamic> requestData,
  ) async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      // Validate required fields
      _validateMaterialRequestData(requestData);

      final response = await http
          .post(
            Uri.parse('$_baseUrl/material-requests/add'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode(requestData),
          )
          .timeout(_requestTimeout);

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 201) {
        return {
          'success': true,
          'message':
              responseData['message'] ??
              'Material request created successfully',
          'data': responseData['data'],
        };
      } else if (response.statusCode == 422) {
        // Validation errors
        final errors = responseData['errors'] ?? {};
        final errorMessages = <String>[];

        errors.forEach((field, messages) {
          if (messages is List) {
            errorMessages.addAll(messages.cast<String>());
          } else {
            errorMessages.add(messages.toString());
          }
        });

        throw Exception('Validation failed: ${errorMessages.join(', ')}');
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception(
          responseData['message'] ?? 'Failed to create material request',
        );
      }
    } catch (e) {
      debugPrint('MaterialRequestService.createMaterialRequest error: $e');
      rethrow;
    }
  }

  /// Update an existing material request
  ///
  /// [requestId] The ID of the material request to update
  /// [requestData] Map containing updated material request data
  ///
  /// Returns a map with success status and updated request data
  ///
  /// Throws [Exception] if the API request fails
  static Future<Map<String, dynamic>> updateMaterialRequest(
    int requestId,
    Map<String, dynamic> requestData,
  ) async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      // Validate required fields
      _validateMaterialRequestData(requestData);

      final response = await http
          .put(
            Uri.parse('$_baseUrl/material-requests/$requestId/update'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode(requestData),
          )
          .timeout(_requestTimeout);

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message':
              responseData['message'] ??
              'Material request updated successfully',
          'data': responseData['data'],
        };
      } else if (response.statusCode == 422) {
        // Validation errors
        final errors = responseData['errors'] ?? {};
        final errorMessages = <String>[];

        errors.forEach((field, messages) {
          if (messages is List) {
            errorMessages.addAll(messages.cast<String>());
          } else {
            errorMessages.add(messages.toString());
          }
        });

        throw Exception('Validation failed: ${errorMessages.join(', ')}');
      } else if (response.statusCode == 404) {
        throw Exception('Material request not found');
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception(
          responseData['message'] ?? 'Failed to update material request',
        );
      }
    } catch (e) {
      debugPrint('MaterialRequestService.updateMaterialRequest error: $e');
      rethrow;
    }
  }

  /// Delete a material request
  ///
  /// [requestId] The ID of the material request to delete
  ///
  /// Returns a map with success status and message
  ///
  /// Throws [Exception] if the API request fails
  static Future<Map<String, dynamic>> deleteMaterialRequest(
    int requestId,
  ) async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await http
          .delete(
            Uri.parse('$_baseUrl/material-requests/$requestId/delete'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(_requestTimeout);

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message':
              responseData['message'] ??
              'Material request deleted successfully',
        };
      } else if (response.statusCode == 404) {
        throw Exception('Material request not found');
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception(
          responseData['message'] ?? 'Failed to delete material request',
        );
      }
    } catch (e) {
      debugPrint('MaterialRequestService.deleteMaterialRequest error: $e');
      rethrow;
    }
  }

  /// Approve a material request by area manager
  ///
  /// [requestId] The ID of the material request to approve
  ///
  /// Returns a map with success status and message
  ///
  /// Throws [Exception] if the API request fails
  static Future<Map<String, dynamic>> approveMaterialRequest(
    int requestId,
  ) async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await http
          .put(
            Uri.parse(
              '$_baseUrl/material-requests/$requestId/approve-area-manager',
            ),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(_requestTimeout);

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message':
              responseData['message'] ??
              'Material request approved successfully',
          'data': responseData['data'],
        };
      } else if (response.statusCode == 404) {
        throw Exception('Material request not found');
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else if (response.statusCode == 422) {
        throw Exception(
          responseData['message'] ?? 'Cannot approve this material request',
        );
      } else {
        throw Exception(
          responseData['message'] ?? 'Failed to approve material request',
        );
      }
    } catch (e) {
      debugPrint('MaterialRequestService.approveMaterialRequest error: $e');
      rethrow;
    }
  }

  /// Reject a material request
  ///
  /// [requestId] The ID of the material request to reject
  /// [rejectionReason] Reason for rejection
  ///
  /// Returns a map with success status and message
  ///
  /// Throws [Exception] if the API request fails
  static Future<Map<String, dynamic>> rejectMaterialRequest(
    int requestId,
    String rejectionReason,
  ) async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      if (rejectionReason.trim().isEmpty) {
        throw Exception('Rejection reason is required');
      }

      final requestData = {'rejected_reason': rejectionReason.trim()};

      final response = await http
          .put(
            Uri.parse('$_baseUrl/material-requests/$requestId/reject'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode(requestData),
          )
          .timeout(_requestTimeout);

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message':
              responseData['message'] ??
              'Material request rejected successfully',
          'data': responseData['data'],
        };
      } else if (response.statusCode == 404) {
        throw Exception('Material request not found');
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else if (response.statusCode == 422) {
        throw Exception(
          responseData['message'] ?? 'Cannot reject this material request',
        );
      } else {
        throw Exception(
          responseData['message'] ?? 'Failed to reject material request',
        );
      }
    } catch (e) {
      debugPrint('MaterialRequestService.rejectMaterialRequest error: $e');
      rethrow;
    }
  }

  /// Get available items for material request
  ///
  /// [search] Search term for item name or code
  /// [category] Filter by item category
  /// [page] Page number for pagination
  /// [perPage] Number of items per page
  ///
  /// Returns a list of available items
  ///
  /// Throws [Exception] if the API request fails
  static Future<List<Map<String, dynamic>>> getAvailableItems({
    String? search,
    String? category,
    int? page,
    int? perPage,
  }) async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      // Build query parameters
      final queryParams = <String, String>{};
      if (search != null && search.isNotEmpty) queryParams['search'] = search;
      if (category != null && category.isNotEmpty)
        queryParams['category'] = category;
      if (page != null) queryParams['page'] = page.toString();
      if (perPage != null) queryParams['per_page'] = perPage.toString();

      final uri = Uri.parse(
        '$_baseUrl/items/available',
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
          .timeout(_requestTimeout);

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);

        if (responseData['success'] == true) {
          final List<dynamic> itemsData = responseData['data'];
          return itemsData.cast<Map<String, dynamic>>();
        } else {
          throw Exception(
            responseData['message'] ?? 'Failed to fetch available items',
          );
        }
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      debugPrint('MaterialRequestService.getAvailableItems error: $e');
      rethrow;
    }
  }

  /// Move material request to revision status
  ///
  /// [requestId] The ID of the material request to move to revision
  /// [remarks] Remarks for the revision
  ///
  /// Returns a map with success status and message
  ///
  /// Throws [Exception] if the API request fails
  static Future<Map<String, dynamic>> revision({
    required int requestId,
    required String remarks,
  }) async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      if (remarks.trim().isEmpty) {
        throw Exception('Remarks are required for revision');
      }

      final requestData = {'status': 'draft', 'remarks': remarks.trim()};

      final response = await http
          .put(
            Uri.parse('$_baseUrl/material-requests/$requestId/update'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode(requestData),
          )
          .timeout(_requestTimeout);

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message':
              responseData['message'] ??
              'Material request moved to revision successfully',
          'data': responseData['data'],
        };
      } else if (response.statusCode == 404) {
        throw Exception('Material request not found');
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else if (response.statusCode == 422) {
        throw Exception(
          responseData['message'] ?? 'Cannot move material request to revision',
        );
      } else {
        throw Exception(
          responseData['message'] ??
              'Failed to move material request to revision',
        );
      }
    } catch (e) {
      debugPrint('MaterialRequestService.revision error: $e');
      rethrow;
    }
  }

  /// Validate material request data before sending to API
  ///
  /// [requestData] The material request data to validate
  ///
  /// Throws [Exception] if validation fails
  static void _validateMaterialRequestData(Map<String, dynamic> requestData) {
    if (requestData['requested_date'] == null ||
        requestData['requested_date'].toString().trim().isEmpty) {
      throw Exception('Requested date is required');
    }

    if (requestData['due_date'] == null ||
        requestData['due_date'].toString().trim().isEmpty) {
      throw Exception('Due date is required');
    }

    if (requestData['reason'] == null ||
        requestData['reason'].toString().trim().isEmpty) {
      throw Exception('Reason is required');
    }

    if (requestData['details'] == null ||
        (requestData['details'] as List).isEmpty) {
      throw Exception('At least one item detail is required');
    }

    // Validate each detail
    final details = requestData['details'] as List;
    for (int i = 0; i < details.length; i++) {
      final detail = details[i] as Map<String, dynamic>;

      if (detail['item_id'] == null || detail['item_id'] <= 0) {
        throw Exception('Valid item ID is required for detail ${i + 1}');
      }

      if (detail['quantity'] == null || detail['quantity'] <= 0) {
        throw Exception('Valid quantity is required for detail ${i + 1}');
      }
    }
  }
}
