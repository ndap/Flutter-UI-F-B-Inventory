import 'dart:convert';
import '../../utils/http_client_optimizer.dart';
import '../../models/item_uom_type_trans.dart';

class ItemUoMTypeTransService {
  static Future<Map<String, dynamic>> getItemUoMTypeTrans({
    String? itemId,
    String? uomId,
    String? transactionTypeId,
    bool? isActive,
    int? page,
    int? perPage,
  }) async {
    try {
      final queryParams = <String, String>{};
      if (itemId != null && itemId.isNotEmpty) queryParams['item_id'] = itemId;
      if (uomId != null && uomId.isNotEmpty) queryParams['uom_id'] = uomId;
      if (transactionTypeId != null && transactionTypeId.isNotEmpty) {
        queryParams['transaction_type_id'] = transactionTypeId;
      }
      if (isActive != null) queryParams['isActive'] = isActive ? '1' : '0';
      if (page != null) queryParams['page'] = page.toString();
      if (perPage != null) queryParams['per_page'] = perPage.toString();

      final queryString = queryParams.entries
          .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
          .join('&');

      final response = await HttpClientOptimizer.makeRequest(
        'GET',
        '/item-uom-type-trans/?$queryString',
        requireAuth: true,
        enableDeduplication: true,
      );

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final data = responseData['data'];
        final list = (data is Map && data['data'] != null)
            ? data['data']
            : data;
        final items = (list as List)
            .map((e) => ItemUoMTypeTransModel.fromJson(e))
            .toList();
        return {
          'success': true,
          'data': items,
          'pagination': responseData['pagination'] ?? data['pagination'],
        };
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception(
          responseData['message'] ?? 'Failed to fetch item UoM type trans',
        );
      }
    } catch (e) {
      final msg = e.toString().contains('TimeoutException')
          ? 'Request timeout. Silakan coba lagi.'
          : e.toString().replaceFirst('Exception: ', '');
      return {'success': false, 'message': msg};
    }
  }

  static Future<Map<String, dynamic>> getItemUoMTypeTransById(String id) async {
    try {
      final response = await HttpClientOptimizer.makeRequest(
        'GET',
        '/item-uom-type-trans/$id',
        requireAuth: true,
        enableDeduplication: true,
      );

      final responseData = jsonDecode(response.body);
      if (response.statusCode == 200) {
        final data = responseData['data'] ?? responseData;
        return {'success': true, 'data': ItemUoMTypeTransModel.fromJson(data)};
      } else if (response.statusCode == 404) {
        throw Exception('Item UoM Type Trans not found');
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception(
          responseData['message'] ?? 'Failed to fetch item UoM type trans',
        );
      }
    } catch (e) {
      final msg = e.toString().contains('TimeoutException')
          ? 'Request timeout. Silakan coba lagi.'
          : e.toString().replaceFirst('Exception: ', '');
      return {'success': false, 'message': msg};
    }
  }

  static Future<Map<String, dynamic>> createItemUoMTypeTrans({
    required String itemId,
    required String uomId,
    required String transactionTypeId,
  }) async {
    try {
      final body = jsonEncode({
        'item_id': itemId,
        'uom_id': uomId,
        'transaction_type_id': transactionTypeId,
      });

      final response = await HttpClientOptimizer.makeRequest(
        'POST',
        '/item-uom-type-trans/add',
        body: body,
        requireAuth: true,
        enableDeduplication: false,
      );

      final responseData = jsonDecode(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'message': responseData['message'] ?? 'Item UoM Type Trans created',
          'data': ItemUoMTypeTransModel.fromJson(responseData['data'] ?? {}),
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
        throw Exception(
          responseData['message'] ?? 'Failed to create item UoM type trans',
        );
      }
    } catch (e) {
      final msg = e.toString().contains('TimeoutException')
          ? 'Request timeout. Silakan coba lagi.'
          : e.toString().replaceFirst('Exception: ', '');
      return {'success': false, 'message': msg};
    }
  }

  static Future<Map<String, dynamic>> updateItemUoMTypeTrans({
    required String id,
    required String itemId,
    required String uomId,
    required String transactionTypeId,
  }) async {
    try {
      final body = jsonEncode({
        'item_id': itemId,
        'uom_id': uomId,
        'transaction_type_id': transactionTypeId,
      });

      final response = await HttpClientOptimizer.makeRequest(
        'PUT',
        '/item-uom-type-trans/$id/update',
        body: body,
        requireAuth: true,
        enableDeduplication: false,
      );

      final responseData = jsonDecode(response.body);
      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': responseData['message'] ?? 'Item UoM Type Trans updated',
          'data': ItemUoMTypeTransModel.fromJson(responseData['data'] ?? {}),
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
        throw Exception('Item UoM Type Trans not found');
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception(
          responseData['message'] ?? 'Failed to update item UoM type trans',
        );
      }
    } catch (e) {
      final msg = e.toString().contains('TimeoutException')
          ? 'Request timeout. Silakan coba lagi.'
          : e.toString().replaceFirst('Exception: ', '');
      return {'success': false, 'message': msg};
    }
  }

  static Future<Map<String, dynamic>> deleteItemUoMTypeTrans(String id) async {
    try {
      final response = await HttpClientOptimizer.makeRequest(
        'DELETE',
        '/item-uom-type-trans/$id/delete',
        requireAuth: true,
        enableDeduplication: false,
      );

      final responseData = jsonDecode(response.body);
      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': responseData['message'] ?? 'Item UoM Type Trans deleted',
        };
      } else if (response.statusCode == 404) {
        throw Exception('Item UoM Type Trans not found');
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception(
          responseData['message'] ?? 'Failed to delete item UoM type trans',
        );
      }
    } catch (e) {
      final msg = e.toString().contains('TimeoutException')
          ? 'Request timeout. Silakan coba lagi.'
          : e.toString().replaceFirst('Exception: ', '');
      return {'success': false, 'message': msg};
    }
  }
}
