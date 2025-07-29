import 'dart:convert';
import 'package:http/http.dart' as http;
import '../api.dart';
import '../models/material_request.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MaterialRequestService {
  // Get all material requests
  static Future<List<MaterialRequest>> getMaterialRequests({
    String? status,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      String url = '${Api.baseUrl}/material-requests';
      if (status != null && status.isNotEmpty) {
        url += '?status=$status';
      }

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        final List<dynamic> data = responseData['data'];

        return data.map((item) => MaterialRequest.fromJson(item)).toList();
      } else {
        throw Exception('Failed to load material requests');
      }
    } catch (e) {
      throw Exception('Error fetching material requests: $e');
    }
  }

  // Get single material request by ID
  static Future<MaterialRequest> getMaterialRequest(int id) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      final response = await http.get(
        Uri.parse('${Api.baseUrl}/material-requests/$id'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        return MaterialRequest.fromJson(responseData['data']);
      } else {
        throw Exception('Failed to load material request');
      }
    } catch (e) {
      throw Exception('Error fetching material request: $e');
    }
  }

  // Create new material request
  static Future<MaterialRequest> createMaterialRequest(
    Map<String, dynamic> requestData,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      print('DEBUG: Token: $token');
      print('DEBUG: Request URL: ${Api.baseUrl}/material-requests');
      print('DEBUG: Request body: ${json.encode(requestData)}');

      final response = await http.post(
        Uri.parse('${Api.baseUrl}/material-requests'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode(requestData),
      );

      print('DEBUG: Response status: ${response.statusCode}');
      print('DEBUG: Response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        return MaterialRequest.fromJson(responseData['data']);
      } else {
        final Map<String, dynamic> errorData = json.decode(response.body);
        print('DEBUG: Error data: $errorData');
        throw Exception(
          'Failed to create material request: ${errorData['message'] ?? errorData['errors'] ?? 'Unknown error'}',
        );
      }
    } catch (e) {
      print('DEBUG: Exception caught: $e');
      throw Exception('Error creating material request: $e');
    }
  }

  // Create new material request as draft
  static Future<MaterialRequest> createMaterialRequestDraft(
    Map<String, dynamic> requestData,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      print('DEBUG: Token: $token');
      print('DEBUG: Request URL: ${Api.baseUrl}/material-requests/draft');
      print('DEBUG: Request body: ${json.encode(requestData)}');

      final response = await http.post(
        Uri.parse('${Api.baseUrl}/material-requests/draft'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode(requestData),
      );

      print('DEBUG: Response status: ${response.statusCode}');
      print('DEBUG: Response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        return MaterialRequest.fromJson(responseData['data']);
      } else {
        final Map<String, dynamic> errorData = json.decode(response.body);
        print('DEBUG: Error data: $errorData');
        throw Exception(
          'Failed to create material request draft: ${errorData['message'] ?? errorData['errors'] ?? 'Unknown error'}',
        );
      }
    } catch (e) {
      print('DEBUG: Exception caught: $e');
      throw Exception('Error creating material request draft: $e');
    }
  }

  // Update material request status
  static Future<MaterialRequest> updateMaterialRequestStatus({
    required int id,
    required String status,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      final response = await http.patch(
        Uri.parse('${Api.baseUrl}/material-requests/$id/status'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode({'status': status}),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        return MaterialRequest.fromJson(responseData['data']);
      } else {
        final Map<String, dynamic> errorData = json.decode(response.body);
        throw Exception(
          'Failed to update status: ${errorData['message'] ?? 'Unknown error'}',
        );
      }
    } catch (e) {
      throw Exception('Error updating status: $e');
    }
  }

  // Update material request (and change status to pending)
  static Future<MaterialRequest> updateMaterialRequest({
    required int id,
    required String dueDate,
    required String requestReason,
    required List<Map<String, dynamic>> items,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      print('DEBUG: Token: $token');
      print('DEBUG: Request URL: ${Api.baseUrl}/material-requests/$id');
      print(
        'DEBUG: Request body: ${json.encode({
          'due_date': dueDate,
          'request_reason': requestReason,
          'items': items,
          'status': 'pending', // Set status to pending when saving edit
        })}',
      );

      final response = await http.put(
        Uri.parse('${Api.baseUrl}/material-requests/$id'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'due_date': dueDate,
          'request_reason': requestReason,
          'items': items,
          'status': 'pending', // Set status to pending when saving edit
        }),
      );

      print('DEBUG: Response status: ${response.statusCode}');
      print('DEBUG: Response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        return MaterialRequest.fromJson(responseData['data']);
      } else {
        final Map<String, dynamic> errorData = json.decode(response.body);
        print('DEBUG: Error data: $errorData');
        throw Exception(
          'Failed to update material request: ${errorData['message'] ?? errorData['errors'] ?? 'Unknown error'}',
        );
      }
    } catch (e) {
      print('DEBUG: Exception caught: $e');
      throw Exception('Error updating material request: $e');
    }
  }

  // Delete material request
  static Future<bool> deleteMaterialRequest(int id) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      final response = await http.delete(
        Uri.parse('${Api.baseUrl}/material-requests/$id'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        final Map<String, dynamic> errorData = json.decode(response.body);
        throw Exception(
          'Failed to delete material request: ${errorData['message'] ?? 'Unknown error'}',
        );
      }
    } catch (e) {
      throw Exception('Error deleting material request: $e');
    }
  }

  // Revision material request (move from pending back to draft)
  static Future<Map<String, dynamic>> revision({
    required int id,
    required String remarks,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      print('DEBUG: Token: $token');
      print(
        'DEBUG: Request URL: ${Api.baseUrl}/material-requests/$id/revision',
      );
      print('DEBUG: Request body: ${json.encode({'remarks': remarks})}');

      final response = await http.post(
        Uri.parse('${Api.baseUrl}/material-requests/$id/revision'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode({'remarks': remarks}),
      );

      print('DEBUG: Response status: ${response.statusCode}');
      print('DEBUG: Response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        return {
          'success': true,
          'message':
              responseData['message'] ??
              'Material request moved to revision successfully',
          'data': responseData['data'],
        };
      } else {
        final Map<String, dynamic> errorData = json.decode(response.body);
        print('DEBUG: Error data: $errorData');
        return {
          'success': false,
          'message':
              errorData['message'] ??
              errorData['errors'] ??
              'Failed to move to revision',
        };
      }
    } catch (e) {
      print('DEBUG: Exception caught: $e');
      return {'success': false, 'message': 'Error processing revision: $e'};
    }
  }
}
