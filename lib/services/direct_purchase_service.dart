import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import '../api.dart';
import '../models/direct_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DirectPurchaseService {
  // Add this method to fetch direct purchases
  static Future<List<DirectPurchase>> getDirectPurchases() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      final response = await http.get(
        Uri.parse('${Api.baseUrl}/direct-purchases'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        final List<dynamic> data = responseData['data'];

        return data.map((item) => DirectPurchase.fromJson(item)).toList();
      } else {
        throw Exception('Failed to load direct purchases');
      }
    } catch (e) {
      throw Exception('Error fetching direct purchases: $e');
    }
  }

  static Future<bool> addDirectPurchase({
    required String purchaseDate,
    required String supplier,
    required String expenseType,
    String? notes,
    required List<Map<String, dynamic>> items,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      var request = http.MultipartRequest(
        'POST',
        Uri.parse('${Api.baseUrl}/direct-purchases'),
      );

      request.headers.addAll({'Authorization': 'Bearer $token'});

      request.fields['purchase_date'] = purchaseDate;
      request.fields['supplier'] = supplier;
      request.fields['expense_type'] = expenseType;
      if (notes != null && notes.isNotEmpty) {
        request.fields['notes'] = notes;
      }

      for (int i = 0; i < items.length; i++) {
        request.fields['items[$i][item_name]'] = items[i]['itemName'];
        request.fields['items[$i][description]'] = items[i]['description'];
        request.fields['items[$i][quantity]'] = items[i]['quantity'];
        request.fields['items[$i][unit]'] =
            items[i]['unit'] ?? ''; // <-- pastikan ini ada!
        request.fields['items[$i][unit_price]'] = items[i]['unitPrice'];
        request.fields['items[$i][total]'] = items[i]['total'];

        // Tambahkan file per item jika ada
        final file = items[i]['file'];
        if (file != null) {
          if (kIsWeb) {
            if (file.bytes != null) {
              request.files.add(
                http.MultipartFile.fromBytes(
                  'items[$i][purchase_proof]',
                  file.bytes!,
                  filename: file.name,
                ),
              );
            }
          } else {
            if (file.path != null) {
              request.files.add(
                await http.MultipartFile.fromPath(
                  'items[$i][purchase_proof]',
                  file.path!,
                  filename: file.name,
                ),
              );
            }
          }
        }
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 201 || response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        // Jika backend tidak ada field 'success', ganti jadi:
        return responseData.containsKey('data');
      } else {
        throw Exception(
          'Failed to add direct purchase. Status code: ${response.statusCode}, Response: ${response.body}',
        );
      }
    } catch (e) {
      throw Exception('Error adding direct purchase: $e');
    }
  }

  static Future<bool> addDirectPurchaseAsDraft({
    required String purchaseDate,
    required String supplier,
    required String expenseType,
    String? notes,
    required List<Map<String, dynamic>> items,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      var request = http.MultipartRequest(
        'POST',
        Uri.parse('${Api.baseUrl}/direct-purchases'),
      );

      request.headers.addAll({'Authorization': 'Bearer $token'});

      request.fields['purchase_date'] = purchaseDate;
      request.fields['supplier'] = supplier;
      request.fields['expense_type'] = expenseType;
      request.fields['status'] = 'draft'; // Set status as draft
      if (notes != null && notes.isNotEmpty) {
        request.fields['notes'] = notes;
      }

      for (int i = 0; i < items.length; i++) {
        request.fields['items[$i][item_name]'] = items[i]['itemName'];
        request.fields['items[$i][description]'] = items[i]['description'];
        request.fields['items[$i][quantity]'] = items[i]['quantity'];
        request.fields['items[$i][unit]'] = items[i]['unit'] ?? '';
        request.fields['items[$i][unit_price]'] = items[i]['unitPrice'];
        request.fields['items[$i][total]'] = items[i]['total'];

        // Tambahkan file per item jika ada
        final file = items[i]['file'];
        if (file != null) {
          if (kIsWeb) {
            if (file.bytes != null) {
              request.files.add(
                http.MultipartFile.fromBytes(
                  'items[$i][purchase_proof]',
                  file.bytes!,
                  filename: file.name,
                ),
              );
            }
          } else {
            if (file.path != null) {
              request.files.add(
                await http.MultipartFile.fromPath(
                  'items[$i][purchase_proof]',
                  file.path!,
                  filename: file.name,
                ),
              );
            }
          }
        }
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 201 || response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        return responseData.containsKey('data');
      } else {
        throw Exception(
          'Failed to add direct purchase as draft. Status code: ${response.statusCode}, Response: ${response.body}',
        );
      }
    } catch (e) {
      throw Exception('Error adding direct purchase as draft: $e');
    }
  }

  static Future<DirectPurchase?> getDirectPurchaseDetail(int id) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      final response = await http.get(
        Uri.parse('${Api.baseUrl}/direct-purchases/$id'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        final data = responseData['data'];
        return DirectPurchase.fromJson(data);
      } else {
        throw Exception('Failed to load direct purchase detail');
      }
    } catch (e) {
      throw Exception('Error fetching direct purchase detail: $e');
    }
  }

  static Future<Map<String, dynamic>> updateStatus({
    required int id,
    required String status,
    String? remarks,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      final response = await http.post(
        Uri.parse('${Api.baseUrl}/direct-purchases/$id/status'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'status': status,
          if (remarks != null) 'remarks': remarks,
        }),
      );

      final Map<String, dynamic> responseData = json.decode(response.body);
      return responseData;
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<bool> deleteDirectPurchase(int id) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      final response = await http.delete(
        Uri.parse('${Api.baseUrl}/direct-purchases/$id'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        return true;
      } else {
        return false;
      }
    } catch (e) {
      return false;
    }
  }

  static Future<Map<String, dynamic>> revision({
    required int id,
    required String remarks,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      final response = await http.post(
        Uri.parse('${Api.baseUrl}/direct-purchases/$id/revision'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'remarks': remarks}),
      );

      final Map<String, dynamic> responseData = json.decode(response.body);
      return responseData;
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> updateDirectPurchase({
    required int id,
    required String purchaseDate,
    required String supplier,
    required String expenseType,
    String? notes,
    required List<Map<String, dynamic>> items,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      var request = http.MultipartRequest(
        'POST',
        Uri.parse('${Api.baseUrl}/direct-purchases/$id?_method=PUT'),
      );

      request.headers.addAll({'Authorization': 'Bearer $token'});

      request.fields['purchase_date'] = purchaseDate;
      request.fields['supplier'] = supplier;
      request.fields['expense_type'] = expenseType;
      if (notes != null && notes.isNotEmpty) {
        request.fields['notes'] = notes;
      }

      for (int i = 0; i < items.length; i++) {
        final item = items[i];
        if (item['id'] != null) {
          request.fields['items[$i][id]'] = item['id'].toString();
        }
        request.fields['items[$i][item_name]'] = item['item_name'];
        request.fields['items[$i][description]'] = item['description'];
        request.fields['items[$i][quantity]'] = item['quantity'];
        request.fields['items[$i][unit]'] =
            item['unit'] ?? ''; // <-- pastikan ini ada!
        request.fields['items[$i][unit_price]'] = item['unit_price'];
        request.fields['items[$i][total]'] = item['total'];
        final file = item['file'];
        if (file != null) {
          if (kIsWeb) {
            if (file.bytes != null) {
              request.files.add(
                http.MultipartFile.fromBytes(
                  'items[$i][purchase_proof]',
                  file.bytes!,
                  filename: file.name,
                ),
              );
            }
          } else {
            if (file.path != null) {
              request.files.add(
                await http.MultipartFile.fromPath(
                  'items[$i][purchase_proof]',
                  file.path!,
                  filename: file.name,
                ),
              );
            }
          }
        }
      }

      // Status akan diubah ke pending oleh backend setelah update
      request.fields['status'] = 'pending';

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      final Map<String, dynamic> responseData = json.decode(response.body);
      return responseData;
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> forceDelete(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final response = await http.delete(
      Uri.parse('${Api.baseUrl}/direct-purchases/$id/force'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );
    return json.decode(response.body);
  }
}
