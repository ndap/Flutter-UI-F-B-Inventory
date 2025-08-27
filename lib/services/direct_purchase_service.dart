import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';
import 'package:http/http.dart' as http;
import '../api.dart';
import '../models/direct_purchase.dart';

class DirectPurchaseService {
  // Fetch direct purchases dengan pagination dan filter
  static Future<DirectPurchaseListResponse> getDirectPurchases({
    String? search,
    String? status,
    String? startDate,
    String? endDate,
    String? storeId,
    String? expenseId,
    String? createdById,
    double? minTotal,
    double? maxTotal,
    String sortBy = 'created_at',
    String sortOrder = 'desc',
    int perPage = 15,
    int page = 1,
    String? token,
  }) async {
    try {
      developer.log(
        '🔍 [DEBUG] Starting getDirectPurchases API call',
        name: 'DirectPurchaseService',
      );
      developer.log(
        '🔍 [DEBUG] API Base URL: ${Api.baseUrl}',
        name: 'DirectPurchaseService',
      );

      final queryParams = <String, String>{
        'page': page.toString(),
        'per_page': perPage.toString(),
        'sort_by': sortBy,
        'sort_order': sortOrder,
      };

      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }
      if (status != null && status.isNotEmpty) {
        queryParams['status'] = status;
      }
      if (startDate != null && startDate.isNotEmpty) {
        queryParams['start_date'] = startDate;
      }
      if (endDate != null && endDate.isNotEmpty) {
        queryParams['end_date'] = endDate;
      }
      if (storeId != null && storeId.isNotEmpty) {
        queryParams['store_id'] = storeId;
      }
      if (expenseId != null && expenseId.isNotEmpty) {
        queryParams['expense_id'] = expenseId;
      }
      if (createdById != null && createdById.isNotEmpty) {
        queryParams['created_by_id'] = createdById;
      }
      if (minTotal != null) {
        queryParams['min_total'] = minTotal.toString();
      }
      if (maxTotal != null) {
        queryParams['max_total'] = maxTotal.toString();
      }

      final uri = Uri.parse(
        '${Api.baseUrl}/direct-purchases',
      ).replace(queryParameters: queryParams);

      developer.log(
        '🔍 [DEBUG] Request URL: $uri',
        name: 'DirectPurchaseService',
      );
      developer.log(
        '🔍 [DEBUG] Query Parameters: $queryParams',
        name: 'DirectPurchaseService',
      );
      developer.log(
        '🔍 [DEBUG] Token provided: ${token != null ? 'Yes' : 'No'}',
        name: 'DirectPurchaseService',
      );

      final headers = token != null
          ? Api.getAuthHeaders(token)
          : {'Content-Type': 'application/json'};

      developer.log(
        '🔍 [DEBUG] Request Headers: $headers',
        name: 'DirectPurchaseService',
      );

      final response = await http
          .get(uri, headers: headers)
          .timeout(const Duration(seconds: 30));

      developer.log(
        '🔍 [DEBUG] Response Status Code: ${response.statusCode}',
        name: 'DirectPurchaseService',
      );
      developer.log(
        '🔍 [DEBUG] Response Headers: ${response.headers}',
        name: 'DirectPurchaseService',
      );
      developer.log(
        '🔍 [DEBUG] Response Body: ${response.body}',
        name: 'DirectPurchaseService',
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final directPurchases = (data['data'] as List)
            .map((item) => DirectPurchase.fromJson(item))
            .toList();

        developer.log(
          '✅ [DEBUG] Successfully fetched ${directPurchases.length} direct purchases',
          name: 'DirectPurchaseService',
        );

        return DirectPurchaseListResponse.success(
          data: directPurchases,
          pagination: data['pagination'],
        );
      } else {
        developer.log(
          '❌ [DEBUG] Failed to fetch direct purchases. Status: ${response.statusCode}',
          name: 'DirectPurchaseService',
        );
        return DirectPurchaseListResponse.error(
          'Failed to fetch direct purchases',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      developer.log(
        '💥 [DEBUG] Exception in getDirectPurchases: $e',
        name: 'DirectPurchaseService',
      );
      return DirectPurchaseListResponse.error('Error: ${e.toString()}');
    }
  }

  // Create new direct purchase
  static Future<DirectPurchaseResponse> addDirectPurchase({
    required String purchaseStoreName,
    required String expenseId,
    required List<DirectPurchaseDetailRequest> details,
    String? notes,
    File? attachmentFile,
    String? token,
  }) async {
    try {
      developer.log(
        '🔍 [DEBUG] Starting addDirectPurchase API call',
        name: 'DirectPurchaseService',
      );
      developer.log(
        '🔍 [DEBUG] API Base URL: ${Api.baseUrl}',
        name: 'DirectPurchaseService',
      );

      final uri = Uri.parse('${Api.baseUrl}/direct-purchases/add');
      developer.log(
        '🔍 [DEBUG] Request URL: $uri',
        name: 'DirectPurchaseService',
      );

      var request = http.MultipartRequest('POST', uri);

      if (token != null) {
        request.headers.addAll(Api.getAuthHeaders(token));
        developer.log(
          '🔍 [DEBUG] Token provided: Yes',
          name: 'DirectPurchaseService',
        );
      } else {
        developer.log(
          '🔍 [DEBUG] Token provided: No',
          name: 'DirectPurchaseService',
        );
      }

      // Add text fields
      request.fields['purchase_store_name'] = purchaseStoreName;
      request.fields['expense_id'] = expenseId;
      if (notes != null && notes.isNotEmpty) {
        request.fields['notes'] = notes;
      }

      developer.log(
        '🔍 [DEBUG] Request Fields: ${request.fields}',
        name: 'DirectPurchaseService',
      );

      // Add details as JSON string
      final detailsJson = json.encode(details.map((d) => d.toJson()).toList());
      request.fields['details'] = detailsJson;
      developer.log(
        '🔍 [DEBUG] Details JSON: $detailsJson',
        name: 'DirectPurchaseService',
      );

      // Add attachment file if provided
      if (attachmentFile != null) {
        developer.log(
          '🔍 [DEBUG] Attachment file provided: ${attachmentFile.path}',
          name: 'DirectPurchaseService',
        );
        final stream = http.ByteStream(attachmentFile.openRead());
        final length = await attachmentFile.length();
        final multipartFile = http.MultipartFile(
          'attachment_file',
          stream,
          length,
          filename: attachmentFile.path.split('/').last,
        );
        request.files.add(multipartFile);
        developer.log(
          '🔍 [DEBUG] Attachment file size: $length bytes',
          name: 'DirectPurchaseService',
        );
      } else {
        developer.log(
          '🔍 [DEBUG] No attachment file provided',
          name: 'DirectPurchaseService',
        );
      }

      developer.log(
        '🔍 [DEBUG] Request Headers: ${request.headers}',
        name: 'DirectPurchaseService',
      );

      final streamedResponse = await request.send().timeout(
        const Duration(seconds: 60),
      );
      final response = await http.Response.fromStream(streamedResponse);

      developer.log(
        '🔍 [DEBUG] Response Status Code: ${response.statusCode}',
        name: 'DirectPurchaseService',
      );
      developer.log(
        '🔍 [DEBUG] Response Headers: ${response.headers}',
        name: 'DirectPurchaseService',
      );
      developer.log(
        '🔍 [DEBUG] Response Body: ${response.body}',
        name: 'DirectPurchaseService',
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        developer.log(
          '✅ [DEBUG] Successfully created direct purchase',
          name: 'DirectPurchaseService',
        );
        return DirectPurchaseResponse.success(
          message: data['message'] ?? 'Direct purchase created successfully',
          data: DirectPurchase.fromJson(data['data']),
        );
      } else {
        final errorData = json.decode(response.body);
        developer.log(
          '❌ [DEBUG] Failed to create direct purchase. Status: ${response.statusCode}',
          name: 'DirectPurchaseService',
        );
        return DirectPurchaseResponse.error(
          errorData['message'] ?? 'Failed to create direct purchase',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      developer.log(
        '💥 [DEBUG] Exception in addDirectPurchase: $e',
        name: 'DirectPurchaseService',
      );
      return DirectPurchaseResponse.error('Error: ${e.toString()}');
    }
  }

  // Get direct purchase detail by ID
  static Future<DirectPurchaseResponse> getDirectPurchaseDetail(
    String id, {
    String? token,
  }) async {
    try {
      developer.log(
        '🔍 [DEBUG] Starting getDirectPurchaseDetail API call for ID: $id',
        name: 'DirectPurchaseService',
      );
      developer.log(
        '🔍 [DEBUG] API Base URL: ${Api.baseUrl}',
        name: 'DirectPurchaseService',
      );

      final uri = Uri.parse('${Api.baseUrl}/direct-purchases/$id');
      developer.log(
        '🔍 [DEBUG] Request URL: $uri',
        name: 'DirectPurchaseService',
      );

      final headers = token != null
          ? Api.getAuthHeaders(token)
          : {'Content-Type': 'application/json'};

      developer.log(
        '🔍 [DEBUG] Token provided: ${token != null ? 'Yes' : 'No'}',
        name: 'DirectPurchaseService',
      );
      developer.log(
        '🔍 [DEBUG] Request Headers: $headers',
        name: 'DirectPurchaseService',
      );

      final response = await http
          .get(uri, headers: headers)
          .timeout(const Duration(seconds: 30));

      developer.log(
        '🔍 [DEBUG] Response Status Code: ${response.statusCode}',
        name: 'DirectPurchaseService',
      );
      developer.log(
        '🔍 [DEBUG] Response Headers: ${response.headers}',
        name: 'DirectPurchaseService',
      );
      developer.log(
        '🔍 [DEBUG] Response Body: ${response.body}',
        name: 'DirectPurchaseService',
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        developer.log(
          '✅ [DEBUG] Successfully fetched direct purchase detail',
          name: 'DirectPurchaseService',
        );
        return DirectPurchaseResponse.success(
          data: DirectPurchase.fromJson(data['data']),
        );
      } else if (response.statusCode == 404) {
        developer.log(
          '❌ [DEBUG] Direct purchase not found (404)',
          name: 'DirectPurchaseService',
        );
        return DirectPurchaseResponse.error(
          'Direct purchase not found',
          statusCode: response.statusCode,
        );
      } else {
        final errorData = json.decode(response.body);
        developer.log(
          '❌ [DEBUG] Failed to fetch direct purchase detail. Status: ${response.statusCode}',
          name: 'DirectPurchaseService',
        );
        return DirectPurchaseResponse.error(
          errorData['message'] ?? 'Failed to fetch direct purchase detail',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      developer.log(
        '💥 [DEBUG] Exception in getDirectPurchaseDetail: $e',
        name: 'DirectPurchaseService',
      );
      return DirectPurchaseResponse.error('Error: ${e.toString()}');
    }
  }

  // Update direct purchase
  static Future<DirectPurchaseResponse> updateDirectPurchase({
    required String id,
    String? purchaseStoreName,
    String? expenseId,
    List<DirectPurchaseDetailRequest>? details,
    String? notes,
    File? attachmentFile,
    String? token,
  }) async {
    try {
      developer.log(
        '🔍 [DEBUG] Starting updateDirectPurchase API call for ID: $id',
        name: 'DirectPurchaseService',
      );
      developer.log(
        '🔍 [DEBUG] API Base URL: ${Api.baseUrl}',
        name: 'DirectPurchaseService',
      );

      final uri = Uri.parse('${Api.baseUrl}/direct-purchases/$id');
      developer.log(
        '🔍 [DEBUG] Request URL: $uri',
        name: 'DirectPurchaseService',
      );

      var request = http.MultipartRequest('PUT', uri);

      if (token != null) {
        request.headers.addAll(Api.getAuthHeaders(token));
        developer.log(
          '🔍 [DEBUG] Token provided: Yes',
          name: 'DirectPurchaseService',
        );
      } else {
        developer.log(
          '🔍 [DEBUG] Token provided: No',
          name: 'DirectPurchaseService',
        );
      }

      // Add text fields
      if (purchaseStoreName != null) {
        request.fields['purchase_store_name'] = purchaseStoreName;
      }
      if (expenseId != null) {
        request.fields['expense_id'] = expenseId;
      }
      if (notes != null) {
        request.fields['notes'] = notes;
      }

      developer.log(
        '🔍 [DEBUG] Request Fields: ${request.fields}',
        name: 'DirectPurchaseService',
      );

      // Add details as JSON string if provided
      if (details != null) {
        final detailsJson = json.encode(
          details.map((d) => d.toJson()).toList(),
        );
        request.fields['details'] = detailsJson;
        developer.log(
          '🔍 [DEBUG] Details JSON: $detailsJson',
          name: 'DirectPurchaseService',
        );
      }

      // Add attachment file if provided
      if (attachmentFile != null) {
        developer.log(
          '🔍 [DEBUG] Attachment file provided: ${attachmentFile.path}',
          name: 'DirectPurchaseService',
        );
        final stream = http.ByteStream(attachmentFile.openRead());
        final length = await attachmentFile.length();
        final multipartFile = http.MultipartFile(
          'attachment_file',
          stream,
          length,
          filename: attachmentFile.path.split('/').last,
        );
        request.files.add(multipartFile);
        developer.log(
          '🔍 [DEBUG] Attachment file size: $length bytes',
          name: 'DirectPurchaseService',
        );
      } else {
        developer.log(
          '🔍 [DEBUG] No attachment file provided',
          name: 'DirectPurchaseService',
        );
      }

      developer.log(
        '🔍 [DEBUG] Request Headers: ${request.headers}',
        name: 'DirectPurchaseService',
      );

      final streamedResponse = await request.send().timeout(
        const Duration(seconds: 60),
      );
      final response = await http.Response.fromStream(streamedResponse);

      developer.log(
        '🔍 [DEBUG] Response Status Code: ${response.statusCode}',
        name: 'DirectPurchaseService',
      );
      developer.log(
        '🔍 [DEBUG] Response Headers: ${response.headers}',
        name: 'DirectPurchaseService',
      );
      developer.log(
        '🔍 [DEBUG] Response Body: ${response.body}',
        name: 'DirectPurchaseService',
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        developer.log(
          '✅ [DEBUG] Successfully updated direct purchase',
          name: 'DirectPurchaseService',
        );
        return DirectPurchaseResponse.success(
          message: data['message'] ?? 'Direct purchase updated successfully',
          data: DirectPurchase.fromJson(data['data']),
        );
      } else {
        final errorData = json.decode(response.body);
        developer.log(
          '❌ [DEBUG] Failed to update direct purchase. Status: ${response.statusCode}',
          name: 'DirectPurchaseService',
        );
        return DirectPurchaseResponse.error(
          errorData['message'] ?? 'Failed to update direct purchase',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      developer.log(
        '💥 [DEBUG] Exception in updateDirectPurchase: $e',
        name: 'DirectPurchaseService',
      );
      return DirectPurchaseResponse.error('Error: ${e.toString()}');
    }
  }

  // Delete direct purchase
  static Future<DirectPurchaseResponse> deleteDirectPurchase(
    String id, {
    String? token,
  }) async {
    try {
      developer.log(
        '🔍 [DEBUG] Starting deleteDirectPurchase API call for ID: $id',
        name: 'DirectPurchaseService',
      );
      developer.log(
        '🔍 [DEBUG] API Base URL: ${Api.baseUrl}',
        name: 'DirectPurchaseService',
      );

      final uri = Uri.parse('${Api.baseUrl}/direct-purchases/$id');
      developer.log(
        '🔍 [DEBUG] Request URL: $uri',
        name: 'DirectPurchaseService',
      );

      final headers = token != null
          ? Api.getAuthHeaders(token)
          : {'Content-Type': 'application/json'};

      developer.log(
        '🔍 [DEBUG] Token provided: ${token != null ? 'Yes' : 'No'}',
        name: 'DirectPurchaseService',
      );
      developer.log(
        '🔍 [DEBUG] Request Headers: $headers',
        name: 'DirectPurchaseService',
      );

      final response = await http
          .delete(uri, headers: headers)
          .timeout(const Duration(seconds: 30));

      developer.log(
        '🔍 [DEBUG] Response Status Code: ${response.statusCode}',
        name: 'DirectPurchaseService',
      );
      developer.log(
        '🔍 [DEBUG] Response Headers: ${response.headers}',
        name: 'DirectPurchaseService',
      );
      developer.log(
        '🔍 [DEBUG] Response Body: ${response.body}',
        name: 'DirectPurchaseService',
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        developer.log(
          '✅ [DEBUG] Successfully deleted direct purchase',
          name: 'DirectPurchaseService',
        );
        return DirectPurchaseResponse.success(
          message: data['message'] ?? 'Direct purchase deleted successfully',
        );
      } else {
        final errorData = json.decode(response.body);
        developer.log(
          '❌ [DEBUG] Failed to delete direct purchase. Status: ${response.statusCode}',
          name: 'DirectPurchaseService',
        );
        return DirectPurchaseResponse.error(
          errorData['message'] ?? 'Failed to delete direct purchase',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      developer.log(
        '💥 [DEBUG] Exception in deleteDirectPurchase: $e',
        name: 'DirectPurchaseService',
      );
      return DirectPurchaseResponse.error('Error: ${e.toString()}');
    }
  }

  // Approve by Area Manager
  static Future<DirectPurchaseResponse> approveAM(
    String id, {
    String? token,
  }) async {
    try {
      developer.log(
        '🔍 [DEBUG] Starting approveAM API call for ID: $id',
        name: 'DirectPurchaseService',
      );
      developer.log(
        '🔍 [DEBUG] API Base URL: ${Api.baseUrl}',
        name: 'DirectPurchaseService',
      );

      final uri = Uri.parse('${Api.baseUrl}/direct-purchases/$id/approve-am');
      developer.log(
        '🔍 [DEBUG] Request URL: $uri',
        name: 'DirectPurchaseService',
      );

      final headers = token != null
          ? Api.getAuthHeaders(token)
          : {'Content-Type': 'application/json'};

      developer.log(
        '🔍 [DEBUG] Token provided: ${token != null ? 'Yes' : 'No'}',
        name: 'DirectPurchaseService',
      );
      developer.log(
        '🔍 [DEBUG] Request Headers: $headers',
        name: 'DirectPurchaseService',
      );

      final response = await http
          .post(uri, headers: headers)
          .timeout(const Duration(seconds: 30));

      developer.log(
        '🔍 [DEBUG] Response Status Code: ${response.statusCode}',
        name: 'DirectPurchaseService',
      );
      developer.log(
        '🔍 [DEBUG] Response Headers: ${response.headers}',
        name: 'DirectPurchaseService',
      );
      developer.log(
        '🔍 [DEBUG] Response Body: ${response.body}',
        name: 'DirectPurchaseService',
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        developer.log(
          '✅ [DEBUG] Successfully approved by Area Manager',
          name: 'DirectPurchaseService',
        );
        return DirectPurchaseResponse.success(
          message: data['message'] ?? 'Approved by Area Manager successfully',
          data: DirectPurchase.fromJson(data['data']),
        );
      } else {
        final errorData = json.decode(response.body);
        developer.log(
          '❌ [DEBUG] Failed to approve by Area Manager. Status: ${response.statusCode}',
          name: 'DirectPurchaseService',
        );
        return DirectPurchaseResponse.error(
          errorData['message'] ?? 'Failed to approve by Area Manager',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      developer.log(
        '💥 [DEBUG] Exception in approveAM: $e',
        name: 'DirectPurchaseService',
      );
      return DirectPurchaseResponse.error('Error: ${e.toString()}');
    }
  }

  // Approve by SCM
  static Future<DirectPurchaseResponse> approveSCM(
    String id, {
    String? token,
  }) async {
    try {
      developer.log(
        '🔍 [DEBUG] Starting approveSCM API call for ID: $id',
        name: 'DirectPurchaseService',
      );
      developer.log(
        '🔍 [DEBUG] API Base URL: ${Api.baseUrl}',
        name: 'DirectPurchaseService',
      );

      final uri = Uri.parse('${Api.baseUrl}/direct-purchases/$id/approve-scm');
      developer.log(
        '🔍 [DEBUG] Request URL: $uri',
        name: 'DirectPurchaseService',
      );

      final headers = token != null
          ? Api.getAuthHeaders(token)
          : {'Content-Type': 'application/json'};

      developer.log(
        '🔍 [DEBUG] Token provided: ${token != null ? 'Yes' : 'No'}',
        name: 'DirectPurchaseService',
      );
      developer.log(
        '🔍 [DEBUG] Request Headers: $headers',
        name: 'DirectPurchaseService',
      );

      final response = await http
          .post(uri, headers: headers)
          .timeout(const Duration(seconds: 30));

      developer.log(
        '🔍 [DEBUG] Response Status Code: ${response.statusCode}',
        name: 'DirectPurchaseService',
      );
      developer.log(
        '🔍 [DEBUG] Response Headers: ${response.headers}',
        name: 'DirectPurchaseService',
      );
      developer.log(
        '🔍 [DEBUG] Response Body: ${response.body}',
        name: 'DirectPurchaseService',
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        developer.log(
          '✅ [DEBUG] Successfully approved by SCM',
          name: 'DirectPurchaseService',
        );
        return DirectPurchaseResponse.success(
          message: data['message'] ?? 'Approved by SCM successfully',
          data: DirectPurchase.fromJson(data['data']),
        );
      } else {
        final errorData = json.decode(response.body);
        developer.log(
          '❌ [DEBUG] Failed to approve by SCM. Status: ${response.statusCode}',
          name: 'DirectPurchaseService',
        );
        return DirectPurchaseResponse.error(
          errorData['message'] ?? 'Failed to approve by SCM',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      developer.log(
        '💥 [DEBUG] Exception in approveSCM: $e',
        name: 'DirectPurchaseService',
      );
      return DirectPurchaseResponse.error('Error: ${e.toString()}');
    }
  }

  // Approve by Accounting
  static Future<DirectPurchaseResponse> approveACC(
    String id, {
    String? token,
  }) async {
    try {
      developer.log(
        '🔍 [DEBUG] Starting approveACC API call for ID: $id',
        name: 'DirectPurchaseService',
      );
      developer.log(
        '🔍 [DEBUG] API Base URL: ${Api.baseUrl}',
        name: 'DirectPurchaseService',
      );

      final uri = Uri.parse('${Api.baseUrl}/direct-purchases/$id/approve-acc');
      developer.log(
        '🔍 [DEBUG] Request URL: $uri',
        name: 'DirectPurchaseService',
      );

      final headers = token != null
          ? Api.getAuthHeaders(token)
          : {'Content-Type': 'application/json'};

      developer.log(
        '🔍 [DEBUG] Token provided: ${token != null ? 'Yes' : 'No'}',
        name: 'DirectPurchaseService',
      );
      developer.log(
        '🔍 [DEBUG] Request Headers: $headers',
        name: 'DirectPurchaseService',
      );

      final response = await http
          .post(uri, headers: headers)
          .timeout(const Duration(seconds: 30));

      developer.log(
        '🔍 [DEBUG] Response Status Code: ${response.statusCode}',
        name: 'DirectPurchaseService',
      );
      developer.log(
        '🔍 [DEBUG] Response Headers: ${response.headers}',
        name: 'DirectPurchaseService',
      );
      developer.log(
        '🔍 [DEBUG] Response Body: ${response.body}',
        name: 'DirectPurchaseService',
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        developer.log(
          '✅ [DEBUG] Successfully approved by Accounting',
          name: 'DirectPurchaseService',
        );
        return DirectPurchaseResponse.success(
          message: data['message'] ?? 'Approved by Accounting successfully',
          data: DirectPurchase.fromJson(data['data']),
        );
      } else {
        final errorData = json.decode(response.body);
        developer.log(
          '❌ [DEBUG] Failed to approve by Accounting. Status: ${response.statusCode}',
          name: 'DirectPurchaseService',
        );
        return DirectPurchaseResponse.error(
          errorData['message'] ?? 'Failed to approve by Accounting',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      developer.log(
        '💥 [DEBUG] Exception in approveACC: $e',
        name: 'DirectPurchaseService',
      );
      return DirectPurchaseResponse.error('Error: ${e.toString()}');
    }
  }

  // Reject direct purchase
  static Future<DirectPurchaseResponse> rejectDirectPurchase(
    String id, {
    String? token,
  }) async {
    try {
      developer.log(
        '🔍 [DEBUG] Starting rejectDirectPurchase API call for ID: $id',
        name: 'DirectPurchaseService',
      );
      developer.log(
        '🔍 [DEBUG] API Base URL: ${Api.baseUrl}',
        name: 'DirectPurchaseService',
      );

      final uri = Uri.parse('${Api.baseUrl}/direct-purchases/$id/reject');
      developer.log(
        '🔍 [DEBUG] Request URL: $uri',
        name: 'DirectPurchaseService',
      );

      final headers = token != null
          ? Api.getAuthHeaders(token)
          : {'Content-Type': 'application/json'};

      developer.log(
        '🔍 [DEBUG] Token provided: ${token != null ? 'Yes' : 'No'}',
        name: 'DirectPurchaseService',
      );
      developer.log(
        '🔍 [DEBUG] Request Headers: $headers',
        name: 'DirectPurchaseService',
      );

      final response = await http
          .post(uri, headers: headers)
          .timeout(const Duration(seconds: 30));

      developer.log(
        '🔍 [DEBUG] Response Status Code: ${response.statusCode}',
        name: 'DirectPurchaseService',
      );
      developer.log(
        '🔍 [DEBUG] Response Headers: ${response.headers}',
        name: 'DirectPurchaseService',
      );
      developer.log(
        '🔍 [DEBUG] Response Body: ${response.body}',
        name: 'DirectPurchaseService',
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        developer.log(
          '✅ [DEBUG] Successfully rejected direct purchase',
          name: 'DirectPurchaseService',
        );
        return DirectPurchaseResponse.success(
          message: data['message'] ?? 'Direct purchase rejected successfully',
          data: DirectPurchase.fromJson(data['data']),
        );
      } else {
        final errorData = json.decode(response.body);
        developer.log(
          '❌ [DEBUG] Failed to reject direct purchase. Status: ${response.statusCode}',
          name: 'DirectPurchaseService',
        );
        return DirectPurchaseResponse.error(
          errorData['message'] ?? 'Failed to reject direct purchase',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      developer.log(
        '💥 [DEBUG] Exception in rejectDirectPurchase: $e',
        name: 'DirectPurchaseService',
      );
      return DirectPurchaseResponse.error('Error: ${e.toString()}');
    }
  }

  // Helper method untuk validasi data sebelum submit
  static Map<String, dynamic> validateDirectPurchaseData({
    required String purchaseStoreName,
    required String expenseId,
    required List<DirectPurchaseDetailRequest> details,
  }) {
    if (purchaseStoreName.trim().isEmpty) {
      return {
        'success': false,
        'message': 'Nama toko pembelian tidak boleh kosong',
      };
    }

    if (expenseId.trim().isEmpty) {
      return {'success': false, 'message': 'Jenis pengeluaran harus dipilih'};
    }

    if (details.isEmpty) {
      return {'success': false, 'message': 'Minimal harus ada satu item'};
    }

    for (int i = 0; i < details.length; i++) {
      final detail = details[i];
      if (detail.itemId.trim().isEmpty) {
        return {'success': false, 'message': 'Item ke-${i + 1} harus dipilih'};
      }
      if (detail.quantity <= 0) {
        return {
          'success': false,
          'message': 'Jumlah item ke-${i + 1} harus lebih dari 0',
        };
      }
      if (detail.itemPrice <= 0) {
        return {
          'success': false,
          'message': 'Harga item ke-${i + 1} harus lebih dari 0',
        };
      }
    }

    return {'success': true};
  }

  // Helper method untuk membuat request object
  static DirectPurchaseRequest createRequest({
    required String purchaseStoreName,
    required String expenseId,
    required List<DirectPurchaseDetailRequest> details,
    String? notes,
  }) {
    return DirectPurchaseRequest(
      purchaseStoreName: purchaseStoreName,
      expenseId: expenseId,
      details: details,
      notes: notes,
    );
  }
}
