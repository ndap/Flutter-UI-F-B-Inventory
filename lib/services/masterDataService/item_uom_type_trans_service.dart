import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../api.dart';
import '../authService/auth_service.dart';
import '../../models/item_uom_type_trans.dart';

class ItemUoMTypeTransService {
  static const String _baseUrl = Api.baseUrl;
  static const Duration _requestTimeout = Duration(seconds: 12);

  static Future<Map<String, dynamic>> getItemUoMTypeTrans({
    String? itemId,
    String? uomId,
    String? transactionTypeId,
    bool? isActive,
    int? page,
    int? perPage,
  }) async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final queryParams = <String, String>{};
      if (itemId != null && itemId.isNotEmpty) queryParams['item_id'] = itemId;
      if (uomId != null && uomId.isNotEmpty) queryParams['uom_id'] = uomId;
      if (transactionTypeId != null && transactionTypeId.isNotEmpty) {
        queryParams['transaction_type_id'] = transactionTypeId;
      }
      if (isActive != null) queryParams['isActive'] = isActive ? '1' : '0';
      if (page != null) queryParams['page'] = page.toString();
      if (perPage != null) queryParams['per_page'] = perPage.toString();

      final uri = Uri.parse(
        '$_baseUrl/item-uom-type-trans/',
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
      final token = await AuthService.getValidToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await http
          .get(
            Uri.parse('$_baseUrl/item-uom-type-trans/$id'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(_requestTimeout);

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
      final token = await AuthService.getValidToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final body = jsonEncode({
        'item_id': itemId,
        'uom_id': uomId,
        'transaction_type_id': transactionTypeId,
      });

      final response = await http
          .post(
            Uri.parse('$_baseUrl/item-uom-type-trans/add'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: body,
          )
          .timeout(_requestTimeout);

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
      final token = await AuthService.getValidToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final body = jsonEncode({
        'item_id': itemId,
        'uom_id': uomId,
        'transaction_type_id': transactionTypeId,
      });

      final response = await http
          .put(
            Uri.parse('$_baseUrl/item-uom-type-trans/$id/update'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: body,
          )
          .timeout(_requestTimeout);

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
      final token = await AuthService.getValidToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await http
          .delete(
            Uri.parse('$_baseUrl/item-uom-type-trans/$id/delete'),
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
