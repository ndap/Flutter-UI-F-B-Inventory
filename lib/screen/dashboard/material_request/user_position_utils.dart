import '../../../services/user/auth_service.dart';

class UserPositionUtils {
  static Future<Map<String, dynamic>> fetchUserPosition() async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) {
        return {
          'positionName': '',
          'canApprove': false,
          'canApproveSummary': false,
        };
      }

      final userData = await AuthService.getTokenAndUserData();

      if (userData['success'] == true && userData['user'] != null) {
        final user = userData['user']['user'];

        String positionName = '';

        final position = user?['position'] as Map<String, dynamic>?;
        if (position != null) {
          positionName = position['position_name']?.toString() ?? '';
        }

        if (positionName.isEmpty) {
          positionName = user?['position_name']?.toString() ?? '';
        }

        if (positionName.isEmpty) {
          positionName = user?['position']?.toString() ?? '';
        }

        bool canApprove = _canApproveMaterialRequest(positionName);
        bool canApproveSummary = _canApproveSummary(positionName);

        return {
          'positionName': positionName,
          'canApprove': canApprove,
          'canApproveSummary': canApproveSummary,
        };
      } else {
        return {
          'positionName': '',
          'canApprove': false,
          'canApproveSummary': false,
        };
      }
    } catch (e) {
      return {
        'positionName': '',
        'canApprove': false,
        'canApproveSummary': false,
      };
    }
  }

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
