import 'dart:convert';
import '../../utils/http_client_optimizer.dart';
import '../../models/item.dart';

class ItemService {
  static Future<Map<String, dynamic>> getItems({
    String? search,
    bool? isActive,
    String? startDate,
    String? endDate,
    String? sortBy,
    String? sortOrder,
    int? page,
    int? perPage,
  }) async {
    try {
      final queryParams = <String, String>{};
      if (search != null && search.isNotEmpty) queryParams['search'] = search;
      if (isActive != null) queryParams['isActive'] = isActive ? '1' : '0';
      if (startDate != null && startDate.isNotEmpty) {
        queryParams['start_date'] = startDate;
      }
      if (endDate != null && endDate.isNotEmpty) {
        queryParams['end_date'] = endDate;
      }
      if (sortBy != null && sortBy.isNotEmpty) queryParams['sort_by'] = sortBy;
      if (sortOrder != null && sortOrder.isNotEmpty) {
        queryParams['sort_order'] = sortOrder;
      }
      if (page != null) queryParams['page'] = page.toString();
      if (perPage != null) queryParams['per_page'] = perPage.toString();

      final queryString = queryParams.entries
          .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
          .join('&');

      final response = await HttpClientOptimizer.makeRequest(
        'GET',
        '/items/?$queryString',
        requireAuth: true,
        enableDeduplication: true,
      );

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final data = responseData['data'];
        final list = (data is Map && data['data'] != null)
            ? data['data']
            : data;
        final items = (list as List).map((e) => ItemModel.fromJson(e)).toList();
        return {
          'success': true,
          'data': items,
          'pagination': responseData['pagination'] ?? data['pagination'],
        };
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception(responseData['message'] ?? 'Failed to fetch items');
      }
    } catch (e) {
      final msg = e.toString().contains('TimeoutException')
          ? 'Request timeout. Silakan coba lagi.'
          : e.toString().replaceFirst('Exception: ', '');
      return {'success': false, 'message': msg};
    }
  }

  static Future<Map<String, dynamic>> getItemById(String itemId) async {
    try {
      final response = await HttpClientOptimizer.makeRequest(
        'GET',
        '/items/$itemId',
        requireAuth: true,
        enableDeduplication: true,
      );

      final responseData = jsonDecode(response.body);
      if (response.statusCode == 200) {
        final data = responseData['data'] ?? responseData;
        return {'success': true, 'data': ItemModel.fromJson(data)};
      } else if (response.statusCode == 404) {
        throw Exception('Item not found');
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception(responseData['message'] ?? 'Failed to fetch item');
      }
    } catch (e) {
      return {
        'success': false,
        'message': e.toString().replaceFirst('Exception: ', ''),
      };
    }
  }

  static Future<Map<String, dynamic>> createItem({
    required String itemName,
  }) async {
    try {
      final body = jsonEncode({'item_name': itemName});

      final response = await HttpClientOptimizer.makeRequest(
        'POST',
        '/items/add',
        body: body,
        requireAuth: true,
        enableDeduplication: false,
      );

      final responseData = jsonDecode(response.body);
      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': responseData['message'] ?? 'Item created',
          'data': ItemModel.fromJson(responseData['data'] ?? {}),
        };
      } else if (response.statusCode == 422) {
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
        throw Exception(responseData['message'] ?? 'Failed to create item');
      }
    } catch (e) {
      return {
        'success': false,
        'message': e.toString().replaceFirst('Exception: ', ''),
      };
    }
  }

  static Future<Map<String, dynamic>> updateItem({
    required String itemId,
    required String itemName,
  }) async {
    try {
      final body = jsonEncode({'item_name': itemName});
      final response = await HttpClientOptimizer.makeRequest(
        'PUT',
        '/items/$itemId/update',
        body: body,
        requireAuth: true,
        enableDeduplication: false,
      );

      final responseData = jsonDecode(response.body);
      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': responseData['message'] ?? 'Item updated',
          'data': ItemModel.fromJson(responseData['data'] ?? {}),
        };
      } else if (response.statusCode == 422) {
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
        throw Exception(responseData['message'] ?? 'Failed to update item');
      }
    } catch (e) {
      return {
        'success': false,
        'message': e.toString().replaceFirst('Exception: ', ''),
      };
    }
  }
}
