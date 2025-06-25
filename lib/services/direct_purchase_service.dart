import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:file_picker/file_picker.dart';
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
      
      // Create multipart request
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('${Api.baseUrl}/direct-purchases'),
      );
      
      // Add headers
      request.headers.addAll({
        'Authorization': 'Bearer $token',
      });
      
      // Add text fields
      request.fields['purchase_date'] = purchaseDate;
      request.fields['supplier'] = supplier;
      request.fields['expense_type'] = expenseType;
      if (notes != null && notes.isNotEmpty) {
        request.fields['notes'] = notes;
      }
      
      // Add items with the required format
      for (int i = 0; i < items.length; i++) {
        request.fields['items[$i][item_name]'] = items[i]['itemName'];
        request.fields['items[$i][description]'] = items[i]['description'];
        request.fields['items[$i][quantity]'] = items[i]['quantity'];
        request.fields['items[$i][unit_price]'] = items[i]['unitPrice'];
        request.fields['items[$i][total]'] = items[i]['total'];
        
        // Add file if available
        if (items[i]['file'] != null) {
          final file = items[i]['file'] as PlatformFile;
          
          if (kIsWeb) {
            // Web platform
            if (file.bytes != null) {
              final multipartFile = http.MultipartFile.fromBytes(
                'items[$i][purchase_proof]',
                file.bytes!,
                filename: file.name,
              );
              request.files.add(multipartFile);
            }
          } else {
            // Mobile platform
            if (file.path != null) {
              final multipartFile = await http.MultipartFile.fromPath(
                'items[$i][purchase_proof]',
                file.path!,
                filename: file.name,
              );
              request.files.add(multipartFile);
            }
          }
        }
      }
      
      // Send the request
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      
      if (response.statusCode == 201 || response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        return responseData['success'] == true;
      } else {
        throw Exception('Failed to add direct purchase. Status code: ${response.statusCode}, Response: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error adding direct purchase: $e');
    }
  }
}