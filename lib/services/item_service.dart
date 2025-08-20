import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import '../api.dart';
import 'auth_service.dart';

/// Service class for handling item operations
/// 
/// This service provides methods to manage items including
/// creating, updating, retrieving, and deleting items.
/// All methods include proper error handling and authentication.
class ItemService {
  static const String _baseUrl = Api.baseUrl;
  
  /// Timeout duration for API requests
  static const Duration _requestTimeout = Duration(seconds: 30);

  /// Get all items from the API
  /// 
  /// [search] Search term for item name or code
  /// [category] Filter by item category
  /// [isActive] Filter by active status (true for active items only)
  /// [sortBy] Field to sort by (name, code, category, stock)
  /// [sortOrder] Sort order (asc, desc)
  /// [page] Page number for pagination
  /// [perPage] Number of items per page
  /// 
  /// Returns a list of item maps
  /// 
  /// Throws [Exception] if the API request fails
  static Future<List<Map<String, dynamic>>> getItems({
    String? search,
    String? category,
    bool? isActive,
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
      if (search != null && search.isNotEmpty) queryParams['search'] = search;
      if (category != null && category.isNotEmpty) queryParams['category'] = category;
      if (isActive != null) queryParams['is_active'] = isActive ? '1' : '0';
      if (sortBy != null && sortBy.isNotEmpty) queryParams['sort_by'] = sortBy;
      if (sortOrder != null && sortOrder.isNotEmpty) queryParams['sort_order'] = sortOrder;
      if (page != null) queryParams['page'] = page.toString();
      if (perPage != null) queryParams['per_page'] = perPage.toString();

      final uri = Uri.parse('$_baseUrl/items').replace(queryParameters: queryParams);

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
          return itemsData.map((item) => {
            'id': item['id'],
            'code': item['item_code'] ?? item['code'],
            'name': item['item_name'] ?? item['name'],
            'description': item['description'],
            'category': item['category'],
            'unit': item['unit'],
            'stock': item['stock'] ?? 0,
            'min_stock': item['min_stock'] ?? 0,
            'price': item['price'] ?? 0.0,
            'isActive': item['is_active'] ?? item['isActive'] ?? true,
            'created_at': item['created_at'],
            'updated_at': item['updated_at'],
          }).toList();
        } else {
          throw Exception(responseData['message'] ?? 'Failed to fetch items');
        }
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      debugPrint('ItemService.getItems error: $e');
      rethrow;
    }
  }

  /// Get a specific item by ID
  /// 
  /// [itemId] The ID of the item to retrieve
  /// 
  /// Returns an item map or null if not found
  /// 
  /// Throws [Exception] if the API request fails
  static Future<Map<String, dynamic>?> getItemById(int itemId) async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await http
          .get(
            Uri.parse('$_baseUrl/items/$itemId'),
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
          final item = responseData['data'];
          return {
            'id': item['id'],
            'code': item['item_code'] ?? item['code'],
            'name': item['item_name'] ?? item['name'],
            'description': item['description'],
            'category': item['category'],
            'unit': item['unit'],
            'stock': item['stock'] ?? 0,
            'min_stock': item['min_stock'] ?? 0,
            'price': item['price'] ?? 0.0,
            'isActive': item['is_active'] ?? item['isActive'] ?? true,
            'created_at': item['created_at'],
            'updated_at': item['updated_at'],
          };
        } else {
          throw Exception(responseData['message'] ?? 'Failed to fetch item');
        }
      } else if (response.statusCode == 404) {
        return null;
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      debugPrint('ItemService.getItemById error: $e');
      rethrow;
    }
  }

  /// Create a new item
  /// 
  /// [itemData] Map containing item data:
  /// - item_code: Unique item code
  /// - item_name: Name of the item
  /// - description: Item description
  /// - category: Item category
  /// - unit: Unit of measurement
  /// - min_stock: Minimum stock level
  /// - price: Item price
  /// - is_active: Active status (default: true)
  /// 
  /// Returns a map with success status and created item data
  /// 
  /// Throws [Exception] if the API request fails or validation fails
  static Future<Map<String, dynamic>> createItem(
    Map<String, dynamic> itemData,
  ) async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      // Validate required fields
      _validateItemData(itemData);

      final response = await http
          .post(
            Uri.parse('$_baseUrl/items'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode(itemData),
          )
          .timeout(_requestTimeout);

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 201) {
        return {
          'success': true,
          'message': responseData['message'] ?? 'Item created successfully',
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
          responseData['message'] ?? 'Failed to create item',
        );
      }
    } catch (e) {
      debugPrint('ItemService.createItem error: $e');
      rethrow;
    }
  }

  /// Update an existing item
  /// 
  /// [itemId] The ID of the item to update
  /// [itemData] Map containing updated item data
  /// 
  /// Returns a map with success status and updated item data
  /// 
  /// Throws [Exception] if the API request fails
  static Future<Map<String, dynamic>> updateItem(
    int itemId,
    Map<String, dynamic> itemData,
  ) async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      // Validate required fields
      _validateItemData(itemData);

      final response = await http
          .put(
            Uri.parse('$_baseUrl/items/$itemId'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode(itemData),
          )
          .timeout(_requestTimeout);

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': responseData['message'] ?? 'Item updated successfully',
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
        throw Exception('Item not found');
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception(
          responseData['message'] ?? 'Failed to update item',
        );
      }
    } catch (e) {
      debugPrint('ItemService.updateItem error: $e');
      rethrow;
    }
  }

  /// Delete an item
  /// 
  /// [itemId] The ID of the item to delete
  /// 
  /// Returns a map with success status and message
  /// 
  /// Throws [Exception] if the API request fails
  static Future<Map<String, dynamic>> deleteItem(int itemId) async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await http
          .delete(
            Uri.parse('$_baseUrl/items/$itemId'),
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
          'message': responseData['message'] ?? 'Item deleted successfully',
        };
      } else if (response.statusCode == 404) {
        throw Exception('Item not found');
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception(
          responseData['message'] ?? 'Failed to delete item',
        );
      }
    } catch (e) {
      debugPrint('ItemService.deleteItem error: $e');
      rethrow;
    }
  }

  /// Toggle item active status
  /// 
  /// [itemId] The ID of the item to toggle
  /// [isActive] New active status
  /// 
  /// Returns a map with success status and message
  /// 
  /// Throws [Exception] if the API request fails
  static Future<Map<String, dynamic>> toggleItemStatus(
    int itemId,
    bool isActive,
  ) async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final requestData = {
        'is_active': isActive,
      };

      final response = await http
          .patch(
            Uri.parse('$_baseUrl/items/$itemId/toggle-status'),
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
          'message': responseData['message'] ?? 
              'Item ${isActive ? 'activated' : 'deactivated'} successfully',
          'data': responseData['data'],
        };
      } else if (response.statusCode == 404) {
        throw Exception('Item not found');
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception(
          responseData['message'] ?? 'Failed to toggle item status',
        );
      }
    } catch (e) {
      debugPrint('ItemService.toggleItemStatus error: $e');
      rethrow;
    }
  }

  /// Update item stock
  /// 
  /// [itemId] The ID of the item to update stock
  /// [newStock] New stock quantity
  /// [reason] Reason for stock adjustment
  /// 
  /// Returns a map with success status and message
  /// 
  /// Throws [Exception] if the API request fails
  static Future<Map<String, dynamic>> updateItemStock(
    int itemId,
    int newStock,
    String reason,
  ) async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      if (newStock < 0) {
        throw Exception('Stock quantity cannot be negative');
      }

      if (reason.trim().isEmpty) {
        throw Exception('Reason for stock adjustment is required');
      }

      final requestData = {
        'stock': newStock,
        'reason': reason.trim(),
      };

      final response = await http
          .patch(
            Uri.parse('$_baseUrl/items/$itemId/update-stock'),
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
          'message': responseData['message'] ?? 'Item stock updated successfully',
          'data': responseData['data'],
        };
      } else if (response.statusCode == 404) {
        throw Exception('Item not found');
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception(
          responseData['message'] ?? 'Failed to update item stock',
        );
      }
    } catch (e) {
      debugPrint('ItemService.updateItemStock error: $e');
      rethrow;
    }
  }

  /// Get item categories
  /// 
  /// Returns a list of available item categories
  /// 
  /// Throws [Exception] if the API request fails
  static Future<List<String>> getItemCategories() async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await http
          .get(
            Uri.parse('$_baseUrl/items/categories'),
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
          final List<dynamic> categoriesData = responseData['data'];
          return categoriesData.cast<String>();
        } else {
          throw Exception(responseData['message'] ?? 'Failed to fetch item categories');
        }
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      debugPrint('ItemService.getItemCategories error: $e');
      rethrow;
    }
  }

  /// Get items with low stock
  /// 
  /// [threshold] Stock threshold (optional, uses min_stock if not provided)
  /// 
  /// Returns a list of items with low stock
  /// 
  /// Throws [Exception] if the API request fails
  static Future<List<Map<String, dynamic>>> getLowStockItems({
    int? threshold,
  }) async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      // Build query parameters
      final queryParams = <String, String>{};
      if (threshold != null) queryParams['threshold'] = threshold.toString();

      final uri = Uri.parse('$_baseUrl/items/low-stock').replace(queryParameters: queryParams);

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
          return itemsData.map((item) => {
            'id': item['id'],
            'code': item['item_code'] ?? item['code'],
            'name': item['item_name'] ?? item['name'],
            'category': item['category'],
            'unit': item['unit'],
            'stock': item['stock'] ?? 0,
            'min_stock': item['min_stock'] ?? 0,
            'stock_difference': (item['min_stock'] ?? 0) - (item['stock'] ?? 0),
          }).toList();
        } else {
          throw Exception(responseData['message'] ?? 'Failed to fetch low stock items');
        }
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      debugPrint('ItemService.getLowStockItems error: $e');
      rethrow;
    }
  }

  /// Get item statistics
  /// 
  /// Returns statistics about items including total count, active count,
  /// low stock count, and category distribution.
  /// 
  /// Throws [Exception] if the API request fails
  static Future<Map<String, dynamic>> getItemStatistics() async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await http
          .get(
            Uri.parse('$_baseUrl/items/statistics'),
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
          throw Exception(responseData['message'] ?? 'Failed to fetch item statistics');
        }
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      debugPrint('ItemService.getItemStatistics error: $e');
      rethrow;
    }
  }

  /// Validate item data before sending to API
  /// 
  /// [itemData] The item data to validate
  /// 
  /// Throws [Exception] if validation fails
  static void _validateItemData(Map<String, dynamic> itemData) {
    if (itemData['item_code'] == null ||
        itemData['item_code'].toString().trim().isEmpty) {
      throw Exception('Item code is required');
    }

    if (itemData['item_name'] == null ||
        itemData['item_name'].toString().trim().isEmpty) {
      throw Exception('Item name is required');
    }

    if (itemData['category'] == null ||
        itemData['category'].toString().trim().isEmpty) {
      throw Exception('Category is required');
    }

    if (itemData['unit'] == null ||
        itemData['unit'].toString().trim().isEmpty) {
      throw Exception('Unit is required');
    }

    if (itemData['min_stock'] != null && itemData['min_stock'] < 0) {
      throw Exception('Minimum stock cannot be negative');
    }

    if (itemData['price'] != null && itemData['price'] < 0) {
      throw Exception('Price cannot be negative');
    }
  }
}
