import 'package:flutter/material.dart';
import '../screen/auth/login.dart';
import '../screen/auth/splash_screen.dart';
import '../screen/dashboard/dashboard_home.dart';
import '../screen/dashboard/account_and_setting/index.dart';
import '../screen/dashboard/material_request/material_request.dart';
import '../screen/dashboard/material_request/material_request_summary_screen.dart';
import '../screen/dashboard/GRPO/grpo.dart';
import '../screen/dashboard/stock_opname/stock_opname.dart';
import '../screen/dashboard/transfer_stock/transfer_stock.dart';
import '../screen/dashboard/waste/waste.dart';
import '../screen/dashboard/inventory_report/index.dart';
import '../screen/dashboard/inbound_mtp/index.dart';
import '../screen/dashboard/material_calculate/index.dart';
import '../screen/dashboard/help/index.dart';
import '../screen/dashboard/DirectPurchase/direct_purchase.dart';
import '../screen/masterData/masster_data_home.dart';
import '../screen/masterData/expense_page.dart';
import '../screen/masterData/item_page.dart';
import '../screen/masterData/uom_page.dart';
import '../screen/masterData/transaction_type_page.dart';

import '../screen/admin/index.dart';
import '../screen/admin/approveUser/approve_user_page.dart';
import '../screen/admin/managePosition/manage_position_page.dart';
import '../screen/admin/manageAreaOutlets/manage_area_outlets.dart';

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String dashboard = '/dashboard';

  static const String directPurchase = '/direct_purchase';
  static const String grpo = '/grpo';
  static const String transferStock = '/transfer_stock';
  static const String materialRequest = '/material_request';
  static const String materialRequestSummary = '/material_request_summary';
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

  static const String masterData = '/master_data';
  static const String expense = '/expense';
  static const String item = '/item';
  static const String uom = '/uom';
  static const String transactionType = '/transaction_type';

  static Map<String, WidgetBuilder> get routes {
    return {
      splash: (context) => const SplashScreen(),
      login: (context) => const LoginPage(),
      dashboard: (context) => const DashboardPageRefactored(),

      directPurchase: (context) => const DirectPurchaseScreen(),
      grpo: (context) => const GRPOScreen(),
      transferStock: (context) => const TransferStock(),
      materialRequest: (context) => const MaterialRequestPage(),
      materialRequestSummary: (context) => const MaterialRequestSummaryScreen(),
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

      masterData: (context) => const MasterDataHome(),
      expense: (context) => const ExpensePage(),
      item: (context) => const ItemPage(),
      uom: (context) => const UomPage(),
      transactionType: (context) => const TransactionTypePage(),
    };
  }

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    return _createNoAnimationRoute(
      _getWidgetForRoute(settings.name!),
      settings.name!,
    );
  }

  static Widget _getWidgetForRoute(String routeName) {
    switch (routeName) {
      case splash:
        return const SplashScreen();
      case login:
        return const LoginPage();
      case dashboard:
        return const DashboardPageRefactored();
      case directPurchase:
        return const DirectPurchaseScreen();
      case grpo:
        return const GRPOScreen();
      case transferStock:
        return const TransferStock();
      case materialRequest:
        return const MaterialRequestPage();
      case materialRequestSummary:
        return const MaterialRequestSummaryScreen();
      case stockOpname:
        return const StockOPName();
      case waste:
        return const WastePage();
      case accountSettings:
        return const AccountSettingsPage();
      case adminSettings:
        return const AdminSettingsPage();
      case approveUser:
        return const ApproveUserPage();
      case managePosition:
        return const ManagePositionPage();
      case manageAreaOutlets:
        return const ManageAreaOutletsPage();
      case inboundMtp:
        return const InboundMTP();
      case materialCalculate:
        return const MaterialCalculatePage();
      case inventoryReport:
        return const InventoryReportPage();
      case help:
        return const HelpPage();

      case masterData:
        return const MasterDataHome();
      case expense:
        return const ExpensePage();
      case item:
        return const ItemPage();
      case uom:
        return const UomPage();
      case transactionType:
        return const TransactionTypePage();
      default:
        return const LoginPage();
    }
  }

  static Route<dynamic> _createNoAnimationRoute(
    Widget child,
    String routeName,
  ) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => child,
      settings: RouteSettings(name: routeName),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return child;
      },
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
    );
  }
}
