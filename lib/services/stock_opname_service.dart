import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import '../api.dart';
import '../models/stock_opname.dart';
import 'auth_service.dart';

/// Service class for handling stock opname operations
/// 
/// This service provides methods to manage stock opname including
/// creating, updating, retrieving, and approving stock opname reports.
/// All methods include proper error handling and authentication.
class StockOpnameService {
  static const String _baseUrl = Api.baseUrl;
  
  /// Timeout duration for API requests
  static const Duration _requestTimeout = Duration(seconds: 30);

  /// Get all stock opname reports from the API
  /// 
  /// [status] Filter by status (pending, approved, rejected, draft)
  /// [startDate] Filter from this date (YYYY-MM-DD format)
  /// [endDate] Filter until this date (YYYY-MM-DD format)
  /// [outletId] Filter by outlet ID
  /// [page] Page number for pagination
  /// [perPage] Number of items per page
  /// 
  /// Returns a list of [StockOpname] objects
  /// 
  /// Throws [Exception] if the API request fails
  static Future<List<StockOpname>> getStockOpnames({
    String? status,
    String? startDate,
    String? endDate,
    int? outletId,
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
      if (startDate != null && startDate.isNotEmpty) queryParams['start_date'] = startDate;
      if (endDate != null && endDate.isNotEmpty) queryParams['end_date'] = endDate;
      if (outletId != null) queryParams['outlet_id'] = outletId.toString();
      if (page != null) queryParams['page'] = page.toString();
      if (perPage != null) queryParams['per_page'] = perPage.toString();

      final uri = Uri.parse('$_baseUrl/stock-opname').replace(queryParameters: queryParams);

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
          final List<dynamic> stockOpnamesData = responseData['data'];
          return stockOpnamesData.map((json) => StockOpname.fromJson(json)).toList();
        } else {
          throw Exception(responseData['message'] ?? 'Failed to fetch stock opname reports');
        }
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      debugPrint('StockOpnameService.getStockOpnames error: $e');
      rethrow;
    }
  }

  /// Get a specific stock opname report by ID
  /// 
  /// [stockOpnameId] The ID of the stock opname report to retrieve
  /// 
  /// Returns a [StockOpname] object or null if not found
  /// 
  /// Throws [Exception] if the API request fails
  static Future<StockOpname?> getStockOpnameById(int stockOpnameId) async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await http
          .get(
            Uri.parse('$_baseUrl/stock-opname/$stockOpnameId'),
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
          return StockOpname.fromJson(responseData['data']);
        } else {
          throw Exception(responseData['message'] ?? 'Failed to fetch stock opname report');
        }
      } else if (response.statusCode == 404) {
        return null;
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      debugPrint('StockOpnameService.getStockOpnameById error: $e');
      rethrow;
    }
  }

  /// Create a new stock opname report
  /// 
  /// [stockOpnameData] Map containing stock opname data:
  /// - opname_date: Date of stock opname (YYYY-MM-DD)
  /// - outlet_id: ID of the outlet
  /// - notes: Additional notes
  /// - items: List of stock opname items
  /// 
  /// Returns a map with success status and created stock opname data
  /// 
  /// Throws [Exception] if the API request fails or validation fails
  static Future<Map<String, dynamic>> createStockOpname(
    Map<String, dynamic> stockOpnameData,
  ) async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      // Validate required fields
      _validateStockOpnameData(stockOpnameData);

      final response = await http
          .post(
            Uri.parse('$_baseUrl/stock-opname'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode(stockOpnameData),
          )
          .timeout(_requestTimeout);

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 201) {
        return {
          'success': true,
          'message': responseData['message'] ?? 'Stock opname created successfully',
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
          responseData['message'] ?? 'Failed to create stock opname',
        );
      }
    } catch (e) {
      debugPrint('StockOpnameService.createStockOpname error: $e');
      rethrow;
    }
  }

  /// Update an existing stock opname report
  /// 
  /// [stockOpnameId] The ID of the stock opname report to update
  /// [stockOpnameData] Map containing updated stock opname data
  /// 
  /// Returns a map with success status and updated stock opname data
  /// 
  /// Throws [Exception] if the API request fails
  static Future<Map<String, dynamic>> updateStockOpname(
    int stockOpnameId,
    Map<String, dynamic> stockOpnameData,
  ) async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      // Validate required fields
      _validateStockOpnameData(stockOpnameData);

      final response = await http
          .put(
            Uri.parse('$_baseUrl/stock-opname/$stockOpnameId'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode(stockOpnameData),
          )
          .timeout(_requestTimeout);

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': responseData['message'] ?? 'Stock opname updated successfully',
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
        throw Exception('Stock opname not found');
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception(
          responseData['message'] ?? 'Failed to update stock opname',
        );
      }
    } catch (e) {
      debugPrint('StockOpnameService.updateStockOpname error: $e');
      rethrow;
    }
  }

  /// Delete a stock opname report
  /// 
  /// [stockOpnameId] The ID of the stock opname report to delete
  /// 
  /// Returns a map with success status and message
  /// 
  /// Throws [Exception] if the API request fails
  static Future<Map<String, dynamic>> deleteStockOpname(int stockOpnameId) async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await http
          .delete(
            Uri.parse('$_baseUrl/stock-opname/$stockOpnameId'),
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
          'message': responseData['message'] ?? 'Stock opname deleted successfully',
        };
      } else if (response.statusCode == 404) {
        throw Exception('Stock opname not found');
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception(
          responseData['message'] ?? 'Failed to delete stock opname',
        );
      }
    } catch (e) {
      debugPrint('StockOpnameService.deleteStockOpname error: $e');
      rethrow;
    }
  }

  /// Approve a stock opname report
  /// 
  /// [stockOpnameId] The ID of the stock opname report to approve
  /// [approvalNotes] Optional notes for the approval
  /// 
  /// Returns a map with success status and message
  /// 
  /// Throws [Exception] if the API request fails
  static Future<Map<String, dynamic>> approveStockOpname(
    int stockOpnameId, {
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
            Uri.parse('$_baseUrl/stock-opname/$stockOpnameId/approve'),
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
          'message': responseData['message'] ?? 'Stock opname approved successfully',
          'data': responseData['data'],
        };
      } else if (response.statusCode == 404) {
        throw Exception('Stock opname not found');
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception(
          responseData['message'] ?? 'Failed to approve stock opname',
        );
      }
    } catch (e) {
      debugPrint('StockOpnameService.approveStockOpname error: $e');
      rethrow;
    }
  }

  /// Reject a stock opname report
  /// 
  /// [stockOpnameId] The ID of the stock opname report to reject
  /// [rejectionReason] Reason for rejection
  /// 
  /// Returns a map with success status and message
  /// 
  /// Throws [Exception] if the API request fails
  static Future<Map<String, dynamic>> rejectStockOpname(
    int stockOpnameId,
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
            Uri.parse('$_baseUrl/stock-opname/$stockOpnameId/reject'),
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
          'message': responseData['message'] ?? 'Stock opname rejected successfully',
          'data': responseData['data'],
        };
      } else if (response.statusCode == 404) {
        throw Exception('Stock opname not found');
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception(
          responseData['message'] ?? 'Failed to reject stock opname',
        );
      }
    } catch (e) {
      debugPrint('StockOpnameService.rejectStockOpname error: $e');
      rethrow;
    }
  }

  /// Get stock opname statistics
  /// 
  /// Returns statistics about stock opname including counts by status,
  /// variance summaries, and total amounts.
  /// 
  /// Throws [Exception] if the API request fails
  static Future<Map<String, dynamic>> getStockOpnameStatistics() async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await http
          .get(
            Uri.parse('$_baseUrl/stock-opname/statistics'),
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
          throw Exception(responseData['message'] ?? 'Failed to fetch stock opname statistics');
        }
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      debugPrint('StockOpnameService.getStockOpnameStatistics error: $e');
      rethrow;
    }
  }

  /// Generate stock opname template for an outlet
  /// 
  /// [outletId] The ID of the outlet to generate template for
  /// [includeZeroStock] Whether to include items with zero stock
  /// 
  /// Returns a map with success status and template data
  /// 
  /// Throws [Exception] if the API request fails
  static Future<Map<String, dynamic>> generateStockOpnameTemplate(
    int outletId, {
    bool includeZeroStock = false,
  }) async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final queryParams = {
        'outlet_id': outletId.toString(),
        'include_zero_stock': includeZeroStock.toString(),
      };

      final uri = Uri.parse('$_baseUrl/stock-opname/template')
          .replace(queryParameters: queryParams);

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
          return {
            'success': true,
            'message': 'Template generated successfully',
            'data': responseData['data'],
          };
        } else {
          throw Exception(responseData['message'] ?? 'Failed to generate template');
        }
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      debugPrint('StockOpnameService.generateStockOpnameTemplate error: $e');
      rethrow;
    }
  }

  /// Validate stock opname data before sending to API
  /// 
  /// [stockOpnameData] The stock opname data to validate
  /// 
  /// Throws [Exception] if validation fails
  static void _validateStockOpnameData(Map<String, dynamic> stockOpnameData) {
    if (stockOpnameData['opname_date'] == null ||
        stockOpnameData['opname_date'].toString().trim().isEmpty) {
      throw Exception('Stock opname date is required');
    }

    if (stockOpnameData['outlet_id'] == null) {
      throw Exception('Outlet ID is required');
    }

    if (stockOpnameData['items'] == null || (stockOpnameData['items'] as List).isEmpty) {
      throw Exception('At least one stock opname item is required');
    }

    // Validate each item
    final items = stockOpnameData['items'] as List;
    for (int i = 0; i < items.length; i++) {
      final item = items[i] as Map<String, dynamic>;
      
      if (item['item_code'] == null || item['item_code'].toString().trim().isEmpty) {
        throw Exception('Item code is required for item ${i + 1}');
      }
      
      if (item['system_qty'] == null || item['system_qty'] < 0) {
        throw Exception('Valid system quantity is required for item ${i + 1}');
      }
      
      if (item['actual_qty'] == null || item['actual_qty'] < 0) {
        throw Exception('Valid actual quantity is required for item ${i + 1}');
      }
    }
  }

  static Future getStockOpnameDetail(int opnameId) async {}
}
