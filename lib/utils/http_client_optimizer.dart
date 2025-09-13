import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../config/api.dart';
import '../services/user/auth_service.dart';

class HttpClientOptimizer {
  static final Map<String, Completer<http.Response>> _pendingRequests = {};
  static final Map<String, DateTime> _requestTimestamps = {};

  static final List<Map<String, dynamic>> _performanceLog = [];
  static const int _maxLogEntries = 100;

  static const Duration _defaultTimeout = Duration(seconds: 15);
  static const Duration _quickTimeout = Duration(seconds: 8);
  static const Duration _longTimeout = Duration(seconds: 30);

  static Future<http.Response> makeRequest(
    String method,
    String endpoint, {
    Map<String, String>? headers,
    Object? body,
    Duration? timeout,
    bool requireAuth = true,
    bool enableDeduplication = true,
  }) async {
    final requestKey = _generateRequestKey(method, endpoint, body);
    final startTime = DateTime.now();

    try {
      if (enableDeduplication && _pendingRequests.containsKey(requestKey)) {
        return await _pendingRequests[requestKey]!.future;
      }

      final completer = Completer<http.Response>();
      if (enableDeduplication) {
        _pendingRequests[requestKey] = completer;
      }

      final requestHeaders = <String, String>{
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        ...?headers,
      };

      if (requireAuth) {
        final token = await AuthService.getTokenFast();
        if (token != null) {
          requestHeaders['Authorization'] = 'Bearer $token';
        }
      }

      final uri = Uri.parse('${Api.baseUrl}$endpoint');
      final requestTimeout = timeout ?? _getOptimalTimeout(method, endpoint);

      http.Response response;
      switch (method.toUpperCase()) {
        case 'GET':
          response = await http
              .get(uri, headers: requestHeaders)
              .timeout(requestTimeout);
          break;
        case 'POST':
          response = await http
              .post(uri, headers: requestHeaders, body: body)
              .timeout(requestTimeout);
          break;
        case 'PUT':
          response = await http
              .put(uri, headers: requestHeaders, body: body)
              .timeout(requestTimeout);
          break;
        case 'DELETE':
          response = await http
              .delete(uri, headers: requestHeaders)
              .timeout(requestTimeout);
          break;
        default:
          throw Exception('Unsupported HTTP method: $method');
      }

      if (response.statusCode == 401 && requireAuth) {
        final newToken = await AuthService.getValidToken();
        if (newToken != null) {
          requestHeaders['Authorization'] = 'Bearer $newToken';

          switch (method.toUpperCase()) {
            case 'GET':
              response = await http
                  .get(uri, headers: requestHeaders)
                  .timeout(requestTimeout);
              break;
            case 'POST':
              response = await http
                  .post(uri, headers: requestHeaders, body: body)
                  .timeout(requestTimeout);
              break;
            case 'PUT':
              response = await http
                  .put(uri, headers: requestHeaders, body: body)
                  .timeout(requestTimeout);
              break;
            case 'DELETE':
              response = await http
                  .delete(uri, headers: requestHeaders)
                  .timeout(requestTimeout);
              break;
          }
        }
      }

      final duration = DateTime.now().difference(startTime);
      _logPerformanceMetrics(method, endpoint, response.statusCode, duration);

      if (enableDeduplication) {
        completer.complete(response);
        _pendingRequests.remove(requestKey);
      }

      return response;
    } catch (e) {
      final duration = DateTime.now().difference(startTime);
      _logPerformanceMetrics(
        method,
        endpoint,
        -1,
        duration,
        error: e.toString(),
      );

      if (enableDeduplication && _pendingRequests.containsKey(requestKey)) {
        _pendingRequests[requestKey]!.completeError(e);
        _pendingRequests.remove(requestKey);
      }

      rethrow;
    }
  }

  static Duration _getOptimalTimeout(String method, String endpoint) {
    if (endpoint.contains('/login') ||
        endpoint.contains('/register') ||
        endpoint.contains('/refresh')) {
      return _longTimeout;
    }

    if (endpoint.contains('/validate') || endpoint.contains('/check')) {
      return _quickTimeout;
    }

    return _defaultTimeout;
  }

  static String _generateRequestKey(
    String method,
    String endpoint,
    Object? body,
  ) {
    final bodyHash = body != null ? jsonEncode(body).hashCode : 0;
    return '${method.toUpperCase()}_${endpoint}_$bodyHash';
  }

  static void _logPerformanceMetrics(
    String method,
    String endpoint,
    int statusCode,
    Duration duration, {
    String? error,
  }) {
    final metrics = {
      'method': method,
      'endpoint': endpoint,
      'status_code': statusCode,
      'duration_ms': duration.inMilliseconds,
      'timestamp': DateTime.now().toIso8601String(),
      if (error != null) 'error': error,
    };

    _performanceLog.add(metrics);

    if (_performanceLog.length > _maxLogEntries) {
      _performanceLog.removeAt(0);
    }

    if (duration.inMilliseconds > 5000) {
    }
  }

  static List<Map<String, dynamic>> getPerformanceMetrics() {
    return List.from(_performanceLog);
  }

  static double getAverageResponseTime(String endpoint) {
    final relevantLogs = _performanceLog
        .where((log) => log['endpoint'] == endpoint && log['error'] == null)
        .toList();

    if (relevantLogs.isEmpty) return 0.0;

    final totalTime = relevantLogs.fold<int>(
      0,
      (sum, log) => sum + (log['duration_ms'] as int),
    );
    return totalTime / relevantLogs.length;
  }

  static void clearPerformanceLog() {
    _performanceLog.clear();
  }

  static void clearPendingRequests() {
    _pendingRequests.clear();
    _requestTimestamps.clear();
  }

  static Map<String, dynamic> getRequestStatistics() {
    final totalRequests = _performanceLog.length;
    final successfulRequests = _performanceLog
        .where((log) => log['status_code'] >= 200 && log['status_code'] < 300)
        .length;

    final failedRequests = _performanceLog
        .where((log) => log['status_code'] >= 400 || log['error'] != null)
        .length;

    final averageResponseTime = totalRequests > 0
        ? _performanceLog.fold<int>(
                0,
                (sum, log) => sum + (log['duration_ms'] as int),
              ) /
              totalRequests
        : 0.0;

    return {
      'total_requests': totalRequests,
      'successful_requests': successfulRequests,
      'failed_requests': failedRequests,
      'success_rate': totalRequests > 0
          ? (successfulRequests / totalRequests) * 100
          : 0.0,
      'average_response_time_ms': averageResponseTime,
      'pending_requests': _pendingRequests.length,
    };
  }
}
