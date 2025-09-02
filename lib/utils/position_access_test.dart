import '../middleware/position_middleware.dart';

/// Utility class untuk testing position middleware
class PositionAccessTest {
  /// Test data untuk IT Head Office user
  static Map<String, dynamic> getITHeadOfficeUser() {
    return {
      'position': {'position_name': 'IT Head Office'},
      'full_name': 'John Doe',
      'email': 'john.doe@example.com',
    };
  }

  /// Test data untuk regular user
  static Map<String, dynamic> getRegularUser() {
    return {
      'position': {'position_name': 'Store Manager'},
      'full_name': 'Jane Smith',
      'email': 'jane.smith@example.com',
    };
  }

  /// Test data untuk admin user
  static Map<String, dynamic> getAdminUser() {
    return {
      'position': {'position_name': 'Admin'},
      'full_name': 'Admin User',
      'email': 'admin@example.com',
    };
  }

  /// Test apakah user IT Head Office terdeteksi dengan benar
  static void testITHeadOfficeDetection() {
    final itUser = getITHeadOfficeUser();
    final regularUser = getRegularUser();
    final adminUser = getAdminUser();

    print('Testing IT Head Office Detection:');
    print(
      'IT Head Office user: ${PositionMiddleware.isITHeadOffice(itUser)}',
    ); // Should be true
    print(
      'Regular user: ${PositionMiddleware.isITHeadOffice(regularUser)}',
    ); // Should be false
    print(
      'Admin user: ${PositionMiddleware.isITHeadOffice(adminUser)}',
    ); // Should be false
    print(
      'Null user: ${PositionMiddleware.isITHeadOffice(null)}',
    ); // Should be false
  }

  /// Test restricted routes untuk IT Head Office
  static void testRestrictedRoutes() {
    print('\nTesting Restricted Routes for IT Head Office:');
    for (final route in PositionMiddleware.restrictedRoutesForITHeadOffice) {
      print('Route: $route');
    }

    print('\nTesting Restricted Routes for Non-IT Head Office:');
    for (final route in PositionMiddleware.restrictedRoutesForNonITHeadOffice) {
      print('Route: $route');
    }
  }

  /// Test route accessibility untuk berbagai jenis user
  static void testRouteAccessibility() {
    print('\nTesting Route Accessibility:');

    final itUser = getITHeadOfficeUser();
    final regularUser = getRegularUser();

    // Test IT Head Office user
    print('\nIT Head Office User Access:');
    print(
      'Direct Purchase: ${PositionMiddleware.isITHeadOffice(itUser) ? "BLOCKED" : "ALLOWED"}',
    );
    print(
      'Admin Settings: ${PositionMiddleware.isITHeadOffice(itUser) ? "ALLOWED" : "BLOCKED"}',
    );

    // Test Regular user
    print('\nRegular User Access:');
    print(
      'Direct Purchase: ${PositionMiddleware.isITHeadOffice(regularUser) ? "BLOCKED" : "ALLOWED"}',
    );
    print(
      'Admin Settings: ${PositionMiddleware.isITHeadOffice(regularUser) ? "ALLOWED" : "BLOCKED"}',
    );
  }

  /// Test semua fungsi middleware
  static void runAllTests() {
    print('=== Position Middleware Tests ===\n');
    testITHeadOfficeDetection();
    testRestrictedRoutes();
    testRouteAccessibility();
    print('\n=== Tests Completed ===');
  }
}
