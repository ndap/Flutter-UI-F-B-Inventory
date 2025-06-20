import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:file_picker/file_picker.dart';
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
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        
        if (responseData['success'] == true && responseData['data'] != null) {
          final List<dynamic> purchasesJson = responseData['data'];
          return purchasesJson.map((json) => DirectPurchase.fromJson(json)).toList();
        } else {
          throw Exception(responseData['message'] ?? 'Failed to load direct purchases');
        }
      } else {
        throw Exception('Failed to load direct purchases. Status code: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching direct purchases: $e');
    }
  }
}