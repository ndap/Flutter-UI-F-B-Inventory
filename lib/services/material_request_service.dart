import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../api.dart';
import '../models/material_request.dart';
import 'auth_service.dart';

class MaterialRequestService {
  // Helper untuk mendapatkan token menggunakan AuthService
  static Future<String?> _getAuthToken() async {
    return await AuthService.getValidToken();
  }

  // Get all material requests
  static Future<List<MaterialRequest>> getMaterialRequests({
    String? status,
    String? search,
    String? startDate,
    String? endDate,
    String? sortBy,
    String? sortOrder,
    int? page,
    int? perPage,
  }) async {
    int retryCount = 0;
    const maxRetries = 2;
    
    while (retryCount <= maxRetries) {
      try {
        final token = await _getAuthToken();
        if (token == null) {
          print('DEBUG MaterialRequestService: No token available, attempt ${retryCount + 1}');
          if (retryCount == maxRetries) {
            throw Exception('Authentication token not found. Please login again.');
          }
          retryCount++;
          await Future.delayed(Duration(milliseconds: 500)); // Wait before retry
          continue;
        }

        String url = '${Api.baseUrl}/material-requests';
        List<String> queryParams = [];
        
        if (status != null && status.isNotEmpty) {
          queryParams.add('status=$status');
        }
        if (search != null && search.isNotEmpty) {
          queryParams.add('search=$search');
        }
        if (startDate != null && startDate.isNotEmpty) {
          queryParams.add('start_date=$startDate');
        }
        if (endDate != null && endDate.isNotEmpty) {
          queryParams.add('end_date=$endDate');
        }
        if (sortBy != null && sortBy.isNotEmpty) {
          queryParams.add('sort_by=$sortBy');
        }
        if (sortOrder != null && sortOrder.isNotEmpty) {
          queryParams.add('sort_order=$sortOrder');
        }
        if (page != null) {
          queryParams.add('page=$page');
        }
        if (perPage != null) {
          queryParams.add('per_page=$perPage');
        }
        
        if (queryParams.isNotEmpty) {
          url += '?' + queryParams.join('&');
        }

        print('DEBUG MaterialRequestService: Making API call to: $url');
        print('DEBUG MaterialRequestService: Using token: ${token.substring(0, 20)}...');

        final response = await http
            .get(
              Uri.parse(url), 
              headers: {
                ...Api.getAuthHeaders(token),
                'Accept': 'application/json',
              }
            )
            .timeout(const Duration(seconds: 30));

        print('DEBUG MaterialRequestService: Response status: ${response.statusCode}');
        print('DEBUG MaterialRequestService: Response body preview: ${response.body.substring(0, response.body.length > 200 ? 200 : response.body.length)}...');

        if (response.statusCode == 200) {
          final responseData = jsonDecode(response.body);
          if (responseData['data'] != null) {
            final List<dynamic> data = responseData['data'];
            print('DEBUG MaterialRequestService: Successfully loaded ${data.length} material requests');
            return data.map((item) => MaterialRequest.fromJson(item)).toList();
          } else {
            throw Exception(
              responseData['message'] ?? 'Failed to fetch material requests',
            );
          }
        } else if (response.statusCode == 401) {
          print('DEBUG MaterialRequestService: Token expired or invalid, clearing token');
          final prefs = await SharedPreferences.getInstance();
          await prefs.remove('auth_token');
          throw Exception('Authentication failed. Please login again.');
        } else {
          final responseData = jsonDecode(response.body);
          throw Exception(
            responseData['message'] ?? 'HTTP ${response.statusCode}',
          );
        }
      } catch (e) {
        print('DEBUG MaterialRequestService: Error on attempt ${retryCount + 1}: $e');
        if (retryCount == maxRetries) {
          if (e.toString().contains('SocketException') || e.toString().contains('TimeoutException')) {
            throw Exception('Network error. Please check your internet connection.');
          }
          rethrow;
        }
        retryCount++;
        await Future.delayed(Duration(milliseconds: 1000 * retryCount)); // Exponential backoff
      }
    }
    
    throw Exception('Failed to load material requests after $maxRetries attempts');
  }

  // Get single material request by ID
  static Future<MaterialRequest> getMaterialRequest(int id) async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await http
          .get(
            Uri.parse('${Api.baseUrl}/material-requests/$id'),
            headers: Api.getAuthHeaders(token),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        if (responseData['data'] != null) {
          return MaterialRequest.fromJson(responseData['data']);
        } else {
          throw Exception(
            responseData['message'] ?? 'Failed to fetch material request',
          );
        }
      } else {
        final responseData = jsonDecode(response.body);
        throw Exception(
          responseData['message'] ?? 'HTTP ${response.statusCode}',
        );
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
      final token = await _getAuthToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await http
          .post(
            Uri.parse('${Api.baseUrl}/material-requests/add'),
            headers: {
              ...Api.getAuthHeaders(token),
              'Content-Type': 'application/json',
            },
            body: jsonEncode(requestData),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = jsonDecode(response.body);
        if (responseData['data'] != null) {
          return MaterialRequest.fromJson(responseData['data']);
        } else {
          throw Exception(
            responseData['message'] ?? 'Failed to create material request',
          );
        }
      } else {
        final responseData = jsonDecode(response.body);
        throw Exception(
          responseData['message'] ?? 'HTTP ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Error creating material request: $e');
    }
  }

  // Create new material request as draft
  static Future<MaterialRequest> createMaterialRequestDraft(
    Map<String, dynamic> requestData,
  ) async {
    try {
      // Set status to draft
      requestData['status'] = 'draft';

      final token = await _getAuthToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await http
          .post(
            Uri.parse('${Api.baseUrl}/material-requests/add'),
            headers: {
              ...Api.getAuthHeaders(token),
              'Content-Type': 'application/json',
            },
            body: jsonEncode(requestData),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = jsonDecode(response.body);
        if (responseData['data'] != null) {
          return MaterialRequest.fromJson(responseData['data']);
        } else {
          throw Exception(
            responseData['message'] ??
                'Failed to create material request draft',
          );
        }
      } else {
        final responseData = jsonDecode(response.body);
        throw Exception(
          responseData['message'] ?? 'HTTP ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Error creating material request draft: $e');
    }
  }

  // Approve material request by area manager
  static Future<MaterialRequest> approveMaterialRequest(int id) async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await http
          .put(
            Uri.parse('${Api.baseUrl}/material-requests/$id/approve-area-manager'),
            headers: {
              ...Api.getAuthHeaders(token),
              'Content-Type': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        if (responseData['data'] != null) {
          return MaterialRequest.fromJson(responseData['data']);
        } else {
          throw Exception(
            responseData['message'] ?? 'Failed to approve material request',
          );
        }
      } else {
        final responseData = jsonDecode(response.body);
        throw Exception(
          responseData['message'] ?? 'HTTP ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Error approving material request: $e');
    }
  }

  // Reject material request
  static Future<MaterialRequest> rejectMaterialRequest({
    required int id,
    required String rejectedReason,
  }) async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final requestData = {
        'rejected_reason': rejectedReason,
      };

      final response = await http
          .put(
            Uri.parse('${Api.baseUrl}/material-requests/$id/reject'),
            headers: {
              ...Api.getAuthHeaders(token),
              'Content-Type': 'application/json',
            },
            body: jsonEncode(requestData),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        if (responseData['data'] != null) {
          return MaterialRequest.fromJson(responseData['data']);
        } else {
          throw Exception(
            responseData['message'] ?? 'Failed to reject material request',
          );
        }
      } else {
        final responseData = jsonDecode(response.body);
        throw Exception(
          responseData['message'] ?? 'HTTP ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Error rejecting material request: $e');
    }
  }

  // Update material request (and change status to pending)
  static Future<MaterialRequest> updateMaterialRequest({
    required int id,
    required String requestedDate,
    required String dueDate,
    required String reason,
    required List<Map<String, dynamic>> details,
  }) async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final requestData = {
        'requested_date': requestedDate,
        'due_date': dueDate,
        'reason': reason,
        'details': details,
      };

      final response = await http
          .put(
            Uri.parse('${Api.baseUrl}/material-requests/$id/update'),
            headers: {
              ...Api.getAuthHeaders(token),
              'Content-Type': 'application/json',
            },
            body: jsonEncode(requestData),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        if (responseData['data'] != null) {
          return MaterialRequest.fromJson(responseData['data']);
        } else {
          throw Exception(
            responseData['message'] ?? 'Failed to update material request',
          );
        }
      } else {
        final responseData = jsonDecode(response.body);
        throw Exception(
          responseData['message'] ?? 'HTTP ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Error updating material request: $e');
    }
  }

  // Delete material request
  static Future<bool> deleteMaterialRequest(int id) async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await http
          .delete(
            Uri.parse('${Api.baseUrl}/material-requests/$id/delete'),
            headers: Api.getAuthHeaders(token),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        return responseData['message'] != null;
      } else {
        final responseData = jsonDecode(response.body);
        throw Exception(
          responseData['message'] ?? 'HTTP ${response.statusCode}',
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
      final token = await _getAuthToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final requestData = {'remarks': remarks, 'status': 'draft'};

      final response = await http
          .put(
            Uri.parse('${Api.baseUrl}/material-requests/$id/update'),
            headers: {
              ...Api.getAuthHeaders(token),
              'Content-Type': 'application/json',
            },
            body: jsonEncode(requestData),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        if (responseData['data'] != null) {
          return {
            'success': true,
            'message': 'Material request moved to revision successfully',
            'data': responseData['data'],
          };
        } else {
          throw Exception(
            responseData['message'] ??
                'Failed to move material request to revision',
          );
        }
      } else {
        final responseData = jsonDecode(response.body);
        throw Exception(
          responseData['message'] ?? 'HTTP ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Error moving material request to revision: $e');
    }
  }

  // Get material request counts by status
  static Future<Map<String, int>> getMaterialRequestCounts() async {
    try {
      final allRequests = await getMaterialRequests();
      
      Map<String, int> counts = {
        'pending': 0,
        'approved': 0,
        'rejected': 0,
        'draft': 0,
        'all': allRequests.length,
      };
      
      for (var request in allRequests) {
        String status = request.status.toLowerCase();
        if (status.contains('pending')) {
          counts['pending'] = (counts['pending'] ?? 0) + 1;
        } else if (status.contains('approved')) {
          counts['approved'] = (counts['approved'] ?? 0) + 1;
        } else if (status.contains('rejected')) {
          counts['rejected'] = (counts['rejected'] ?? 0) + 1;
        } else if (status.contains('draft')) {
          counts['draft'] = (counts['draft'] ?? 0) + 1;
        }
      }
      
      return counts;
    } catch (e) {
      throw Exception('Error getting material request counts: $e');
    }
  }

  // Get material request summary data
  static Future<List<dynamic>> getMaterialRequestSummary() async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await http
          .get(
            Uri.parse('${Api.baseUrl}/material-request-sum'),
            headers: Api.getAuthHeaders(token),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        if (responseData['data'] != null) {
          return responseData['data'];
        } else {
          throw Exception(
            responseData['message'] ??
                'Failed to fetch material request summary',
          );
        }
      } else {
        final responseData = jsonDecode(response.body);
        throw Exception(
          responseData['message'] ?? 'HTTP ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Error fetching material request summary: $e');
    }
  }

  // Approve material request by procurement
  static Future<Map<String, dynamic>> approveByProcurement(int id) async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await http
          .put(
            Uri.parse('${Api.baseUrl}/material-request-sum/$id/approve-proc'),
            headers: {
              ...Api.getAuthHeaders(token),
              'Content-Type': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        if (responseData['data'] != null) {
          return {
            'success': true,
            'message': 'Material request approved by procurement successfully',
            'data': responseData['data'],
          };
        } else {
          throw Exception(
            responseData['message'] ?? 'Failed to approve material request',
          );
        }
      } else {
        final responseData = jsonDecode(response.body);
        throw Exception(
          responseData['message'] ?? 'HTTP ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Error approving material request: $e');
    }
  }

  // Reject material request by procurement
  static Future<Map<String, dynamic>> rejectByProcurement(
    int id,
    String reason,
  ) async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final requestData = {'rejection_reason': reason};

      final response = await http
          .put(
            Uri.parse('${Api.baseUrl}/material-request-sum/$id/reject-proc'),
            headers: {
              ...Api.getAuthHeaders(token),
              'Content-Type': 'application/json',
            },
            body: jsonEncode(requestData),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        if (responseData['data'] != null) {
          return {
            'success': true,
            'message': 'Material request rejected by procurement successfully',
            'data': responseData['data'],
          };
        } else {
          throw Exception(
            responseData['message'] ?? 'Failed to reject material request',
          );
        }
      } else {
        final responseData = jsonDecode(response.body);
        throw Exception(
          responseData['message'] ?? 'HTTP ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Error rejecting material request: $e');
    }
  }
}
