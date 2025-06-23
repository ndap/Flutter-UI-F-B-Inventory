import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class Api {
  static const String baseUrl = 'http://192.168.1.10:8000/api'; // Update with your actual API URL

  // Singleton pattern
  Api._privateConstructor();
  static final Api _instance = Api._privateConstructor();
  static Api get instance => _instance;

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  Future<Map<String, String>> _getHeaders() async {
    final token = await _getToken();
    return {
      'Content-Type': 'application/json; charset=UTF-8',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  dynamic _handleResponse(http.Response response) {
    if (kDebugMode) {
      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load data: ${response.statusCode}');
    }
  }

  Future<dynamic> get(String endpoint) async {
    final url = Uri.parse('$baseUrl/$endpoint');
    if (kDebugMode) {
      print('GET: $url');
    }
    final response = await http.get(url, headers: await _getHeaders());
    return _handleResponse(response);
  }

  Future<dynamic> post(String endpoint, {required Map<String, dynamic> body}) async {
    final url = Uri.parse('$baseUrl/$endpoint');
    if (kDebugMode) {
      print('POST: $url');
      print('Body: ${jsonEncode(body)}');
    }
    final response = await http.post(
      url,
      headers: await _getHeaders(),
      body: jsonEncode(body),
    );
    return _handleResponse(response);
  }

  Future<dynamic> put(String endpoint, {required Map<String, dynamic> body}) async {
    final url = Uri.parse('$baseUrl/$endpoint');
    if (kDebugMode) {
      print('PUT: $url');
      print('Body: ${jsonEncode(body)}');
    }
    final response = await http.put(
      url,
      headers: await _getHeaders(),
      body: jsonEncode(body),
    );
    return _handleResponse(response);
  }

  Future<dynamic> delete(String endpoint) async {
    final url = Uri.parse('$baseUrl/$endpoint');
    if (kDebugMode) {
      print('DELETE: $url');
    }
    final response = await http.delete(url, headers: await _getHeaders());
    return _handleResponse(response);
  }

  Future<dynamic> postWithFile(
    String endpoint,
    {required Map<String, String> body,
    required File file,
    required String fieldName}) async {

    final url = Uri.parse('$baseUrl/$endpoint');
    if (kDebugMode) {
      print('POST with File: $url');
      print('Body: $body');
    }
    var request = http.MultipartRequest('POST', url);
    request.headers.addAll(await _getHeaders());
    request.fields.addAll(body);
    request.files.add(await http.MultipartFile.fromPath(fieldName, file.path));

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    return _handleResponse(response);
  }
}