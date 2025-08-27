import 'dart:convert';
import 'package:http/http.dart' as http;
import '../api.dart';
import '../models/area.dart';
import '../models/store_location.dart';

class AreaAndStoreLocationService {
  static const String _baseUrl = Api.baseUrl;

  // Helper method untuk membuat headers
  static Map<String, String> _createHeaders(String? token) {
    final headers = <String, String>{};
    if (token != null) {
      headers.addAll(Api.getAuthHeaders(token));
    }
    headers['Content-Type'] = 'application/json';
    headers['Accept'] = 'application/json';
    return headers;
  }

  // Helper method untuk mengecek apakah response adalah JSON yang valid
  static bool _isValidJson(String responseBody) {
    try {
      json.decode(responseBody);
      return true;
    } catch (e) {
      return false;
    }
  }

  // Helper method untuk handle response dengan error handling yang lebih baik
  static Map<String, dynamic> _parseResponse(
    String responseBody,
    String operation,
  ) {
    if (!_isValidJson(responseBody)) {
      // Cek apakah response adalah HTML error page
      if (responseBody.contains('<!DOCTYPE') ||
          responseBody.contains('<html')) {
        throw Exception(
          'Server returned HTML error page instead of JSON. Please check your API endpoint and authentication.',
        );
      }

      throw Exception(
        'Server returned invalid response format. Expected JSON but got: ${responseBody.length > 100 ? responseBody.substring(0, 100) + '...' : responseBody}',
      );
    }

    return json.decode(responseBody);
  }

  // ==================== AREA SERVICES ====================

  /// Mendapatkan semua area
  static Future<List<Area>> getAllAreas({String? token}) async {
    try {
      final headers = _createHeaders(token);

      final response = await http
          .get(Uri.parse('$_baseUrl/areas'), headers: headers)
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final responseData = _parseResponse(response.body, 'Get All Areas');
        final List<dynamic> data = responseData['data'] ?? [];
        return data.map((json) => Area.fromJson(json)).toList();
      } else {
        final error = _parseResponse(response.body, 'Get All Areas Error');
        throw Exception(
          'Failed to load areas: ${error['message'] ?? response.statusCode}',
        );
      }
    } catch (e) {
      if (e.toString().contains('FormatException')) {
        throw Exception(
          'Server returned invalid response format. Please check your connection and try again.',
        );
      }
      throw Exception('Error fetching areas: $e');
    }
  }

  /// Mendapatkan area berdasarkan ID
  static Future<Area> getAreaById(String areaId, {String? token}) async {
    try {
      final headers = _createHeaders(token);

      final response = await http.get(
        Uri.parse('$_baseUrl/areas/$areaId'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body)['data'];
        return Area.fromJson(data);
      } else {
        throw Exception('Failed to load area: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching area: $e');
    }
  }

  /// Menambah area baru
  static Future<Area> createArea({
    required String areaName,
    String? token,
  }) async {
    try {
      final headers = _createHeaders(token);
      final body = json.encode({'area_name': areaName, 'isActive': true});

      final response = await http
          .post(Uri.parse('$_baseUrl/areas/add'), headers: headers, body: body)
          .timeout(const Duration(seconds: 30));

      // Handle specific HTTP status codes
      if (response.statusCode == 401) {
        throw Exception('Authentication failed. Please login again.');
      }

      if (response.statusCode == 403) {
        throw Exception(
          'Access denied. You do not have permission to create areas.',
        );
      }

      if (response.statusCode == 404) {
        throw Exception(
          'API endpoint not found. Please check if Laravel server is running.',
        );
      }

      if (response.statusCode == 422) {
        // Validation error
        try {
          final errorData = json.decode(response.body);
          final errors = errorData['errors'] ?? {};
          final errorMessages = errors.values
              .map((e) => e is List ? e.join(', ') : e.toString())
              .join(', ');
          throw Exception('Validation error: $errorMessages');
        } catch (e) {
          throw Exception('Validation error occurred');
        }
      }

      if (response.statusCode == 201 || response.statusCode == 200) {
        final responseData = _parseResponse(response.body, 'Create Area');
        final data = responseData['data'];
        return Area.fromJson(data);
      } else {
        final error = _parseResponse(response.body, 'Create Area Error');
        throw Exception(
          'Failed to create area: ${error['message'] ?? response.statusCode}',
        );
      }
    } catch (e) {
      if (e.toString().contains('FormatException')) {
        throw Exception(
          'Server returned invalid response format. Please check your connection and try again.',
        );
      }
      throw Exception('Error creating area: $e');
    }
  }

  /// Update area
  static Future<Area> updateArea({
    required String areaId,
    required String areaName,
    String? token,
  }) async {
    try {
      final headers = _createHeaders(token);

      final body = json.encode({'area_name': areaName});

      final response = await http
          .put(
            Uri.parse('$_baseUrl/areas/$areaId/update'),
            headers: headers,
            body: body,
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final responseData = _parseResponse(response.body, 'Update Area');
        final data = responseData['data'];
        return Area.fromJson(data);
      } else {
        final error = _parseResponse(response.body, 'Update Area Error');
        throw Exception(
          'Failed to update area: ${error['message'] ?? response.statusCode}',
        );
      }
    } catch (e) {
      if (e.toString().contains('FormatException')) {
        throw Exception(
          'Server returned invalid response format. Please check your connection and try again.',
        );
      }
      throw Exception('Error updating area: $e');
    }
  }

  /// Deactivate area
  static Future<bool> deactivateArea(String areaId, {String? token}) async {
    try {
      final headers = _createHeaders(token);

      final response = await http.put(
        Uri.parse('$_baseUrl/areas/$areaId/deactivate'),
        headers: headers,
      );

      return response.statusCode == 200;
    } catch (e) {
      throw Exception('Error deactivating area: $e');
    }
  }

  /// Activate area
  static Future<bool> activateArea(String areaId, {String? token}) async {
    try {
      final headers = _createHeaders(token);

      final response = await http.put(
        Uri.parse('$_baseUrl/areas/$areaId/activate'),
        headers: headers,
      );

      return response.statusCode == 200;
    } catch (e) {
      throw Exception('Error activating area: $e');
    }
  }

  // ==================== STORE LOCATION SERVICES ====================

  /// Mendapatkan semua store location
  static Future<List<StoreLocation>> getAllStoreLocations({
    String? token,
  }) async {
    try {
      final headers = _createHeaders(token);

      final response = await http.get(
        Uri.parse('$_baseUrl/store-locations'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body)['data'] ?? [];
        return data.map((json) => StoreLocation.fromJson(json)).toList();
      } else {
        throw Exception(
          'Failed to load store locations: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Error fetching store locations: $e');
    }
  }

  /// Mendapatkan store location berdasarkan ID
  static Future<StoreLocation> getStoreLocationById(
    String storeLocationId, {
    String? token,
  }) async {
    try {
      final headers = _createHeaders(token);

      final response = await http.get(
        Uri.parse('$_baseUrl/store-locations/$storeLocationId'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body)['data'];
        return StoreLocation.fromJson(data);
      } else {
        throw Exception(
          'Failed to load store location: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Error fetching store location: $e');
    }
  }

  /// Menambah store location baru
  static Future<StoreLocation> createStoreLocation({
    required String storeName,
    String? storeAddress,
    String? areaId,
    String? token,
  }) async {
    try {
      final headers = _createHeaders(token);

      final body = json.encode({
        'store_name': storeName,
        'store_address': storeAddress,
        'area_id': areaId,
        'isActive': true,
      });

      final response = await http.post(
        Uri.parse('$_baseUrl/store-locations/add'),
        headers: headers,
        body: body,
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = json.decode(response.body)['data'];
        return StoreLocation.fromJson(data);
      } else {
        final error = json.decode(response.body);
        throw Exception(
          'Failed to create store location: ${error['message'] ?? response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Error creating store location: $e');
    }
  }

  /// Update store location
  static Future<StoreLocation> updateStoreLocation({
    required String storeLocationId,
    required String storeName,
    String? storeAddress,
    String? areaId,
    String? token,
  }) async {
    try {
      final headers = _createHeaders(token);

      final body = json.encode({
        'store_name': storeName,
        'store_address': storeAddress,
        'area_id': areaId,
      });

      final response = await http.put(
        Uri.parse('$_baseUrl/store-locations/$storeLocationId/update'),
        headers: headers,
        body: body,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body)['data'];
        return StoreLocation.fromJson(data);
      } else {
        final error = json.decode(response.body);
        throw Exception(
          'Failed to update store location: ${error['message'] ?? response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Error updating store location: $e');
    }
  }

  /// Deactivate store location
  static Future<bool> deactivateStoreLocation(
    String storeLocationId, {
    String? token,
  }) async {
    try {
      final headers = _createHeaders(token);

      final response = await http.put(
        Uri.parse('$_baseUrl/store-locations/$storeLocationId/deactivate'),
        headers: headers,
      );

      return response.statusCode == 200;
    } catch (e) {
      throw Exception('Error deactivating store location: $e');
    }
  }

  // ==================== UTILITY METHODS ====================

  /// Test authentication dengan endpoint yang memerlukan auth
  static Future<bool> testAuthentication({String? token}) async {
    try {
      final headers = _createHeaders(token);

      final response = await http
          .get(Uri.parse('$_baseUrl/user'), headers: headers)
          .timeout(const Duration(seconds: 10));

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  /// Test koneksi ke API
  static Future<bool> testApiConnection({String? token}) async {
    try {
      final headers = _createHeaders(token);

      final response = await http
          .get(Uri.parse('$_baseUrl/areas'), headers: headers)
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 401) {
        return false;
      }

      if (response.statusCode == 404) {
        return false;
      }

      return response.statusCode == 200 && _isValidJson(response.body);
    } catch (e) {
      return false;
    }
  }

  /// Mendapatkan store locations berdasarkan area ID
  static Future<List<StoreLocation>> getStoreLocationsByAreaId(
    String areaId, {
    String? token,
  }) async {
    try {
      final allStoreLocations = await getAllStoreLocations(token: token);
      return allStoreLocations
          .where((store) => store.areaId == areaId)
          .toList();
    } catch (e) {
      throw Exception('Error fetching store locations by area: $e');
    }
  }

  /// Mendapatkan area yang aktif saja
  static Future<List<Area>> getActiveAreas({String? token}) async {
    try {
      final allAreas = await getAllAreas(token: token);
      return allAreas.where((area) => area.isActive).toList();
    } catch (e) {
      throw Exception('Error fetching active areas: $e');
    }
  }

  /// Mendapatkan store locations yang aktif saja
  static Future<List<StoreLocation>> getActiveStoreLocations({
    String? token,
  }) async {
    try {
      final allStoreLocations = await getAllStoreLocations(token: token);
      return allStoreLocations.where((store) => store.isActive).toList();
    } catch (e) {
      throw Exception('Error fetching active store locations: $e');
    }
  }
}
