import 'package:flutter/material.dart';
import '../screen/auth/login.dart';
import '../screen/auth/splash_screen.dart';
import '../screen/dashboard/dashboard.dart';
import '../screen/dashboard/account_and_setting/index.dart';
import '../screen/dashboard/material_request/material_request.dart';
import '../screen/dashboard/GRPO/grpo.dart';
import '../screen/dashboard/stock_opname/stock_opname.dart';
import '../screen/dashboard/transfer_stock/transfer_stock.dart';
import '../screen/dashboard/waste/waste.dart';
import '../screen/dashboard/inventory_report/index.dart';
import '../screen/dashboard/inbound_mtp/index.dart';
import '../screen/dashboard/material_calculate/index.dart';
import '../screen/dashboard/help/index.dart';
import '../screen/dashboard/DirectPurchase/direct_purchase.dart';
import '../screen/dashboard/guest/index.dart';
import '../screen/admin_settings/index.dart';
import '../screen/admin_settings/approveUser/approve_user_page.dart';
import '../screen/admin_settings/managePosition/manage_position_page.dart';
import '../screen/admin_settings/manageAreaOutlets/manage_area_outlets.dart';



class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String dashboard = '/dashboard';
  static const String guestDashboard = '/guest_dashboard';
  static const String directPurchase = '/direct_purchase';
  static const String grpo = '/grpo';
  static const String transferStock = '/transfer_stock';
  static const String materialRequest = '/material_request';
  static const String stockOpname = '/stock_opname';
  static const String waste = '/waste';
  static const String accountSettings = '/account_settings';
  static const String adminSettings = '/admin_settings';
  static const String approveUser = '/approve_user';
  static const String managePosition = '/manage_position';
  static const String manageAreaOutlets = '/manage_area_outlets';

  static const String inboundMtp = '/inbound_mtp';
  static const String materialCalculate = '/material_calculate';
  static const String inventoryReport = '/inventory_report';
  static const String help = '/help';

  static Map<String, WidgetBuilder> get routes {
    return {
      splash: (context) => const SplashScreen(),
      login: (context) => const LoginPage(),
      dashboard: (context) => const DashboardPageRefactored(),
      guestDashboard: (context) => const GuestDashboardPage(),
      directPurchase: (context) => const DirectPurchase(),
      grpo: (context) => const GRPO(),
      transferStock: (context) => const TransferStock(),
      materialRequest: (context) => const MaterialRequestPage(),
      stockOpname: (context) => const StockOPName(),
      waste: (context) => const WastePage(),
      accountSettings: (context) => const AccountSettingsPage(),
      adminSettings: (context) => const AdminSettingsPage(),
      approveUser: (context) => const ApproveUserPage(),
      managePosition: (context) => const ManagePositionPage(),
      manageAreaOutlets: (context) => const ManageAreaOutletsPage(),

      inboundMtp: (context) => const InboundMTP(),
      materialCalculate: (context) => const MaterialCalculatePage(),
      inventoryReport: (context) => const InventoryReportPage(),
      help: (context) => const HelpPage(),
    };
  }

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    return MaterialPageRoute(
      builder: (context) => const LoginPage(),
      settings: const RouteSettings(name: login),
    );
  }
}