import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../api.dart';

class ItemService {
  // Helper untuk mendapatkan token dari SharedPreferences
  static Future<String?> _getAuthToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  // Get all active items (isActive = true/1)
  static Future<List<Map<String, dynamic>>> getItems() async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await http
          .get(
            Uri.parse('${Api.baseUrl}/items?isActive=1'),
            headers: Api.getAuthHeaders(token),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        if (responseData['success'] == true && responseData['data'] != null) {
          final List<dynamic> data = responseData['data'];
          return data
              .map(
                (item) => {
                  'id': item['id'],
                  'code': item['item_code'] ?? item['code'],
                  'name': item['item_name'] ?? item['name'],
                  'description': item['description'],
                  'category': item['category'],
                  'unit': item['unit'],
                  'stock': item['stock'],
                  'min_stock': item['min_stock'],
                  'price': item['price'],
                  'isActive': item['is_active'] ?? item['isActive'],
                  'created_at': item['created_at'],
                  'updated_at': item['updated_at'],
                },
              )
              .toList();
        } else {
          throw Exception(responseData['message'] ?? 'Failed to fetch items');
        }
      } else {
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error fetching items: $e');
    }
  }

  // Get single item by ID
  static Future<Map<String, dynamic>> getItem(int id) async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await http
          .get(
            Uri.parse('${Api.baseUrl}/items/$id'),
            headers: Api.getAuthHeaders(token),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        if (responseData['success'] == true && responseData['data'] != null) {
          final item = responseData['data'];
          return {
            'id': item['id'],
            'code': item['item_code'] ?? item['code'],
            'name': item['item_name'] ?? item['name'],
            'description': item['description'],
            'category': item['category'],
            'unit': item['unit'],
            'stock': item['stock'],
            'min_stock': item['min_stock'],
            'price': item['price'],
            'isActive': item['is_active'] ?? item['isActive'],
            'created_at': item['created_at'],
            'updated_at': item['updated_at'],
          };
        } else {
          throw Exception(responseData['message'] ?? 'Failed to fetch item');
        }
      } else {
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error fetching item: $e');
    }
  }

  // Search items by keyword
  static Future<List<Map<String, dynamic>>> searchItems(String keyword) async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await http
          .get(
            Uri.parse('${Api.baseUrl}/items/search?q=$keyword&isActive=1'),
            headers: Api.getAuthHeaders(token),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        if (responseData['success'] == true && responseData['data'] != null) {
          final List<dynamic> data = responseData['data'];
          return data
              .map(
                (item) => {
                  'id': item['id'],
                  'code': item['item_code'] ?? item['code'],
                  'name': item['item_name'] ?? item['name'],
                  'description': item['description'],
                  'category': item['category'],
                  'unit': item['unit'],
                  'stock': item['stock'],
                  'min_stock': item['min_stock'],
                  'price': item['price'],
                  'isActive': item['is_active'] ?? item['isActive'],
                  'created_at': item['created_at'],
                  'updated_at': item['updated_at'],
                },
              )
              .toList();
        } else {
          throw Exception(responseData['message'] ?? 'Failed to search items');
        }
      } else {
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error searching items: $e');
    }
  }

  // Get items by category
  static Future<List<Map<String, dynamic>>> getItemsByCategory(
    String category,
  ) async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await http
          .get(
            Uri.parse('${Api.baseUrl}/items?category=$category&isActive=1'),
            headers: Api.getAuthHeaders(token),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        if (responseData['success'] == true && responseData['data'] != null) {
          final List<dynamic> data = responseData['data'];
          return data
              .map(
                (item) => {
                  'id': item['id'],
                  'code': item['item_code'] ?? item['code'],
                  'name': item['item_name'] ?? item['name'],
                  'description': item['description'],
                  'category': item['category'],
                  'unit': item['unit'],
                  'stock': item['stock'],
                  'min_stock': item['min_stock'],
                  'price': item['price'],
                  'isActive': item['is_active'] ?? item['isActive'],
                  'created_at': item['created_at'],
                  'updated_at': item['updated_at'],
                },
              )
              .toList();
        } else {
          throw Exception(
            responseData['message'] ?? 'Failed to fetch items by category',
          );
        }
      } else {
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error fetching items by category: $e');
    }
  }
}
