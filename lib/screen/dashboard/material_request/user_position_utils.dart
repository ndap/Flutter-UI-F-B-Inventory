import '../../../services/authService/auth_service.dart';

/// Utility class untuk mengelola posisi user dan permission
/// Mengurangi duplikasi kode antara MaterialRequestScreen dan MaterialRequestSummaryScreen
class UserPositionUtils {
  /// Fetches user position and returns position name and approval permissions
  static Future<Map<String, dynamic>> fetchUserPosition() async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) {
        print('DEBUG: No valid token found');
        return {
          'positionName': '',
          'canApprove': false,
          'canApproveSummary': false,
        };
      }

      final userData = await AuthService.getTokenAndUserData();
      print('DEBUG: User data from AuthService: $userData');

      if (userData['success'] == true && userData['user'] != null) {
        final user = userData['user']['user'];
        print('DEBUG: User object: $user');

        // Try multiple ways to get position data
        String positionName = '';

        // Method 1: user['position']['position_name']
        final position = user?['position'] as Map<String, dynamic>?;
        print('DEBUG: Position data (method 1): $position');
        if (position != null) {
          positionName = position['position_name']?.toString() ?? '';
        }

        // Method 2: user['position_name'] (direct)
        if (positionName.isEmpty) {
          positionName = user?['position_name']?.toString() ?? '';
          print('DEBUG: Position name (method 2): "$positionName"');
        }

        // Method 3: user['position'] as string
        if (positionName.isEmpty) {
          positionName = user?['position']?.toString() ?? '';
          print('DEBUG: Position name (method 3): "$positionName"');
        }

        print('DEBUG: Final position name: "$positionName"');

        // Determine permissions based on position
        bool canApprove = _canApproveMaterialRequest(positionName);
        bool canApproveSummary = _canApproveSummary(positionName);

        return {
          'positionName': positionName,
          'canApprove': canApprove,
          'canApproveSummary': canApproveSummary,
        };
      } else {
        print('DEBUG: Failed to get user data: ${userData['message']}');
        return {
          'positionName': '',
          'canApprove': false,
          'canApproveSummary': false,
        };
      }
    } catch (e) {
      print('DEBUG: Error fetching user position: $e');
      return {
        'positionName': '',
        'canApprove': false,
        'canApproveSummary': false,
      };
    }
  }

  /// Check if user can approve material requests
  static bool _canApproveMaterialRequest(String positionName) {
    const approvedPositions = [
      'Manager',
      'Supervisor',
      'Admin',
      'Head of Department',
      'Director',
    ];
    return approvedPositions.any(
      (pos) => positionName.toLowerCase().contains(pos.toLowerCase()),
    );
  }

  /// Check if user can approve material request summaries
  static bool _canApproveSummary(String positionName) {
    const approvedPositions = [
      'Manager',
      'Admin',
      'Head of Department',
      'Director',
    ];
    return approvedPositions.any(
      (pos) => positionName.toLowerCase().contains(pos.toLowerCase()),
    );
  }
}
