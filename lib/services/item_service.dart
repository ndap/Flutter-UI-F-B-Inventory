import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'dart:math';

/// Service class for handling item operations with dummy data
///
/// This service provides methods to manage items including
/// creating, updating, retrieving, and deleting items.
/// All methods now use dummy data instead of API calls.
class ItemService {
  // Dummy data untuk items
  static final List<Map<String, dynamic>> _dummyItems = [
    {
      'id': 1,
      'code': 'ITM-001',
      'name': 'Laptop Dell Inspiron 15',
      'description': 'Laptop Dell Inspiron 15 inch dengan processor Intel i5',
      'category': 'Elektronik',
      'unit': 'Unit',
      'stock': 25,
      'min_stock': 5,
      'price': 8500000.0,
      'isActive': true,
      'created_at': '2024-01-15T10:00:00Z',
      'updated_at': '2024-01-20T14:30:00Z',
    },
    {
      'id': 2,
      'code': 'ITM-002',
      'name': 'Mouse Wireless Logitech',
      'description': 'Mouse wireless dengan sensor optik 1200 DPI',
      'category': 'Aksesoris',
      'unit': 'Pcs',
      'stock': 150,
      'min_stock': 20,
      'price': 250000.0,
      'isActive': true,
      'created_at': '2024-01-10T09:00:00Z',
      'updated_at': '2024-01-18T16:45:00Z',
    },
    {
      'id': 3,
      'code': 'ITM-003',
      'name': 'Keyboard Mechanical RGB',
      'description': 'Keyboard mechanical dengan LED RGB dan switch blue',
      'category': 'Aksesoris',
      'unit': 'Pcs',
      'stock': 45,
      'min_stock': 10,
      'price': 1200000.0,
      'isActive': true,
      'created_at': '2024-01-12T11:30:00Z',
      'updated_at': '2024-01-19T10:15:00Z',
    },
    {
      'id': 4,
      'code': 'ITM-004',
      'name': 'Monitor LG 24 inch',
      'description': 'Monitor LED 24 inch Full HD dengan port HDMI',
      'category': 'Elektronik',
      'unit': 'Unit',
      'stock': 30,
      'min_stock': 8,
      'price': 1800000.0,
      'isActive': true,
      'created_at': '2024-01-08T14:20:00Z',
      'updated_at': '2024-01-17T13:25:00Z',
    },
    {
      'id': 5,
      'code': 'ITM-005',
      'name': 'Headphone Sony WH-1000XM4',
      'description': 'Headphone wireless dengan noise cancelling',
      'category': 'Audio',
      'unit': 'Pcs',
      'stock': 12,
      'min_stock': 3,
      'price': 3500000.0,
      'isActive': true,
      'created_at': '2024-01-14T16:00:00Z',
      'updated_at': '2024-01-21T09:40:00Z',
    },
    {
      'id': 6,
      'code': 'ITM-006',
      'name': 'Webcam Logitech C920',
      'description': 'Webcam HD 1080p dengan autofocus',
      'category': 'Aksesoris',
      'unit': 'Pcs',
      'stock': 8,
      'min_stock': 5,
      'price': 850000.0,
      'isActive': true,
      'created_at': '2024-01-16T12:15:00Z',
      'updated_at': '2024-01-22T11:20:00Z',
    },
    {
      'id': 7,
      'code': 'ITM-007',
      'name': 'Printer HP LaserJet Pro',
      'description': 'Printer laser monokrom dengan kecepatan 30 ppm',
      'category': 'Elektronik',
      'unit': 'Unit',
      'stock': 15,
      'min_stock': 4,
      'price': 2800000.0,
      'isActive': true,
      'created_at': '2024-01-11T10:45:00Z',
      'updated_at': '2024-01-19T15:30:00Z',
    },
    {
      'id': 8,
      'code': 'ITM-008',
      'name': 'USB Flash Drive 64GB',
      'description': 'USB flash drive dengan kecepatan transfer tinggi',
      'category': 'Storage',
      'unit': 'Pcs',
      'stock': 200,
      'min_stock': 25,
      'price': 180000.0,
      'isActive': true,
      'created_at': '2024-01-09T13:20:00Z',
      'updated_at': '2024-01-20T12:10:00Z',
    },
    {
      'id': 9,
      'code': 'ITM-009',
      'name': 'External HDD 1TB',
      'description': 'Hard disk eksternal portable 1TB USB 3.0',
      'category': 'Storage',
      'unit': 'Pcs',
      'stock': 35,
      'min_stock': 7,
      'price': 950000.0,
      'isActive': true,
      'created_at': '2024-01-13T15:30:00Z',
      'updated_at': '2024-01-21T14:45:00Z',
    },
    {
      'id': 10,
      'code': 'ITM-010',
      'name': 'Gaming Mouse Pad',
      'description': 'Mouse pad gaming dengan ukuran besar dan RGB',
      'category': 'Aksesoris',
      'unit': 'Pcs',
      'stock': 80,
      'min_stock': 15,
      'price': 120000.0,
      'isActive': true,
      'created_at': '2024-01-07T11:00:00Z',
      'updated_at': '2024-01-18T17:20:00Z',
    },
  ];

  // Dummy data untuk categories
  static final List<String> _dummyCategories = [
    'Elektronik',
    'Aksesoris',
    'Audio',
    'Storage',
    'Networking',
    'Software',
    'Peripherals',
  ];

  /// Get all items from dummy data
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
      // Simulate network delay
      await Future.delayed(Duration(milliseconds: 300 + Random().nextInt(500)));

      List<Map<String, dynamic>> filteredItems = List.from(_dummyItems);

      // Apply search filter
      if (search != null && search.isNotEmpty) {
        filteredItems = filteredItems.where((item) {
          final searchLower = search.toLowerCase();
          return item['name'].toString().toLowerCase().contains(searchLower) ||
              item['code'].toString().toLowerCase().contains(searchLower);
        }).toList();
      }

      // Apply category filter
      if (category != null && category.isNotEmpty) {
        filteredItems = filteredItems.where((item) {
          return item['category'].toString().toLowerCase() ==
              category.toLowerCase();
        }).toList();
      }

      // Apply active status filter
      if (isActive != null) {
        filteredItems = filteredItems.where((item) {
          return item['isActive'] == isActive;
        }).toList();
      }

      // Apply sorting
      if (sortBy != null && sortBy.isNotEmpty) {
        filteredItems.sort((a, b) {
          dynamic aValue = a[sortBy];
          dynamic bValue = b[sortBy];

          if (aValue == null) aValue = '';
          if (bValue == null) bValue = '';

          int comparison = 0;
          if (aValue is String && bValue is String) {
            comparison = aValue.compareTo(bValue);
          } else if (aValue is num && bValue is num) {
            comparison = aValue.compareTo(bValue);
          } else {
            comparison = aValue.toString().compareTo(bValue.toString());
          }

          return sortOrder == 'desc' ? -comparison : comparison;
        });
      }

      // Apply pagination
      if (page != null && perPage != null) {
        final startIndex = (page - 1) * perPage;
        final endIndex = startIndex + perPage;
        if (startIndex < filteredItems.length) {
          filteredItems = filteredItems.sublist(
            startIndex,
            endIndex > filteredItems.length ? filteredItems.length : endIndex,
          );
        } else {
          filteredItems = [];
        }
      }

      return filteredItems;
    } catch (e) {
      debugPrint('ItemService.getItems error: $e');
      rethrow;
    }
  }

  /// Get a specific item by ID from dummy data
  ///
  /// [itemId] The ID of the item to retrieve
  ///
  /// Returns an item map or null if not found
  static Future<Map<String, dynamic>?> getItemById(int itemId) async {
    try {
      // Simulate network delay
      await Future.delayed(Duration(milliseconds: 200 + Random().nextInt(300)));

      final item = _dummyItems.firstWhere(
        (item) => item['id'] == itemId,
        orElse: () => <String, dynamic>{},
      );

      return item.isNotEmpty ? item : null;

      return item;
    } catch (e) {
      debugPrint('ItemService.getItemById error: $e');
      rethrow;
    }
  }

  /// Create a new item in dummy data
  ///
  /// [itemData] Map containing item data
  ///
  /// Returns a map with success status and created item data
  static Future<Map<String, dynamic>> createItem(
    Map<String, dynamic> itemData,
  ) async {
    try {
      // Simulate network delay
      await Future.delayed(Duration(milliseconds: 400 + Random().nextInt(600)));

      // Validate required fields
      _validateItemData(itemData);

      // Generate new ID
      final newId = _dummyItems.isNotEmpty
          ? _dummyItems
                    .map((item) => item['id'] as int)
                    .reduce((a, b) => a > b ? a : b) +
                1
          : 1;

      // Create new item
      final newItem = {
        'id': newId,
        'code': itemData['item_code'],
        'name': itemData['item_name'],
        'description': itemData['description'] ?? '',
        'category': itemData['category'],
        'unit': itemData['unit'],
        'stock': itemData['stock'] ?? 0,
        'min_stock': itemData['min_stock'] ?? 0,
        'price': itemData['price'] ?? 0.0,
        'isActive': itemData['is_active'] ?? true,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      };

      _dummyItems.add(newItem);

      return {
        'success': true,
        'message': 'Item created successfully',
        'data': newItem,
      };
    } catch (e) {
      debugPrint('ItemService.createItem error: $e');
      rethrow;
    }
  }

  /// Update an existing item in dummy data
  ///
  /// [itemId] The ID of the item to update
  /// [itemData] Map containing updated item data
  ///
  /// Returns a map with success status and updated item data
  static Future<Map<String, dynamic>> updateItem(
    int itemId,
    Map<String, dynamic> itemData,
  ) async {
    try {
      // Simulate network delay
      await Future.delayed(Duration(milliseconds: 350 + Random().nextInt(450)));

      // Validate required fields
      _validateItemData(itemData);

      final itemIndex = _dummyItems.indexWhere((item) => item['id'] == itemId);
      if (itemIndex == -1) {
        throw Exception('Item not found');
      }

      // Update item
      _dummyItems[itemIndex] = {
        ..._dummyItems[itemIndex],
        'code': itemData['item_code'],
        'name': itemData['item_name'],
        'description':
            itemData['description'] ?? _dummyItems[itemIndex]['description'],
        'category': itemData['category'],
        'unit': itemData['unit'],
        'stock': itemData['stock'] ?? _dummyItems[itemIndex]['stock'],
        'min_stock':
            itemData['min_stock'] ?? _dummyItems[itemIndex]['min_stock'],
        'price': itemData['price'] ?? _dummyItems[itemIndex]['price'],
        'isActive': itemData['is_active'] ?? _dummyItems[itemIndex]['isActive'],
        'updated_at': DateTime.now().toIso8601String(),
      };

      return {
        'success': true,
        'message': 'Item updated successfully',
        'data': _dummyItems[itemIndex],
      };
    } catch (e) {
      debugPrint('ItemService.updateItem error: $e');
      rethrow;
    }
  }

  /// Delete an item from dummy data
  ///
  /// [itemId] The ID of the item to delete
  ///
  /// Returns a map with success status and message
  static Future<Map<String, dynamic>> deleteItem(int itemId) async {
    try {
      // Simulate network delay
      await Future.delayed(Duration(milliseconds: 250 + Random().nextInt(350)));

      final itemIndex = _dummyItems.indexWhere((item) => item['id'] == itemId);
      if (itemIndex == -1) {
        throw Exception('Item not found');
      }

      _dummyItems.removeAt(itemIndex);

      return {'success': true, 'message': 'Item deleted successfully'};
    } catch (e) {
      debugPrint('ItemService.deleteItem error: $e');
      rethrow;
    }
  }

  /// Toggle item active status in dummy data
  ///
  /// [itemId] The ID of the item to toggle
  /// [isActive] New active status
  ///
  /// Returns a map with success status and message
  static Future<Map<String, dynamic>> toggleItemStatus(
    int itemId,
    bool isActive,
  ) async {
    try {
      // Simulate network delay
      await Future.delayed(Duration(milliseconds: 200 + Random().nextInt(300)));

      final itemIndex = _dummyItems.indexWhere((item) => item['id'] == itemId);
      if (itemIndex == -1) {
        throw Exception('Item not found');
      }

      _dummyItems[itemIndex]['isActive'] = isActive;
      _dummyItems[itemIndex]['updated_at'] = DateTime.now().toIso8601String();

      return {
        'success': true,
        'message':
            'Item ${isActive ? 'activated' : 'deactivated'} successfully',
        'data': _dummyItems[itemIndex],
      };
    } catch (e) {
      debugPrint('ItemService.toggleItemStatus error: $e');
      rethrow;
    }
  }

  /// Update item stock in dummy data
  ///
  /// [itemId] The ID of the item to update stock
  /// [newStock] New stock quantity
  /// [reason] Reason for stock adjustment
  ///
  /// Returns a map with success status and message
  static Future<Map<String, dynamic>> updateItemStock(
    int itemId,
    int newStock,
    String reason,
  ) async {
    try {
      // Simulate network delay
      await Future.delayed(Duration(milliseconds: 300 + Random().nextInt(400)));

      if (newStock < 0) {
        throw Exception('Stock quantity cannot be negative');
      }

      if (reason.trim().isEmpty) {
        throw Exception('Reason for stock adjustment is required');
      }

      final itemIndex = _dummyItems.indexWhere((item) => item['id'] == itemId);
      if (itemIndex == -1) {
        throw Exception('Item not found');
      }

      _dummyItems[itemIndex]['stock'] = newStock;
      _dummyItems[itemIndex]['updated_at'] = DateTime.now().toIso8601String();

      return {
        'success': true,
        'message': 'Item stock updated successfully',
        'data': _dummyItems[itemIndex],
      };
    } catch (e) {
      debugPrint('ItemService.updateItemStock error: $e');
      rethrow;
    }
  }

  /// Get item categories from dummy data
  ///
  /// Returns a list of available item categories
  static Future<List<String>> getItemCategories() async {
    try {
      // Simulate network delay
      await Future.delayed(Duration(milliseconds: 150 + Random().nextInt(250)));

      return List.from(_dummyCategories);
    } catch (e) {
      debugPrint('ItemService.getItemCategories error: $e');
      rethrow;
    }
  }

  /// Get items with low stock from dummy data
  ///
  /// [threshold] Stock threshold (optional, uses min_stock if not provided)
  ///
  /// Returns a list of items with low stock
  static Future<List<Map<String, dynamic>>> getLowStockItems({
    int? threshold,
  }) async {
    try {
      // Simulate network delay
      await Future.delayed(Duration(milliseconds: 250 + Random().nextInt(350)));

      return _dummyItems
          .where((item) {
            final minStock = item['min_stock'] ?? 0;
            final currentStock = item['stock'] ?? 0;
            final stockThreshold = threshold ?? minStock;
            return currentStock <= stockThreshold;
          })
          .map(
            (item) => {
              'id': item['id'],
              'code': item['code'],
              'name': item['name'],
              'category': item['category'],
              'unit': item['unit'],
              'stock': item['stock'],
              'min_stock': item['min_stock'],
              'stock_difference':
                  (item['min_stock'] ?? 0) - (item['stock'] ?? 0),
            },
          )
          .toList();
    } catch (e) {
      debugPrint('ItemService.getLowStockItems error: $e');
      rethrow;
    }
  }

  /// Get item statistics from dummy data
  ///
  /// Returns statistics about items including total count, active count,
  /// low stock count, and category distribution.
  static Future<Map<String, dynamic>> getItemStatistics() async {
    try {
      // Simulate network delay
      await Future.delayed(Duration(milliseconds: 300 + Random().nextInt(400)));

      final totalItems = _dummyItems.length;
      final activeItems = _dummyItems
          .where((item) => item['isActive'] == true)
          .length;
      final inactiveItems = totalItems - activeItems;

      // Count low stock items
      final lowStockItems = _dummyItems.where((item) {
        final minStock = item['min_stock'] ?? 0;
        final currentStock = item['stock'] ?? 0;
        return currentStock <= minStock;
      }).length;

      // Category distribution
      final categoryDistribution = <String, int>{};
      for (final item in _dummyItems) {
        final category = item['category'] ?? 'Unknown';
        categoryDistribution[category] =
            (categoryDistribution[category] ?? 0) + 1;
      }

      // Total stock value
      final totalStockValue = _dummyItems.fold<double>(
        0.0,
        (sum, item) => sum + ((item['stock'] ?? 0) * (item['price'] ?? 0.0)),
      );

      return {
        'total_items': totalItems,
        'active_items': activeItems,
        'inactive_items': inactiveItems,
        'low_stock_items': lowStockItems,
        'category_distribution': categoryDistribution,
        'total_stock_value': totalStockValue,
        'average_price': totalItems > 0 ? totalStockValue / totalItems : 0.0,
      };
    } catch (e) {
      debugPrint('ItemService.getItemStatistics error: $e');
      rethrow;
    }
  }

  /// Validate item data before processing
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
