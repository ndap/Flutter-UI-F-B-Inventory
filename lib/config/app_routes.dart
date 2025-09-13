import 'package:flutter/material.dart';
import '../screen/auth/login.dart';
import '../screen/auth/splash_screen.dart';
import '../screen/auth/forgot_password.dart';
import '../screen/auth/register.dart';
import '../screen/auth/reset_password.dart';
import '../screen/auth/verify_token.dart';
import '../screen/dashboard/dashboard_home.dart';
import '../screen/dashboard/account_and_setting/index.dart';
import '../screen/dashboard/material_request/index.dart';
import '../screen/dashboard/GRPO/grpo.dart';
import '../screen/dashboard/stock_opname/stock_opname.dart';
import '../screen/dashboard/transfer_stock/transfer_stock.dart';
import '../screen/dashboard/transfer_stock/transfer_in_page.dart';
import '../screen/dashboard/transfer_stock/transfer_out_page.dart';
import '../screen/dashboard/waste/index.dart';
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
import '../widgets/guard/auth_guard_dialog.dart';
import '../widgets/guard/auth_redirect_guard.dart';

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String resetPassword = '/reset-password';
  static const String verifyToken = '/verify-token';
  static const String dashboard = '/dashboard';

  static const String directPurchase = '/direct_purchase';
  static const String grpo = '/grpo';
  static const String transferStock = '/transfer_stock';
  static const String transferIn = '/transfer_in';
  static const String transferOut = '/transfer_out';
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
      login: (context) => const AuthRedirectWrapper(child: LoginPage()),
      register: (context) => const AuthRedirectWrapper(child: RegisterPage()),
      forgotPassword: (context) =>
          const AuthRedirectWrapper(child: ForgotPasswordPage()),
      resetPassword: (context) {
        final args =
            ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
        final email = args?['email'] ?? '';
        final token = args?['token'] ?? '';
        return AuthRedirectWrapper(
          child: ResetPasswordPage(email: email, token: token),
        );
      },
      verifyToken: (context) {
        final args =
            ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
        final email = args?['email'] ?? '';
        return AuthRedirectWrapper(child: VerifyTokenPage(email: email));
      },

      dashboard: (context) => const AuthGuard(child: DashboardPageRefactored()),

      directPurchase: (context) =>
          const AuthGuard(child: DirectPurchaseScreen()),
      grpo: (context) => const AuthGuard(child: GRPOScreen()),
      transferStock: (context) => const AuthGuard(child: TransferStock()),
      transferIn: (context) => const AuthGuard(child: TransferInPage()),
      transferOut: (context) => const AuthGuard(child: TransferOutPage()),
      materialRequest: (context) => const AuthGuard(child: MaterialRequest()),
      materialRequestSummary: (context) =>
          const AuthGuard(child: MaterialRequestSummaryScreen()),
      stockOpname: (context) => const AuthGuard(child: StockOPName()),
      waste: (context) => const AuthGuard(child: Waste()),
      accountSettings: (context) =>
          const AuthGuard(child: AccountSettingsPage()),
      adminSettings: (context) => const AuthGuard(child: AdminSettingsPage()),
      approveUser: (context) => const AuthGuard(child: ApproveUserPage()),
      managePosition: (context) => const AuthGuard(child: ManagePositionPage()),
      manageAreaOutlets: (context) =>
          const AuthGuard(child: ManageAreaOutletsPage()),

      inboundMtp: (context) => const AuthGuard(child: InboundMTP()),
      materialCalculate: (context) =>
          const AuthGuard(child: MaterialCalculatePage()),
      inventoryReport: (context) =>
          const AuthGuard(child: InventoryReportPage()),
      help: (context) => const AuthGuard(child: HelpPage()),

      masterData: (context) => const AuthGuard(child: MasterDataHome()),
      expense: (context) => const AuthGuard(child: ExpensePage()),
      item: (context) => const AuthGuard(child: ItemPage()),
      uom: (context) => const AuthGuard(child: UomPage()),
      transactionType: (context) =>
          const AuthGuard(child: TransactionTypePage()),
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
        return const AuthRedirectWrapper(child: LoginPage());
      case register:
        return const AuthRedirectWrapper(child: RegisterPage());
      case forgotPassword:
        return const AuthRedirectWrapper(child: ForgotPasswordPage());
      case resetPassword:
        return const AuthRedirectWrapper(
          child: ResetPasswordPage(email: '', token: ''),
        );
      case verifyToken:
        return const AuthRedirectWrapper(child: VerifyTokenPage(email: ''));

      case dashboard:
        return const AuthGuard(child: DashboardPageRefactored());
      case directPurchase:
        return const AuthGuard(child: DirectPurchaseScreen());
      case grpo:
        return const AuthGuard(child: GRPOScreen());
      case transferStock:
        return const AuthGuard(child: TransferStock());
      case transferIn:
        return const AuthGuard(child: TransferInPage());
      case transferOut:
        return const AuthGuard(child: TransferOutPage());
      case materialRequest:
        return const AuthGuard(child: MaterialRequest());
      case materialRequestSummary:
        return const AuthGuard(child: MaterialRequestSummaryScreen());
      case stockOpname:
        return const AuthGuard(child: StockOPName());
      case waste:
        return const AuthGuard(child: Waste());
      case accountSettings:
        return const AuthGuard(child: AccountSettingsPage());
      case adminSettings:
        return const AuthGuard(child: AdminSettingsPage());
      case approveUser:
        return const AuthGuard(child: ApproveUserPage());
      case managePosition:
        return const AuthGuard(child: ManagePositionPage());
      case manageAreaOutlets:
        return const AuthGuard(child: ManageAreaOutletsPage());
      case inboundMtp:
        return const AuthGuard(child: InboundMTP());
      case materialCalculate:
        return const AuthGuard(child: MaterialCalculatePage());
      case inventoryReport:
        return const AuthGuard(child: InventoryReportPage());
      case help:
        return const AuthGuard(child: HelpPage());

      case masterData:
        return const AuthGuard(child: MasterDataHome());
      case expense:
        return const AuthGuard(child: ExpensePage());
      case item:
        return const AuthGuard(child: ItemPage());
      case uom:
        return const AuthGuard(child: UomPage());
      case transactionType:
        return const AuthGuard(child: TransactionTypePage());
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
      maintainState: true,
      opaque: true,
      barrierDismissible: false,
      fullscreenDialog: false,
    );
  }
}
