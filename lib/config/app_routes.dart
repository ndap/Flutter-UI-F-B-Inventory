import 'package:flutter/material.dart';
import '../screen/auth/login.dart';
import '../screen/auth/splash_screen.dart';
import '../screen/dashboard/dashboard_home.dart';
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

import '../screen/admin_settings/index.dart';
import '../screen/admin_settings/approveUser/approve_user_page.dart';
import '../screen/admin_settings/managePosition/manage_position_page.dart';
import '../screen/admin_settings/manageAreaOutlets/manage_area_outlets.dart';

import '../middleware/position_middleware.dart';

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String dashboard = '/dashboard';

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

      directPurchase: (context) => const PositionRestrictedWrapper(
        route: directPurchase,
        child: DirectPurchaseScreen(),
      ),
      grpo: (context) =>
          const PositionRestrictedWrapper(route: grpo, child: GRPOScreen()),
      transferStock: (context) => const PositionRestrictedWrapper(
        route: transferStock,
        child: TransferStock(),
      ),
      materialRequest: (context) => const PositionRestrictedWrapper(
        route: materialRequest,
        child: MaterialRequestPage(),
      ),
      stockOpname: (context) => const PositionRestrictedWrapper(
        route: stockOpname,
        child: StockOPName(),
      ),
      waste: (context) =>
          const PositionRestrictedWrapper(route: waste, child: WastePage()),
      accountSettings: (context) => const AccountSettingsPage(),
      adminSettings: (context) => const PositionRestrictedWrapper(
        route: adminSettings,
        child: AdminSettingsPage(),
      ),
      approveUser: (context) => const PositionRestrictedWrapper(
        route: approveUser,
        child: ApproveUserPage(),
      ),
      managePosition: (context) => const PositionRestrictedWrapper(
        route: managePosition,
        child: ManagePositionPage(),
      ),
      manageAreaOutlets: (context) => const PositionRestrictedWrapper(
        route: manageAreaOutlets,
        child: ManageAreaOutletsPage(),
      ),

      inboundMtp: (context) => const InboundMTP(),
      materialCalculate: (context) => const PositionRestrictedWrapper(
        route: materialCalculate,
        child: MaterialCalculatePage(),
      ),
      inventoryReport: (context) => const InventoryReportPage(),
      help: (context) => const HelpPage(),
    };
  }

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    // Buat route tanpa animasi untuk performa yang lebih baik
    return _createNoAnimationRoute(
      _getWidgetForRoute(settings.name!),
      settings.name!,
    );
  }

  /// Helper method untuk mendapatkan widget berdasarkan route
  static Widget _getWidgetForRoute(String routeName) {
    switch (routeName) {
      case splash:
        return const SplashScreen();
      case login:
        return const LoginPage();
      case dashboard:
        return const DashboardPageRefactored();
      case directPurchase:
        return const PositionRestrictedWrapper(
          route: directPurchase,
          child: DirectPurchaseScreen(),
        );
      case grpo:
        return const PositionRestrictedWrapper(
          route: grpo,
          child: GRPOScreen(),
        );
      case transferStock:
        return const PositionRestrictedWrapper(
          route: transferStock,
          child: TransferStock(),
        );
      case materialRequest:
        return const PositionRestrictedWrapper(
          route: materialRequest,
          child: MaterialRequestPage(),
        );
      case stockOpname:
        return const PositionRestrictedWrapper(
          route: stockOpname,
          child: StockOPName(),
        );
      case waste:
        return const PositionRestrictedWrapper(
          route: waste,
          child: WastePage(),
        );
      case accountSettings:
        return const AccountSettingsPage();
      case adminSettings:
        return const PositionRestrictedWrapper(
          route: adminSettings,
          child: AdminSettingsPage(),
        );
      case approveUser:
        return const PositionRestrictedWrapper(
          route: approveUser,
          child: ApproveUserPage(),
        );
      case managePosition:
        return const PositionRestrictedWrapper(
          route: managePosition,
          child: ManagePositionPage(),
        );
      case manageAreaOutlets:
        return const PositionRestrictedWrapper(
          route: manageAreaOutlets,
          child: ManageAreaOutletsPage(),
        );
      case inboundMtp:
        return const InboundMTP();
      case materialCalculate:
        return const PositionRestrictedWrapper(
          route: materialCalculate,
          child: MaterialCalculatePage(),
        );
      case inventoryReport:
        return const InventoryReportPage();
      case help:
        return const HelpPage();
      default:
        return const LoginPage();
    }
  }

  /// Helper method untuk membuat route tanpa animasi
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

/// Wrapper widget untuk membatasi akses berdasarkan position user
class PositionRestrictedWrapper extends StatefulWidget {
  final String route;
  final Widget child;

  const PositionRestrictedWrapper({
    super.key,
    required this.route,
    required this.child,
  });

  @override
  State<PositionRestrictedWrapper> createState() =>
      _PositionRestrictedWrapperState();
}

class _PositionRestrictedWrapperState extends State<PositionRestrictedWrapper>
    with AutomaticKeepAliveClientMixin {
  bool _isLoading = true;
  bool _hasAccess = false;
  bool _hasError = false;
  String _errorMessage = '';

  @override
  bool get wantKeepAlive => true; // Mencegah rebuild yang tidak perlu

  @override
  void initState() {
    super.initState();
    _checkAccess();
  }

  Future<void> _checkAccess() async {
    try {
      // Tambahkan delay minimal untuk mencegah flash loading
      await Future.delayed(const Duration(milliseconds: 100));

      if (!mounted) return;

      final hasAccess = await PositionMiddleware.isRouteAccessible(
        widget.route,
      );

      if (mounted) {
        setState(() {
          _hasAccess = hasAccess;
          _isLoading = false;
          _hasError = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _hasAccess = false;
          _isLoading = false;
          _hasError = true;
          _errorMessage = e.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin

    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text(
                'Memeriksa akses...',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }

    if (_hasError) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Error'),
          backgroundColor: Colors.orange,
          foregroundColor: Colors.white,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.orange),
              const SizedBox(height: 16),
              const Text(
                'Terjadi Kesalahan',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.orange,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Gagal memeriksa akses: $_errorMessage',
                style: const TextStyle(fontSize: 16, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _isLoading = true;
                    _hasError = false;
                  });
                  _checkAccess();
                },
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (!_hasAccess) {
      // Cek apakah ini adalah route yang dibatasi untuk IT Head Office atau non-IT Head Office
      final isITHeadOfficeRestricted = PositionMiddleware
          .restrictedRoutesForITHeadOffice
          .contains(widget.route);
      final isNonITHeadOfficeRestricted = PositionMiddleware
          .restrictedRoutesForNonITHeadOffice
          .contains(widget.route);

      String errorMessage;
      String detailMessage;

      if (isITHeadOfficeRestricted) {
        errorMessage = 'Halaman ini tidak tersedia untuk IT Head Office';
        detailMessage =
            'Fitur ini hanya tersedia untuk user dengan position selain IT Head Office';
      } else if (isNonITHeadOfficeRestricted) {
        errorMessage = 'Halaman ini hanya tersedia untuk IT Head Office';
        detailMessage = 'Fitur ini memerlukan akses administrator khusus';
      } else {
        errorMessage = 'Akses Ditolak';
        detailMessage = 'Halaman ini tidak tersedia untuk user Anda';
      }

      return Scaffold(
        appBar: AppBar(
          title: const Text('Akses Ditolak'),
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () =>
                Navigator.of(context).pushReplacementNamed('/dashboard'),
          ),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.block, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text(
                'Akses Ditolak',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                errorMessage,
                style: const TextStyle(fontSize: 16, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Text(
                detailMessage,
                style: const TextStyle(fontSize: 14, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              const Text(
                'Silakan hubungi administrator untuk informasi lebih lanjut',
                style: TextStyle(fontSize: 14, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () =>
                    Navigator.of(context).pushReplacementNamed('/dashboard'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Kembali ke Dashboard'),
              ),
            ],
          ),
        ),
      );
    }

    return widget.child;
  }
}
