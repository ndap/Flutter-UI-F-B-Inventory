import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import '../api.dart';
import 'auth_service.dart';

/// Service class for handling dashboard-related API operations
/// 
/// This service provides methods to fetch dashboard statistics, quick actions,
/// and notifications from the backend API. All methods include proper error
/// handling and authentication token management.
class DashboardService {
  static const String _baseUrl = Api.baseUrl;
  
  /// Timeout duration for API requests
  static const Duration _requestTimeout = Duration(seconds: 30);
  
  /// Get comprehensive dashboard statistics from the API
  /// 
  /// Returns a map containing:
  /// - total_items: Total number of items in inventory
  /// - low_stock_items: Number of items with low stock
  /// - out_of_stock_items: Number of out-of-stock items
  /// - total_value: Total inventory value
  /// - pending_requests: Number of pending material requests
  /// - pending_approvals: Number of items pending approval
  /// - monthly_transfers: Number of transfers this month
  /// - monthly_waste: Number of waste reports this month
  /// - recent_activities: List of recent system activities
  /// - top_items: List of top inventory items
  /// - low_stock_items: List of items with low stock
  /// - out_of_stock_items: List of out-of-stock items
  /// - monthly_chart_data: Chart data for monthly trends
  /// 
  /// Throws [Exception] if the API request fails or returns an error
  static Future<Map<String, dynamic>> getDashboardStats() async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await http
          .get(
            Uri.parse('$_baseUrl/dashboard/stats'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(_requestTimeout);

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        
        if (responseData['success'] == true) {
          return responseData['data'] as Map<String, dynamic>;
        } else {
          throw Exception(responseData['message'] ?? 'Failed to fetch dashboard stats');
        }
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      debugPrint('DashboardService.getDashboardStats error: $e');
      rethrow;
    }
  }

  /// Get available quick actions for the current user
  /// 
  /// Returns a list of quick action items that the user can perform,
  /// filtered based on user permissions and role.
  /// 
  /// Each action contains:
  /// - id: Unique identifier
  /// - title: Display title
  /// - description: Action description
  /// - icon: Icon identifier
  /// - route: Navigation route
  /// - color: Theme color
  /// - enabled: Whether the action is available to current user
  /// 
  /// Throws [Exception] if the API request fails
  static Future<List<Map<String, dynamic>>> getQuickActions() async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await http
          .get(
            Uri.parse('$_baseUrl/dashboard/quick-actions'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(_requestTimeout);

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        
        if (responseData['success'] == true) {
          final List<dynamic> actionsData = responseData['data'];
          return actionsData.cast<Map<String, dynamic>>();
        } else {
          throw Exception(responseData['message'] ?? 'Failed to fetch quick actions');
        }
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      debugPrint('DashboardService.getQuickActions error: $e');
      rethrow;
    }
  }

  /// Get user notifications from the API
  /// 
  /// Returns a list of notifications for the current user, including:
  /// - id: Notification ID
  /// - title: Notification title
  /// - message: Notification content
  /// - type: Notification type (info, warning, error, success)
  /// - timestamp: When the notification was created
  /// - read: Whether the notification has been read
  /// 
  /// Throws [Exception] if the API request fails
  static Future<List<Map<String, dynamic>>> getNotifications() async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await http
          .get(
            Uri.parse('$_baseUrl/notifications'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(_requestTimeout);

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        
        if (responseData['success'] == true) {
          final List<dynamic> notificationsData = responseData['data'];
          return notificationsData.cast<Map<String, dynamic>>();
        } else {
          throw Exception(responseData['message'] ?? 'Failed to fetch notifications');
        }
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      debugPrint('DashboardService.getNotifications error: $e');
      rethrow;
    }
  }

  /// Mark a specific notification as read
  /// 
  /// [notificationId] The ID of the notification to mark as read
  /// 
  /// Returns a map with success status and message
  /// 
  /// Throws [Exception] if the API request fails
  static Future<Map<String, dynamic>> markNotificationAsRead(
    int notificationId,
  ) async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await http
          .patch(
            Uri.parse('$_baseUrl/notifications/$notificationId/read'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(_requestTimeout);

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        return {
          'success': responseData['success'] ?? true,
          'message': responseData['message'] ?? 'Notification marked as read',
        };
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      debugPrint('DashboardService.markNotificationAsRead error: $e');
      rethrow;
    }
  }

  /// Mark all notifications as read for the current user
  /// 
  /// Returns a map with success status and message
  /// 
  /// Throws [Exception] if the API request fails
  static Future<Map<String, dynamic>> markAllNotificationsAsRead() async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await http
          .patch(
            Uri.parse('$_baseUrl/notifications/read-all'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(_requestTimeout);

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        return {
          'success': responseData['success'] ?? true,
          'message': responseData['message'] ?? 'All notifications marked as read',
        };
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      debugPrint('DashboardService.markAllNotificationsAsRead error: $e');
      rethrow;
    }
  }

  /// Get dashboard summary for quick overview
  /// 
  /// Returns a simplified version of dashboard stats for widgets
  /// that need quick loading times.
  /// 
  /// Throws [Exception] if the API request fails
  static Future<Map<String, dynamic>> getDashboardSummary() async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await http
          .get(
            Uri.parse('$_baseUrl/dashboard/summary'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(_requestTimeout);

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        
        if (responseData['success'] == true) {
          return responseData['data'] as Map<String, dynamic>;
        } else {
          throw Exception(responseData['message'] ?? 'Failed to fetch dashboard summary');
        }
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access. Please login again.');
      } else {
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      debugPrint('DashboardService.getDashboardSummary error: $e');
      rethrow;
    }
  }
}
