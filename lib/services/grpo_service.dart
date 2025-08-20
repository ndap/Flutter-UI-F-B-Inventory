import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import '../models/grpo.dart';
import '../api.dart';
import 'auth_service.dart';

class PurchaseOrderService {
  static const Duration _timeout = Duration(seconds: 30);

  /// Get authentication token from storage
  static Future<String?> _getAuthToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('auth_token');
    } catch (e) {
      debugPrint('Error getting auth token: $e');
      return null;
    }
  }

  /// Get all purchase orders with optional filters
  static Future<List<PurchaseOrder>> getPurchaseOrders({
    String? status,
    String? supplier,
    String? startDate,
    String? endDate,
    int? page,
    int? limit,
  }) async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final queryParams = <String, String>{};
      if (status != null) queryParams['status'] = status;
      if (supplier != null) queryParams['supplier'] = supplier;
      if (startDate != null) queryParams['start_date'] = startDate;
      if (endDate != null) queryParams['end_date'] = endDate;
      if (page != null) queryParams['page'] = page.toString();
      if (limit != null) queryParams['limit'] = limit.toString();

      final uri = Uri.parse('${Api.baseUrl}/purchase-orders')
          .replace(queryParameters: queryParams.isNotEmpty ? queryParams : null);

      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(_timeout);

      if (response.statusCode == 401) {
        await AuthService().logout();
        throw Exception('Session expired. Please login again.');
      }

      if (response.statusCode != 200) {
        throw Exception('Failed to load purchase orders: ${response.statusCode}');
      }

      final data = json.decode(response.body);
      if (data['success'] != true) {
        throw Exception(data['message'] ?? 'Failed to load purchase orders');
      }

      final List<dynamic> ordersData = data['data'];
      return ordersData.map((json) => PurchaseOrder.fromJson(json)).toList();
    } catch (e) {
      debugPrint('Error getting purchase orders: $e');
      rethrow;
    }
  }

  /// Get purchase order by ID
  static Future<PurchaseOrder?> getPurchaseOrderById(int id) async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await http.get(
        Uri.parse('${Api.baseUrl}/purchase-orders/$id'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(_timeout);

      if (response.statusCode == 401) {
        await AuthService().logout();
        throw Exception('Session expired. Please login again.');
      }

      if (response.statusCode == 404) {
        return null;
      }

      if (response.statusCode != 200) {
        throw Exception('Failed to load purchase order: ${response.statusCode}');
      }

      final data = json.decode(response.body);
      if (data['success'] != true) {
        throw Exception(data['message'] ?? 'Failed to load purchase order');
      }

      return PurchaseOrder.fromJson(data['data']);
    } catch (e) {
      debugPrint('Error getting purchase order by ID: $e');
      rethrow;
    }
  }

  /// Create new purchase order
  static Future<PurchaseOrder> createPurchaseOrder(Map<String, dynamic> purchaseOrderData) async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      // Validate required fields
      if (purchaseOrderData['supplier_id'] == null) {
        throw Exception('Supplier is required');
      }
      if (purchaseOrderData['items'] == null || (purchaseOrderData['items'] as List).isEmpty) {
        throw Exception('At least one item is required');
      }

      final response = await http.post(
        Uri.parse('${Api.baseUrl}/purchase-orders'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode(purchaseOrderData),
      ).timeout(_timeout);

      if (response.statusCode == 401) {
        await AuthService().logout();
        throw Exception('Session expired. Please login again.');
      }

      if (response.statusCode != 201) {
        final errorData = json.decode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to create purchase order');
      }

      final data = json.decode(response.body);
      if (data['success'] != true) {
        throw Exception(data['message'] ?? 'Failed to create purchase order');
      }

      return PurchaseOrder.fromJson(data['data']);
    } catch (e) {
      debugPrint('Error creating purchase order: $e');
      rethrow;
    }
  }

  /// Update existing purchase order
  static Future<PurchaseOrder> updatePurchaseOrder(int id, Map<String, dynamic> purchaseOrderData) async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await http.put(
        Uri.parse('${Api.baseUrl}/purchase-orders/$id'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode(purchaseOrderData),
      ).timeout(_timeout);

      if (response.statusCode == 401) {
        await AuthService().logout();
        throw Exception('Session expired. Please login again.');
      }

      if (response.statusCode != 200) {
        final errorData = json.decode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to update purchase order');
      }

      final data = json.decode(response.body);
      if (data['success'] != true) {
        throw Exception(data['message'] ?? 'Failed to update purchase order');
      }

      return PurchaseOrder.fromJson(data['data']);
    } catch (e) {
      debugPrint('Error updating purchase order: $e');
      rethrow;
    }
  }

  /// Delete purchase order
  static Future<bool> deletePurchaseOrder(int id) async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await http.delete(
        Uri.parse('${Api.baseUrl}/purchase-orders/$id'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(_timeout);

      if (response.statusCode == 401) {
        await AuthService().logout();
        throw Exception('Session expired. Please login again.');
      }

      if (response.statusCode != 200) {
        final errorData = json.decode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to delete purchase order');
      }

      final data = json.decode(response.body);
      return data['success'] == true;
    } catch (e) {
      debugPrint('Error deleting purchase order: $e');
      rethrow;
    }
  }

  /// Update purchase order status
  static Future<PurchaseOrder> updatePurchaseOrderStatus(int id, String status) async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await http.patch(
        Uri.parse('${Api.baseUrl}/purchase-orders/$id/status'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({'status': status}),
      ).timeout(_timeout);

      if (response.statusCode == 401) {
        await AuthService().logout();
        throw Exception('Session expired. Please login again.');
      }

      if (response.statusCode != 200) {
        final errorData = json.decode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to update purchase order status');
      }

      final data = json.decode(response.body);
      if (data['success'] != true) {
        throw Exception(data['message'] ?? 'Failed to update purchase order status');
      }

      return PurchaseOrder.fromJson(data['data']);
    } catch (e) {
      debugPrint('Error updating purchase order status: $e');
      rethrow;
    }
  }

  /// Mark purchase order as shipped
  static Future<PurchaseOrder> markAsShipped(int id, Map<String, dynamic> shippingData) async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await http.patch(
        Uri.parse('${Api.baseUrl}/purchase-orders/$id/ship'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode(shippingData),
      ).timeout(_timeout);

      if (response.statusCode == 401) {
        await AuthService().logout();
        throw Exception('Session expired. Please login again.');
      }

      if (response.statusCode != 200) {
        final errorData = json.decode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to mark as shipped');
      }

      final data = json.decode(response.body);
      if (data['success'] != true) {
        throw Exception(data['message'] ?? 'Failed to mark as shipped');
      }

      return PurchaseOrder.fromJson(data['data']);
    } catch (e) {
      debugPrint('Error marking purchase order as shipped: $e');
      rethrow;
    }
  }

  /// Mark purchase order as received
  static Future<PurchaseOrder> markAsReceived(int id, Map<String, dynamic> receivingData) async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await http.patch(
        Uri.parse('${Api.baseUrl}/purchase-orders/$id/receive'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode(receivingData),
      ).timeout(_timeout);

      if (response.statusCode == 401) {
        await AuthService().logout();
        throw Exception('Session expired. Please login again.');
      }

      if (response.statusCode != 200) {
        final errorData = json.decode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to mark as received');
      }

      final data = json.decode(response.body);
      if (data['success'] != true) {
        throw Exception(data['message'] ?? 'Failed to mark as received');
      }

      return PurchaseOrder.fromJson(data['data']);
    } catch (e) {
      debugPrint('Error marking purchase order as received: $e');
      rethrow;
    }
  }

  /// Get purchase order statistics
  static Future<Map<String, dynamic>> getPurchaseOrderStatistics() async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await http.get(
        Uri.parse('${Api.baseUrl}/purchase-orders/statistics'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(_timeout);

      if (response.statusCode == 401) {
        await AuthService().logout();
        throw Exception('Session expired. Please login again.');
      }

      if (response.statusCode != 200) {
        throw Exception('Failed to load purchase order statistics: ${response.statusCode}');
      }

      final data = json.decode(response.body);
      if (data['success'] != true) {
        throw Exception(data['message'] ?? 'Failed to load purchase order statistics');
      }

      return data['data'];
    } catch (e) {
      debugPrint('Error getting purchase order statistics: $e');
      rethrow;
    }
  }

  /// Get suppliers list
  static Future<List<Map<String, dynamic>>> getSuppliers() async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await http.get(
        Uri.parse('${Api.baseUrl}/suppliers'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(_timeout);

      if (response.statusCode == 401) {
        await AuthService().logout();
        throw Exception('Session expired. Please login again.');
      }

      if (response.statusCode != 200) {
        throw Exception('Failed to load suppliers: ${response.statusCode}');
      }

      final data = json.decode(response.body);
      if (data['success'] != true) {
        throw Exception(data['message'] ?? 'Failed to load suppliers');
      }

      return List<Map<String, dynamic>>.from(data['data']);
    } catch (e) {
      debugPrint('Error getting suppliers: $e');
      rethrow;
    }
  }

  /// Fetch pending purchase orders (legacy method for backward compatibility)
  static Future<List<PurchaseOrder>> fetchPendingPO() async {
    return getPurchaseOrders(status: 'pending');
  }
}
