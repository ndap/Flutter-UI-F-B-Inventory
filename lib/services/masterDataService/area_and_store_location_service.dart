import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../config/api.dart';
import '../../models/area.dart';
import '../../models/store_location.dart';

class AreaAndStoreLocationService {
  static const String _baseUrl = Api.baseUrl;
  static const Duration _timeout = Duration(seconds: 30);

  static Map<String, String> _getHeaders(String? token) {
    if (token != null) {
      return {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      };
    }
    return {'Content-Type': 'application/json', 'Accept': 'application/json'};
  }

  static Map<String, dynamic> _parseResponse(String responseBody) {
    try {
      return json.decode(responseBody);
    } catch (e) {
      throw Exception('Internet tidak stabil mohon coba lagi');
    }
  }

  static void _handleHttpError(int statusCode, String responseBody) {
    switch (statusCode) {
      case 401:
        throw Exception('Authentication failed. Please login again.');
      case 403:
        throw Exception('Access denied. You do not have permission.');
      case 404:
        throw Exception('API endpoint not found.');
      case 422:
        try {
          final errorData = json.decode(responseBody);
          final errors = errorData['errors'] ?? {};
          final errorMessages = errors.values
              .map((e) => e is List ? e.join(', ') : e.toString())
              .join(', ');
          throw Exception('Validation error: $errorMessages');
        } catch (e) {
          throw Exception('Validation error occurred');
        }
      default:
        throw Exception('Internet tidak stabil mohon coba lagi');
    }
  }

  static Future<List<Area>> getAllAreas({String? token}) async {
    try {
      final response = await http
          .get(Uri.parse('$_baseUrl/areas'), headers: _getHeaders(token))
          .timeout(_timeout);

      if (response.statusCode == 200) {
        final responseData = _parseResponse(response.body);
        final List<dynamic> data = responseData['data'] ?? [];
        return data.map((json) => Area.fromJson(json)).toList();
      } else {
        _handleHttpError(response.statusCode, response.body);
        return [];
      }
    } catch (e) {
      throw Exception('Internet tidak stabil mohon coba lagi');
    }
  }

  static Future<Area> getAreaById(String areaId, {String? token}) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/areas/$areaId'),
        headers: _getHeaders(token),
      );

      if (response.statusCode == 200) {
        final data = _parseResponse(response.body)['data'];
        return Area.fromJson(data);
      } else {
        _handleHttpError(response.statusCode, response.body);
        throw Exception('Area not found');
      }
    } catch (e) {
      throw Exception('Internet tidak stabil mohon coba lagi');
    }
  }

  static Future<Area> createArea({
    required String areaName,
    String? token,
  }) async {
    try {
      final body = json.encode({'area_name': areaName, 'isActive': true});

      final response = await http
          .post(
            Uri.parse('$_baseUrl/areas/add'),
            headers: _getHeaders(token),
            body: body,
          )
          .timeout(_timeout);

      if (response.statusCode == 201 || response.statusCode == 200) {
        final responseData = _parseResponse(response.body);
        final data = responseData['data'];
        return Area.fromJson(data);
      } else {
        _handleHttpError(response.statusCode, response.body);
        throw Exception('Failed to create area');
      }
    } catch (e) {
      throw Exception('Internet tidak stabil mohon coba lagi');
    }
  }

  static Future<Area> updateArea({
    required String areaId,
    required String areaName,
    String? token,
  }) async {
    try {
      final body = json.encode({'area_name': areaName});

      final response = await http
          .put(
            Uri.parse('$_baseUrl/areas/$areaId/update'),
            headers: _getHeaders(token),
            body: body,
          )
          .timeout(_timeout);

      if (response.statusCode == 200) {
        final responseData = _parseResponse(response.body);
        final data = responseData['data'];
        return Area.fromJson(data);
      } else {
        _handleHttpError(response.statusCode, response.body);
        throw Exception('Failed to update area');
      }
    } catch (e) {
      throw Exception('Internet tidak stabil mohon coba lagi');
    }
  }

  static Future<bool> deactivateArea(String areaId, {String? token}) async {
    try {
      final response = await http.put(
        Uri.parse('$_baseUrl/areas/$areaId/deactivate'),
        headers: _getHeaders(token),
      );

      return response.statusCode == 200;
    } catch (e) {
      throw Exception('Internet tidak stabil mohon coba lagi');
    }
  }

  static Future<bool> activateArea(String areaId, {String? token}) async {
    try {
      final response = await http.put(
        Uri.parse('$_baseUrl/areas/$areaId/activate'),
        headers: _getHeaders(token),
      );

      return response.statusCode == 200;
    } catch (e) {
      throw Exception('Internet tidak stabil mohon coba lagi');
    }
  }

  static Future<List<StoreLocation>> getAllStoreLocations({
    String? token,
  }) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/store-locations'),
        headers: _getHeaders(token),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = _parseResponse(response.body)['data'] ?? [];
        return data.map((json) => StoreLocation.fromJson(json)).toList();
      } else {
        _handleHttpError(response.statusCode, response.body);
        return [];
      }
    } catch (e) {
      throw Exception('Internet tidak stabil mohon coba lagi');
    }
  }

  static Future<StoreLocation> getStoreLocationById(
    String storeLocationId, {
    String? token,
  }) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/store-locations/$storeLocationId'),
        headers: _getHeaders(token),
      );

      if (response.statusCode == 200) {
        final data = _parseResponse(response.body)['data'];
        return StoreLocation.fromJson(data);
      } else {
        _handleHttpError(response.statusCode, response.body);
        throw Exception('Store location not found');
      }
    } catch (e) {
      throw Exception('Internet tidak stabil mohon coba lagi');
    }
  }

  static Future<StoreLocation> createStoreLocation({
    required String storeName,
    String? storeAddress,
    String? areaId,
    String? token,
  }) async {
    try {
      final body = json.encode({
        'store_name': storeName,
        'store_address': storeAddress,
        'area_id': areaId,
        'isActive': true,
      });

      final response = await http.post(
        Uri.parse('$_baseUrl/store-locations/add'),
        headers: _getHeaders(token),
        body: body,
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = _parseResponse(response.body)['data'];
        return StoreLocation.fromJson(data);
      } else {
        _handleHttpError(response.statusCode, response.body);
        throw Exception('Failed to create store location');
      }
    } catch (e) {
      throw Exception('Internet tidak stabil mohon coba lagi');
    }
  }

  static Future<StoreLocation> updateStoreLocation({
    required String storeLocationId,
    required String storeName,
    String? storeAddress,
    String? areaId,
    String? token,
  }) async {
    try {
      final body = json.encode({
        'store_name': storeName,
        'store_address': storeAddress,
        'area_id': areaId,
      });

      final response = await http.put(
        Uri.parse('$_baseUrl/store-locations/$storeLocationId/update'),
        headers: _getHeaders(token),
        body: body,
      );

      if (response.statusCode == 200) {
        final data = _parseResponse(response.body)['data'];
        return StoreLocation.fromJson(data);
      } else {
        _handleHttpError(response.statusCode, response.body);
        throw Exception('Failed to update store location');
      }
    } catch (e) {
      throw Exception('Internet tidak stabil mohon coba lagi');
    }
  }

  static Future<bool> deactivateStoreLocation(
    String storeLocationId, {
    String? token,
  }) async {
    try {
      final response = await http.put(
        Uri.parse('$_baseUrl/store-locations/$storeLocationId/deactivate'),
        headers: _getHeaders(token),
      );

      return response.statusCode == 200;
    } catch (e) {
      throw Exception('Internet tidak stabil mohon coba lagi');
    }
  }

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
      throw Exception('Internet tidak stabil mohon coba lagi');
    }
  }

  static Future<List<Area>> getActiveAreas({String? token}) async {
    try {
      final allAreas = await getAllAreas(token: token);
      return allAreas.where((area) => area.isActive).toList();
    } catch (e) {
      throw Exception('Internet tidak stabil mohon coba lagi');
    }
  }

  static Future<List<StoreLocation>> getActiveStoreLocations({
    String? token,
  }) async {
    try {
      final allStoreLocations = await getAllStoreLocations(token: token);
      return allStoreLocations.where((store) => store.isActive).toList();
    } catch (e) {
      throw Exception('Internet tidak stabil mohon coba lagi');
    }
  }
}
