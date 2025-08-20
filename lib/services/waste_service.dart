import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import '../api.dart';
import '../models/waste.dart';
import 'auth_service.dart';

/// Service class for handling waste management operations
/// 
/// This service provides methods to manage waste reports including
/// creating, updating, retrieving, and approving waste reports.
/// All methods include proper error handling and authentication.
class WasteService {
  static const String _baseUrl = Api.baseUrl;
  
  /// Timeout duration for API requests
  static const Duration _requestTimeout = Duration(seconds: 30);

  /// Get all waste reports from the API
  /// 
  /// [status] Filter by waste status (pending, approved, rejected, draft)
  /// [wasteType] Filter by waste type (damaged, expired, obsolete)
  /// [startDate] Filter from this date (YYYY-MM-DD format)
  /// [endDate] Filter until this date (YYYY-MM-DD format)
  /// [page] Page number for pagination
  /// [perPage] Number of items per page
  /// 
  /// Returns a list of [Waste] objects
  /// 
  /// Throws [Exception] if the API request fails
  static Future<List<Waste>> getWastes({
    String? status,
    String? wasteType,
    String? startDate,
    String? endDate,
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
      if (wasteType != null && wasteType.isNotEmpty) queryParams['waste_type'] = wasteType;
      if (startDate != null && startDate.isNotEmpty) queryParams['start_date'] = startDate;
      if (endDate != null && endDate.isNotEmpty) queryParams['end_date'] = endDate;
      if (page != null) queryParams['page'] = page.toString();
      if (perPage != null) queryParams['per_page'] = perPage.toString();

      final uri = Uri.parse('$_baseUrl/waste').replace(queryParameters: queryParams);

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
          final List<dynamic> wastesData = responseData['data'];
          return wastesData.map((json) => Waste.fromJson(json)).toList();
        } else {
          throw Exception(responseData['message'] ?? 'Failed to fetch waste reports');
        }
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      debugPrint('WasteService.getWastes error: $e');
      rethrow;
    }
  }

  /// Get a specific waste report by ID
  /// 
  /// [wasteId] The ID of the waste report to retrieve
  /// 
  /// Returns a [Waste] object or null if not found
  /// 
  /// Throws [Exception] if the API request fails
  static Future<Waste?> getWasteById(int wasteId) async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await http
          .get(
            Uri.parse('$_baseUrl/waste/$wasteId'),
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
          return Waste.fromJson(responseData['data']);
        } else {
          throw Exception(responseData['message'] ?? 'Failed to fetch waste report');
        }
      } else if (response.statusCode == 404) {
        return null;
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      debugPrint('WasteService.getWasteById error: $e');
      rethrow;
    }
  }

  /// Create a new waste report
  /// 
  /// [wasteData] Map containing waste report data:
  /// - waste_date: Date of waste report (YYYY-MM-DD)
  /// - waste_type: Type of waste (damaged, expired, obsolete)
  /// - notes: Additional notes
  /// - items: List of waste items
  /// 
  /// Returns a map with success status and created waste data
  /// 
  /// Throws [Exception] if the API request fails or validation fails
  static Future<Map<String, dynamic>> createWaste(
    Map<String, dynamic> wasteData,
  ) async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      // Validate required fields
      _validateWasteData(wasteData);

      final response = await http
          .post(
            Uri.parse('$_baseUrl/waste'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode(wasteData),
          )
          .timeout(_requestTimeout);

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 201) {
        return {
          'success': true,
          'message': responseData['message'] ?? 'Waste report created successfully',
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
          responseData['message'] ?? 'Failed to create waste report',
        );
      }
    } catch (e) {
      debugPrint('WasteService.createWaste error: $e');
      rethrow;
    }
  }

  /// Update an existing waste report
  /// 
  /// [wasteId] The ID of the waste report to update
  /// [wasteData] Map containing updated waste report data
  /// 
  /// Returns a map with success status and updated waste data
  /// 
  /// Throws [Exception] if the API request fails
  static Future<Map<String, dynamic>> updateWaste(
    int wasteId,
    Map<String, dynamic> wasteData,
  ) async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      // Validate required fields
      _validateWasteData(wasteData);

      final response = await http
          .put(
            Uri.parse('$_baseUrl/waste/$wasteId'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode(wasteData),
          )
          .timeout(_requestTimeout);

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': responseData['message'] ?? 'Waste report updated successfully',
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
        throw Exception('Waste report not found');
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception(
          responseData['message'] ?? 'Failed to update waste report',
        );
      }
    } catch (e) {
      debugPrint('WasteService.updateWaste error: $e');
      rethrow;
    }
  }

  /// Delete a waste report
  /// 
  /// [wasteId] The ID of the waste report to delete
  /// 
  /// Returns a map with success status and message
  /// 
  /// Throws [Exception] if the API request fails
  static Future<Map<String, dynamic>> deleteWaste(int wasteId) async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await http
          .delete(
            Uri.parse('$_baseUrl/waste/$wasteId'),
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
          'message': responseData['message'] ?? 'Waste report deleted successfully',
        };
      } else if (response.statusCode == 404) {
        throw Exception('Waste report not found');
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception(
          responseData['message'] ?? 'Failed to delete waste report',
        );
      }
    } catch (e) {
      debugPrint('WasteService.deleteWaste error: $e');
      rethrow;
    }
  }

  /// Approve a waste report
  /// 
  /// [wasteId] The ID of the waste report to approve
  /// [approvalNotes] Optional notes for the approval
  /// 
  /// Returns a map with success status and message
  /// 
  /// Throws [Exception] if the API request fails
  static Future<Map<String, dynamic>> approveWaste(
    int wasteId, {
    String? approvalNotes,
  }) async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final requestData = <String, dynamic>{
        'status': 'approved',
      };
      
      if (approvalNotes != null && approvalNotes.isNotEmpty) {
        requestData['approval_notes'] = approvalNotes;
      }

      final response = await http
          .patch(
            Uri.parse('$_baseUrl/waste/$wasteId/approve'),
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
          'message': responseData['message'] ?? 'Waste report approved successfully',
          'data': responseData['data'],
        };
      } else if (response.statusCode == 404) {
        throw Exception('Waste report not found');
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception(
          responseData['message'] ?? 'Failed to approve waste report',
        );
      }
    } catch (e) {
      debugPrint('WasteService.approveWaste error: $e');
      rethrow;
    }
  }

  /// Reject a waste report
  /// 
  /// [wasteId] The ID of the waste report to reject
  /// [rejectionReason] Reason for rejection
  /// 
  /// Returns a map with success status and message
  /// 
  /// Throws [Exception] if the API request fails
  static Future<Map<String, dynamic>> rejectWaste(
    int wasteId,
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

      final requestData = {
        'status': 'rejected',
        'rejection_reason': rejectionReason.trim(),
      };

      final response = await http
          .patch(
            Uri.parse('$_baseUrl/waste/$wasteId/reject'),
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
          'message': responseData['message'] ?? 'Waste report rejected successfully',
          'data': responseData['data'],
        };
      } else if (response.statusCode == 404) {
        throw Exception('Waste report not found');
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception(
          responseData['message'] ?? 'Failed to reject waste report',
        );
      }
    } catch (e) {
      debugPrint('WasteService.rejectWaste error: $e');
      rethrow;
    }
  }

  /// Get waste statistics
  /// 
  /// Returns statistics about waste reports including counts by status,
  /// type, and total amounts.
  /// 
  /// Throws [Exception] if the API request fails
  static Future<Map<String, dynamic>> getWasteStatistics() async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await http
          .get(
            Uri.parse('$_baseUrl/waste/statistics'),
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
          return responseData['data'] as Map<String, dynamic>;
        } else {
          throw Exception(responseData['message'] ?? 'Failed to fetch waste statistics');
        }
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      debugPrint('WasteService.getWasteStatistics error: $e');
      rethrow;
    }
  }

  /// Validate waste data before sending to API
  /// 
  /// [wasteData] The waste data to validate
  /// 
  /// Throws [Exception] if validation fails
  static void _validateWasteData(Map<String, dynamic> wasteData) {
    if (wasteData['waste_date'] == null ||
        wasteData['waste_date'].toString().trim().isEmpty) {
      throw Exception('Waste date is required');
    }

    if (wasteData['items'] == null || (wasteData['items'] as List).isEmpty) {
      throw Exception('At least one waste item is required');
    }

    // Validate each item
    final items = wasteData['items'] as List;
    for (int i = 0; i < items.length; i++) {
      final item = items[i] as Map<String, dynamic>;
      
      if (item['item_code'] == null || item['item_code'].toString().trim().isEmpty) {
        throw Exception('Item code is required for item ${i + 1}');
      }
      
      if (item['quantity'] == null || item['quantity'] <= 0) {
        throw Exception('Valid quantity is required for item ${i + 1}');
      }
      
      if (item['reason'] == null || item['reason'].toString().trim().isEmpty) {
        throw Exception('Waste reason is required for item ${i + 1}');
      }
    }
  }

  static Future getWasteDetail(int wasteId) async {}

  static Future updateStatus({required int id, required String status, required remarks}) async {}

  static Future revision({required int id, required String remarks}) async {}

  static Future forceDelete(int wasteId) async {}
}
