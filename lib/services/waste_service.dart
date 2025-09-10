import 'dart:convert';
import 'package:http/http.dart' as http;
import '../api.dart';
import 'authService/auth_service.dart'; // tambahkan ini
import '../models/waste.dart';

class WasteService {
  // Ambil token dengan cara yang sama seperti DirectPurchaseService
  static Future<String?> getToken() async {
    return await AuthService.getValidToken();
  }

  // GET: baseurl/wastes/
  static Future<List<Waste>> getWasteList({Map<String, String>? params}) async {
    final token = await getToken();
    if (token == null) throw Exception('Token not found');
    final uri = Uri.parse('${Api.baseUrl}/wastes/').replace(queryParameters: params);
    final headers = {
      ...Api.getJsonHeaders(),
      ...Api.getAuthHeaders(token),
    };
    final response = await http.get(uri, headers: headers);

    if (response.statusCode == 200) {
      final jsonData = json.decode(response.body);
      final List data = jsonData['data'] ?? [];
      return data.map((wasteJson) => Waste.fromJson(wasteJson)).toList();
    } else {
      try {
        final errorJson = json.decode(response.body);
        throw Exception(errorJson['message'] ?? response.body);
      } catch (e) {
        throw Exception(response.body);
      }
    }
  }

  // POST: baseurl/waste/
  static Future<Waste> createWaste(Map<String, dynamic> payload) async {
    final token = await getToken();
    if (token == null) throw Exception('Token not found');
    final uri = Uri.parse('${Api.baseUrl}/waste/add');
    final headers = {
      ...Api.getJsonHeaders(),
      ...Api.getAuthHeaders(token),
    };
    final response = await http.post(
      uri,
      headers: headers,
      body: json.encode(payload),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final jsonData = json.decode(response.body);
      final wasteJson = jsonData['data'] ?? jsonData;
      return Waste.fromJson(wasteJson);
    } else {
      throw Exception('Failed to create waste: ${response.body}');
    }
  }

  // GET: baseurl/wastes/{wasteid}/
  static Future<Waste?> getWasteDetail(String wasteId) async {
    final token = await getToken();
    if (token == null) throw Exception('Token not found');
    final uri = Uri.parse('${Api.baseUrl}/wastes/$wasteId/');
    final headers = {
      ...Api.getJsonHeaders(),
      ...Api.getAuthHeaders(token),
    };
    final response = await http.get(uri, headers: headers);

    if (response.statusCode == 200) {
      final jsonData = json.decode(response.body);
      final wasteJson = jsonData['data'] ?? jsonData;
      return Waste.fromJson(wasteJson);
    } else {
      return null;
    }
  }

  // PUT: baseurl/wastes/{wasteid}/
  static Future<Waste> updateWaste(String wasteId, Map<String, dynamic> payload) async {
    final token = await getToken();
    if (token == null) throw Exception('Token not found');
    final uri = Uri.parse('${Api.baseUrl}/wastes/$wasteId/');
    final headers = {
      ...Api.getJsonHeaders(),
      ...Api.getAuthHeaders(token),
    };
    final response = await http.put(
      uri,
      headers: headers,
      body: json.encode(payload),
    );

    if (response.statusCode == 200) {
      final jsonData = json.decode(response.body);
      final wasteJson = jsonData['data'] ?? jsonData;
      return Waste.fromJson(wasteJson);
    } else {
      throw Exception('Failed to update waste: ${response.body}');
    }
  }

  // Approve by Area Manager
  static Future<Map<String, dynamic>> approveAreaManager(String wasteId) async {
    final token = await getToken();
    if (token == null) throw Exception('Token not found');
    final uri = Uri.parse('${Api.baseUrl}/wastes/$wasteId/approve-am');
    final headers = {
      ...Api.getJsonHeaders(),
      ...Api.getAuthHeaders(token),
    };
    final response = await http.post(uri, headers: headers);

    final jsonData = json.decode(response.body);
    if (response.statusCode == 200) {
      return {
        'success': true,
        'data': jsonData['data'],
        'message': jsonData['message'],
      };
    } else {
      return {
        'success': false,
        'message': jsonData['message'] ?? 'Failed to approve by Area Manager',
      };
    }
  }

  // Approve by Accounting
  static Future<Map<String, dynamic>> approveAccounting(String wasteId) async {
    final token = await getToken();
    if (token == null) throw Exception('Token not found');
    final uri = Uri.parse('${Api.baseUrl}/wastes/$wasteId/approve-acc');
    final headers = {
      ...Api.getJsonHeaders(),
      ...Api.getAuthHeaders(token),
    };
    final response = await http.post(uri, headers: headers);

    final jsonData = json.decode(response.body);
    if (response.statusCode == 200) {
      return {
        'success': true,
        'data': jsonData['data'],
        'message': jsonData['message'],
      };
    } else {
      return {
        'success': false,
        'message': jsonData['message'] ?? 'Failed to approve by Accounting',
      };
    }
  }

  // Reject Waste
  static Future<Map<String, dynamic>> rejectWaste(String wasteId, String rejectedReason) async {
    final token = await getToken();
    if (token == null) throw Exception('Token not found');
    final uri = Uri.parse('${Api.baseUrl}/waste/$wasteId/reject');
    final headers = {
      ...Api.getJsonHeaders(),
      ...Api.getAuthHeaders(token),
    };
    final body = json.encode({'rejected_reason': rejectedReason});
    final response = await http.post(uri, headers: headers, body: body);

    final jsonData = json.decode(response.body);
    if (response.statusCode == 200) {
      return {
        'success': true,
        'data': jsonData['data'],
        'message': jsonData['message'],
      };
    } else {
      return {
        'success': false,
        'message': jsonData['message'] ?? 'Failed to reject waste',
      };
    }
  }

  static Future<Map<String, dynamic>> updateStatus({
    required String id,
    required String status,
    String? remarks,
  }) async {
    final token = await getToken();
    if (token == null) throw Exception('Token not found');
    late http.Response response;
    late Uri uri;
    final headers = {
      ...Api.getJsonHeaders(),
      ...Api.getAuthHeaders(token),
    };

    if (status == 'approved') {
      uri = Uri.parse('${Api.baseUrl}/wastes/$id/approve-am');
      response = await http.post(uri, headers: headers);
    } else if (status == 'approved_accounting') {
      uri = Uri.parse('${Api.baseUrl}/wastes/$id/approve-acc');
      response = await http.post(uri, headers: headers);
    } else if (status == 'rejected') {
      uri = Uri.parse('${Api.baseUrl}/waste/$id/reject');
      response = await http.post(
        uri,
        headers: headers,
        body: json.encode({'rejected_reason': remarks ?? ''}),
      );
    } else {
      throw Exception('Status tidak dikenali');
    }

    final jsonData = json.decode(response.body);
    if (response.statusCode == 200) {
      return {
        'success': true,
        'data': jsonData['data'],
        'message': jsonData['message'],
      };
    } else {
      return {
        'success': false,
        'message': jsonData['message'] ?? 'Failed to update status',
      };
    }
  }
}
