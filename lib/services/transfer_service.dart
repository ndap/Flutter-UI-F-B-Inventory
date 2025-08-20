import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import '../api.dart';
import '../models/transfer.dart';
import 'auth_service.dart';

/// Service class for handling transfer operations
/// 
/// This service provides methods to manage stock transfers between outlets
/// including creating, updating, retrieving, and approving transfer requests.
/// All methods include proper error handling and authentication.
class TransferService {
  static const String _baseUrl = Api.baseUrl;
  
  /// Timeout duration for API requests
  static const Duration _requestTimeout = Duration(seconds: 30);

  /// Get all transfer in data from the API
  /// 
  /// [status] Filter by status (pending, approved, rejected, draft, in_transit, received)
  /// [startDate] Filter from this date (YYYY-MM-DD format)
  /// [endDate] Filter until this date (YYYY-MM-DD format)
  /// [fromOutletId] Filter by source outlet ID
  /// [toOutletId] Filter by destination outlet ID
  /// [page] Page number for pagination
  /// [perPage] Number of items per page
  /// 
  /// Returns a list of [Transfer] objects
  /// 
  /// Throws [Exception] if the API request fails
  static Future<List<Transfer>> getTransferInData({
    String? status,
    String? startDate,
    String? endDate,
    int? fromOutletId,
    int? toOutletId,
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
      if (fromOutletId != null) queryParams['from_outlet_id'] = fromOutletId.toString();
      if (toOutletId != null) queryParams['to_outlet_id'] = toOutletId.toString();
      if (page != null) queryParams['page'] = page.toString();
      if (perPage != null) queryParams['per_page'] = perPage.toString();

      final uri = Uri.parse('$_baseUrl/transfers/in').replace(queryParameters: queryParams);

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
          final List<dynamic> transfersData = responseData['data'];
          return transfersData.map((json) => Transfer.fromJson(json)).toList();
        } else {
          throw Exception(responseData['message'] ?? 'Failed to fetch transfer in data');
        }
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      debugPrint('TransferService.getTransferInData error: $e');
      rethrow;
    }
  }

  /// Get all transfer out data from the API
  /// 
  /// [status] Filter by status (pending, approved, rejected, draft, in_transit, received)
  /// [startDate] Filter from this date (YYYY-MM-DD format)
  /// [endDate] Filter until this date (YYYY-MM-DD format)
  /// [fromOutletId] Filter by source outlet ID
  /// [toOutletId] Filter by destination outlet ID
  /// [page] Page number for pagination
  /// [perPage] Number of items per page
  /// 
  /// Returns a list of [Transfer] objects
  /// 
  /// Throws [Exception] if the API request fails
  static Future<List<Transfer>> getTransferOutData({
    String? status,
    String? startDate,
    String? endDate,
    int? fromOutletId,
    int? toOutletId,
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
      if (fromOutletId != null) queryParams['from_outlet_id'] = fromOutletId.toString();
      if (toOutletId != null) queryParams['to_outlet_id'] = toOutletId.toString();
      if (page != null) queryParams['page'] = page.toString();
      if (perPage != null) queryParams['per_page'] = perPage.toString();

      final uri = Uri.parse('$_baseUrl/transfers/out').replace(queryParameters: queryParams);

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
          final List<dynamic> transfersData = responseData['data'];
          return transfersData.map((json) => Transfer.fromJson(json)).toList();
        } else {
          throw Exception(responseData['message'] ?? 'Failed to fetch transfer out data');
        }
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      debugPrint('TransferService.getTransferOutData error: $e');
      rethrow;
    }
  }

  /// Get a specific transfer by ID
  /// 
  /// [transferId] The ID of the transfer to retrieve
  /// 
  /// Returns a [Transfer] object or null if not found
  /// 
  /// Throws [Exception] if the API request fails
  static Future<Transfer?> getTransferById(int transferId) async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await http
          .get(
            Uri.parse('$_baseUrl/transfers/$transferId'),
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
          return Transfer.fromJson(responseData['data']);
        } else {
          throw Exception(responseData['message'] ?? 'Failed to fetch transfer');
        }
      } else if (response.statusCode == 404) {
        return null;
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      debugPrint('TransferService.getTransferById error: $e');
      rethrow;
    }
  }

  /// Create a new transfer request
  /// 
  /// [transferData] Map containing transfer data:
  /// - transfer_date: Date of transfer (YYYY-MM-DD)
  /// - from_outlet_id: ID of the source outlet
  /// - to_outlet_id: ID of the destination outlet
  /// - notes: Additional notes
  /// - items: List of transfer items
  /// 
  /// Returns a map with success status and created transfer data
  /// 
  /// Throws [Exception] if the API request fails or validation fails
  static Future<Map<String, dynamic>> createTransfer(
    Map<String, dynamic> transferData,
  ) async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      // Validate required fields
      _validateTransferData(transferData);

      final response = await http
          .post(
            Uri.parse('$_baseUrl/transfers'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode(transferData),
          )
          .timeout(_requestTimeout);

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 201) {
        return {
          'success': true,
          'message': responseData['message'] ?? 'Transfer created successfully',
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
          responseData['message'] ?? 'Failed to create transfer',
        );
      }
    } catch (e) {
      debugPrint('TransferService.createTransfer error: $e');
      rethrow;
    }
  }

  /// Update an existing transfer
  /// 
  /// [transferId] The ID of the transfer to update
  /// [transferData] Map containing updated transfer data
  /// 
  /// Returns a map with success status and updated transfer data
  /// 
  /// Throws [Exception] if the API request fails
  static Future<Map<String, dynamic>> updateTransfer(
    int transferId,
    Map<String, dynamic> transferData,
  ) async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      // Validate required fields
      _validateTransferData(transferData);

      final response = await http
          .put(
            Uri.parse('$_baseUrl/transfers/$transferId'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode(transferData),
          )
          .timeout(_requestTimeout);

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': responseData['message'] ?? 'Transfer updated successfully',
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
        throw Exception('Transfer not found');
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception(
          responseData['message'] ?? 'Failed to update transfer',
        );
      }
    } catch (e) {
      debugPrint('TransferService.updateTransfer error: $e');
      rethrow;
    }
  }

  /// Delete a transfer
  /// 
  /// [transferId] The ID of the transfer to delete
  /// 
  /// Returns a map with success status and message
  /// 
  /// Throws [Exception] if the API request fails
  static Future<Map<String, dynamic>> deleteTransfer(int transferId) async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await http
          .delete(
            Uri.parse('$_baseUrl/transfers/$transferId'),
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
          'message': responseData['message'] ?? 'Transfer deleted successfully',
        };
      } else if (response.statusCode == 404) {
        throw Exception('Transfer not found');
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception(
          responseData['message'] ?? 'Failed to delete transfer',
        );
      }
    } catch (e) {
      debugPrint('TransferService.deleteTransfer error: $e');
      rethrow;
    }
  }

  /// Approve a transfer request
  /// 
  /// [transferId] The ID of the transfer to approve
  /// [approvalNotes] Optional notes for the approval
  /// 
  /// Returns a map with success status and message
  /// 
  /// Throws [Exception] if the API request fails
  static Future<Map<String, dynamic>> approveTransfer(
    int transferId, {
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
            Uri.parse('$_baseUrl/transfers/$transferId/approve'),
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
          'message': responseData['message'] ?? 'Transfer approved successfully',
          'data': responseData['data'],
        };
      } else if (response.statusCode == 404) {
        throw Exception('Transfer not found');
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception(
          responseData['message'] ?? 'Failed to approve transfer',
        );
      }
    } catch (e) {
      debugPrint('TransferService.approveTransfer error: $e');
      rethrow;
    }
  }

  /// Reject a transfer request
  /// 
  /// [transferId] The ID of the transfer to reject
  /// [rejectionReason] Reason for rejection
  /// 
  /// Returns a map with success status and message
  /// 
  /// Throws [Exception] if the API request fails
  static Future<Map<String, dynamic>> rejectTransfer(
    int transferId,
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
            Uri.parse('$_baseUrl/transfers/$transferId/reject'),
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
          'message': responseData['message'] ?? 'Transfer rejected successfully',
          'data': responseData['data'],
        };
      } else if (response.statusCode == 404) {
        throw Exception('Transfer not found');
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception(
          responseData['message'] ?? 'Failed to reject transfer',
        );
      }
    } catch (e) {
      debugPrint('TransferService.rejectTransfer error: $e');
      rethrow;
    }
  }

  /// Mark transfer as in transit
  /// 
  /// [transferId] The ID of the transfer to mark as in transit
  /// [transitNotes] Optional notes for the transit status
  /// 
  /// Returns a map with success status and message
  /// 
  /// Throws [Exception] if the API request fails
  static Future<Map<String, dynamic>> markAsInTransit(
    int transferId, {
    String? transitNotes,
  }) async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final requestData = <String, dynamic>{
        'status': 'in_transit',
      };
      
      if (transitNotes != null && transitNotes.isNotEmpty) {
        requestData['transit_notes'] = transitNotes;
      }

      final response = await http
          .patch(
            Uri.parse('$_baseUrl/transfers/$transferId/transit'),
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
          'message': responseData['message'] ?? 'Transfer marked as in transit successfully',
          'data': responseData['data'],
        };
      } else if (response.statusCode == 404) {
        throw Exception('Transfer not found');
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception(
          responseData['message'] ?? 'Failed to mark transfer as in transit',
        );
      }
    } catch (e) {
      debugPrint('TransferService.markAsInTransit error: $e');
      rethrow;
    }
  }

  /// Mark transfer as received
  /// 
  /// [transferId] The ID of the transfer to mark as received
  /// [receivedItems] List of received items with actual quantities
  /// [receivedNotes] Optional notes for the received status
  /// 
  /// Returns a map with success status and message
  /// 
  /// Throws [Exception] if the API request fails
  static Future<Map<String, dynamic>> markAsReceived(
    int transferId,
    List<Map<String, dynamic>> receivedItems, {
    String? receivedNotes,
  }) async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      if (receivedItems.isEmpty) {
        throw Exception('Received items data is required');
      }

      final requestData = <String, dynamic>{
        'status': 'received',
        'received_items': receivedItems,
      };
      
      if (receivedNotes != null && receivedNotes.isNotEmpty) {
        requestData['received_notes'] = receivedNotes;
      }

      final response = await http
          .patch(
            Uri.parse('$_baseUrl/transfers/$transferId/receive'),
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
          'message': responseData['message'] ?? 'Transfer marked as received successfully',
          'data': responseData['data'],
        };
      } else if (response.statusCode == 404) {
        throw Exception('Transfer not found');
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception(
          responseData['message'] ?? 'Failed to mark transfer as received',
        );
      }
    } catch (e) {
      debugPrint('TransferService.markAsReceived error: $e');
      rethrow;
    }
  }

  /// Get transfer statistics
  /// 
  /// Returns statistics about transfers including counts by status,
  /// total amounts, and outlet summaries.
  /// 
  /// Throws [Exception] if the API request fails
  static Future<Map<String, dynamic>> getTransferStatistics() async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await http
          .get(
            Uri.parse('$_baseUrl/transfers/statistics'),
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
          throw Exception(responseData['message'] ?? 'Failed to fetch transfer statistics');
        }
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      debugPrint('TransferService.getTransferStatistics error: $e');
      rethrow;
    }
  }

  /// Validate transfer data before sending to API
  /// 
  /// [transferData] The transfer data to validate
  /// 
  /// Throws [Exception] if validation fails
  static void _validateTransferData(Map<String, dynamic> transferData) {
    if (transferData['transfer_date'] == null ||
        transferData['transfer_date'].toString().trim().isEmpty) {
      throw Exception('Transfer date is required');
    }

    if (transferData['from_outlet_id'] == null) {
      throw Exception('Source outlet ID is required');
    }

    if (transferData['to_outlet_id'] == null) {
      throw Exception('Destination outlet ID is required');
    }

    if (transferData['from_outlet_id'] == transferData['to_outlet_id']) {
      throw Exception('Source and destination outlets cannot be the same');
    }

    if (transferData['items'] == null || (transferData['items'] as List).isEmpty) {
      throw Exception('At least one transfer item is required');
    }

    // Validate each item
    final items = transferData['items'] as List;
    for (int i = 0; i < items.length; i++) {
      final item = items[i] as Map<String, dynamic>;
      
      if (item['item_code'] == null || item['item_code'].toString().trim().isEmpty) {
        throw Exception('Item code is required for item ${i + 1}');
      }
      
      if (item['quantity'] == null || item['quantity'] <= 0) {
        throw Exception('Valid quantity is required for item ${i + 1}');
      }
    }
  }
}
