import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../config/api.dart';

class DropdownService {
  static const Duration _timeout = Duration(seconds: 15);

  static const Map<String, String> _defaultHeaders = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  static Map<String, dynamic> _createErrorResponse(String message) {
    return {'success': false, 'message': message};
  }

  static Map<String, dynamic> _createSuccessResponse(dynamic data) {
    return {'success': true, 'data': data};
  }

  static Future<Map<String, dynamic>> _fetchDropdownData(
    String endpoint,
  ) async {
    try {
      final response = await http
          .get(Uri.parse('${Api.baseUrl}$endpoint'), headers: _defaultHeaders)
          .timeout(_timeout);

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return _createSuccessResponse(responseData['data']);
      } else {
        return _createErrorResponse(
          responseData['message']?.toString() ??
              'Internet tidak stabil mohon coba lagi',
        );
      }
    } catch (e) {
      return _createErrorResponse('Internet tidak stabil mohon coba lagi');
    }
  }

  static Future<Map<String, dynamic>> getPositions() async {
    return await _fetchDropdownData('/positions/dropdown');
  }

  static Future<Map<String, dynamic>> getStoreLocations() async {
    return await _fetchDropdownData('/store-locations/dropdown');
  }

  static Future<Map<String, dynamic>> getAreas() async {
    return await _fetchDropdownData('/areas/dropdown');
  }
}
