import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../api.dart';
import 'authService/auth_service.dart';
import '../models/direct_purchase.dart';

class ApiResult<T> {
  final bool success;
  final T data;
  final String? message;
  final Map<String, dynamic>? extra;

  ApiResult({
    required this.success,
    required this.data,
    this.message,
    this.extra,
  });
}

class DirectPurchaseService {
  static const String _baseUrl = Api.baseUrl;
  static const Duration _timeout = Duration(seconds: 15);
  static http.Client? _httpClient;

  static http.Client get _client {
    _httpClient ??= http.Client();
    return _httpClient!;
  }

  static void dispose() {
    _httpClient?.close();
    _httpClient = null;
  }

  // List / Index
  static Future<ApiResult<List<DirectPurchase>>> getDirectPurchases({
    int? page,
    int? perPage,
    String? status,
    String? search,
    String? sortBy,
    String? sortOrder,
    String? startDate,
    String? endDate,
    String? storeId,
    String? expenseId,
    String? createdById,
    String? minTotal,
    String? maxTotal,
    Map<String, dynamic>? filters,
  }) async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) throw Exception('Authentication token not found');

      final query = <String, String>{};
      if (page != null) query['page'] = page.toString();
      if (perPage != null) query['per_page'] = perPage.toString();
      if (status != null && status.isNotEmpty) query['status'] = status;
      if (search != null && search.isNotEmpty) query['search'] = search;
      if (sortBy != null && sortBy.isNotEmpty) query['sort_by'] = sortBy;
      if (sortOrder != null && sortOrder.isNotEmpty)
        query['sort_order'] = sortOrder;
      if (startDate != null && startDate.isNotEmpty)
        query['start_date'] = startDate;
      if (endDate != null && endDate.isNotEmpty) query['end_date'] = endDate;
      if (storeId != null && storeId.isNotEmpty) query['store_id'] = storeId;
      if (expenseId != null && expenseId.isNotEmpty)
        query['expense_id'] = expenseId;
      if (createdById != null && createdById.isNotEmpty)
        query['created_by_id'] = createdById;
      if (minTotal != null && minTotal.isNotEmpty)
        query['min_total'] = minTotal;
      if (maxTotal != null && maxTotal.isNotEmpty)
        query['max_total'] = maxTotal;

      // Apply additional filters from filters parameter
      if (filters != null) {
        filters.forEach((key, value) {
          if (value != null && value.toString().isNotEmpty) {
            query[key] = value.toString();
          }
        });
      }

      final uri = Uri.parse(
        '$_baseUrl/direct-purchases',
      ).replace(queryParameters: query);
      final response = await _client
          .get(
            uri,
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(_timeout);

      final body = jsonDecode(response.body);
      if (response.statusCode == 200) {
        final parsed = DirectPurchaseListResponse.fromJson(body);
        return ApiResult(
          success: true,
          data: parsed.data,
          extra: {'pagination': parsed.pagination},
        );
      }
      throw Exception(body['message']?.toString() ?? 'Failed to fetch data');
    } catch (e) {
      debugPrint('DirectPurchaseService.getDirectPurchases error: $e');
      return ApiResult(
        success: false,
        data: <DirectPurchase>[],
        message: _normalizeError(e),
      );
    }
  }

  // Show
  static Future<ApiResult<DirectPurchase?>> getDirectPurchaseDetail(
    String id,
  ) async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) throw Exception('Authentication token not found');

      final response = await _client
          .get(
            Uri.parse('$_baseUrl/direct-purchases/$id'),
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(_timeout);

      final body = jsonDecode(response.body);
      if (response.statusCode == 200) {
        final dataJson = body['data'] is Map<String, dynamic>
            ? body['data'] as Map<String, dynamic>
            : body['data'];
        final dp = DirectPurchase.fromJson(dataJson);
        return ApiResult(success: true, data: dp);
      }
      throw Exception(body['message']?.toString() ?? 'Failed to fetch detail');
    } catch (e) {
      debugPrint('DirectPurchaseService.getDirectPurchaseDetail error: $e');
      return ApiResult(success: false, data: null, message: _normalizeError(e));
    }
  }

  // Create
  static Future<ApiResult<DirectPurchase?>> createDirectPurchase({
    required String purchaseStoreName,
    required String expenseId,
    required List<Map<String, dynamic>> details,
    String? notes,
    List<File>? attachmentFiles,
    List<Uint8List>? webAttachmentBytes,
    List<String>? webAttachmentFilenames,
  }) async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) throw Exception('Authentication token not found');

      final uri = Uri.parse('$_baseUrl/direct-purchases/add');
      final request = http.MultipartRequest('POST', uri);
      request.headers.addAll({
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      });

      request.fields['purchase_store_name'] = purchaseStoreName;
      request.fields['expense_id'] = expenseId;

      // Kirim details sebagai array form-data agar lolos validasi Laravel
      for (int i = 0; i < details.length; i++) {
        final d = details[i];
        final itemId = (d['item_id'] ?? '').toString();
        final qty = d['quantity'] is num
            ? (d['quantity'] as num).toInt().toString()
            : (d['quantity']?.toString() ?? '0');
        final price = d['item_price'] is num
            ? (d['item_price'] as num).toString()
            : (d['item_price']?.toString() ?? '0');
        request.fields['details[$i][item_id]'] = itemId;
        request.fields['details[$i][quantity]'] = qty;
        request.fields['details[$i][item_price]'] = price;
      }
      if (notes != null) request.fields['notes'] = notes;

      // Handle multiple attachment files
      if (kIsWeb &&
          webAttachmentBytes != null &&
          webAttachmentFilenames != null) {
        for (int i = 0; i < webAttachmentBytes.length; i++) {
          request.files.add(
            http.MultipartFile.fromBytes(
              'attachment_files[$i]',
              webAttachmentBytes[i],
              filename: webAttachmentFilenames[i],
            ),
          );
        }
      } else if (!kIsWeb && attachmentFiles != null) {
        for (int i = 0; i < attachmentFiles.length; i++) {
          request.files.add(
            await http.MultipartFile.fromPath(
              'attachment_files[$i]',
              attachmentFiles[i].path,
            ),
          );
        }
      }

      final streamed = await request.send().timeout(_timeout);
      final response = await http.Response.fromStream(streamed);
      final body = jsonDecode(response.body);
      if (response.statusCode == 200) {
        final dp = DirectPurchase.fromJson(body['data']);
        return ApiResult(
          success: true,
          data: dp,
          message: body['message']?.toString(),
        );
      }
      throw Exception(
        body['message']?.toString() ?? 'Failed to create direct purchase',
      );
    } catch (e) {
      debugPrint('DirectPurchaseService.createDirectPurchase error: $e');
      return ApiResult(success: false, data: null, message: _normalizeError(e));
    }
  }

  // Update (only when pending)
  static Future<ApiResult<DirectPurchase?>> updateDirectPurchase({
    required String id,
    String? purchaseStoreName,
    String? expenseId,
    List<Map<String, dynamic>>? details,
    String? notes,
    List<File>? attachmentFiles,
    List<Uint8List>? webAttachmentBytes,
    List<String>? webAttachmentFilenames,
  }) async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) throw Exception('Authentication token not found');

      final uri = Uri.parse('$_baseUrl/direct-purchases/$id');
      final request = http.MultipartRequest('POST', uri);
      request.headers.addAll({
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
        'X-HTTP-Method-Override': 'PUT',
      });

      if (purchaseStoreName != null)
        request.fields['purchase_store_name'] = purchaseStoreName;
      if (expenseId != null) request.fields['expense_id'] = expenseId;
      if (details != null) {
        for (int i = 0; i < details.length; i++) {
          final d = details[i];
          final itemId = (d['item_id'] ?? '').toString();
          final qty = d['quantity'] is num
              ? (d['quantity'] as num).toInt().toString()
              : (d['quantity']?.toString() ?? '0');
          final price = d['item_price'] is num
              ? (d['item_price'] as num).toString()
              : (d['item_price']?.toString() ?? '0');
          request.fields['details[$i][item_id]'] = itemId;
          request.fields['details[$i][quantity]'] = qty;
          request.fields['details[$i][item_price]'] = price;
        }
      }
      if (notes != null) request.fields['notes'] = notes;

      // Handle multiple attachment files
      if (kIsWeb &&
          webAttachmentBytes != null &&
          webAttachmentFilenames != null) {
        for (int i = 0; i < webAttachmentBytes.length; i++) {
          request.files.add(
            http.MultipartFile.fromBytes(
              'attachment_files[$i]',
              webAttachmentBytes[i],
              filename: webAttachmentFilenames[i],
            ),
          );
        }
      } else if (!kIsWeb && attachmentFiles != null) {
        for (int i = 0; i < attachmentFiles.length; i++) {
          request.files.add(
            await http.MultipartFile.fromPath(
              'attachment_files[$i]',
              attachmentFiles[i].path,
            ),
          );
        }
      }

      final streamed = await request.send().timeout(_timeout);
      final response = await http.Response.fromStream(streamed);
      final body = jsonDecode(response.body);
      if (response.statusCode == 200) {
        final dp = DirectPurchase.fromJson(body['data']);
        return ApiResult(
          success: true,
          data: dp,
          message: body['message']?.toString(),
        );
      }
      throw Exception(
        body['message']?.toString() ?? 'Failed to update direct purchase',
      );
    } catch (e) {
      debugPrint('DirectPurchaseService.updateDirectPurchase error: $e');
      return ApiResult(success: false, data: null, message: _normalizeError(e));
    }
  }

  // Delete (only when reject)
  static Future<ApiResult<bool>> deleteDirectPurchase(String id) async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) throw Exception('Authentication token not found');

      final response = await _client
          .delete(
            Uri.parse('$_baseUrl/direct-purchases/$id'),
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(_timeout);

      if (response.statusCode == 200) {
        return ApiResult(success: true, data: true);
      }
      final body = jsonDecode(response.body);
      throw Exception(body['message']?.toString() ?? 'Failed to delete');
    } catch (e) {
      debugPrint('DirectPurchaseService.deleteDirectPurchase error: $e');
      return ApiResult(
        success: false,
        data: false,
        message: _normalizeError(e),
      );
    }
  }

  // Approvals
  static Future<ApiResult<DirectPurchase?>> approveAM(String id) =>
      _postApproval('approve-am', id);
  static Future<ApiResult<DirectPurchase?>> approveSCM(String id) =>
      _postApproval('approve-scm', id);
  static Future<ApiResult<DirectPurchase?>> approveACC(String id) =>
      _postApproval('approve-acc', id);
  static Future<ApiResult<DirectPurchase?>> reject(
    String id, {
    required String reason,
  }) async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) throw Exception('Authentication token not found');

      final response = await _client
          .post(
            Uri.parse('$_baseUrl/direct-purchases/$id/reject'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode({'rejected_reason': reason}),
          )
          .timeout(_timeout);

      final body = jsonDecode(response.body);
      if (response.statusCode == 200) {
        final dp = DirectPurchase.fromJson(body['data']);
        return ApiResult(
          success: true,
          data: dp,
          message: body['message']?.toString(),
        );
      }
      throw Exception(body['message']?.toString() ?? 'Failed to reject');
    } catch (e) {
      debugPrint('DirectPurchaseService.reject error: $e');
      return ApiResult(success: false, data: null, message: _normalizeError(e));
    }
  }

  static Future<ApiResult<DirectPurchase?>> _postApproval(
    String action,
    String id,
  ) async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) throw Exception('Authentication token not found');

      final response = await _client
          .post(
            Uri.parse('$_baseUrl/direct-purchases/$id/$action'),
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(_timeout);

      final body = jsonDecode(response.body);
      if (response.statusCode == 200) {
        final dp = DirectPurchase.fromJson(body['data']);
        return ApiResult(
          success: true,
          data: dp,
          message: body['message']?.toString(),
        );
      }
      throw Exception(body['message']?.toString() ?? 'Failed to $action');
    } catch (e) {
      debugPrint('DirectPurchaseService._postApproval error: $e');
      return ApiResult(success: false, data: null, message: _normalizeError(e));
    }
  }
}

String _normalizeError(Object e) {
  final text = e.toString();
  if (text.contains('TimeoutException'))
    return 'Request timeout. Periksa koneksi Anda.';
  return text.startsWith('Exception: ')
      ? text.replaceFirst('Exception: ', '')
      : text;
}
