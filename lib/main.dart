import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screen/auth/login.dart';
import 'screen/dashboard/dashboard.dart';
import 'screen/dashboard/account_and_setting/index.dart';
import 'screen/dashboard/material_request/material_request.dart';
import 'screen/dashboard/GRPO/grpo.dart';
import 'screen/dashboard/stock_opname/stock_opname.dart';
import 'screen/dashboard/transfer_stock/transfer_stock.dart';
import 'screen/dashboard/waste/waste.dart';
import 'screen/dashboard/inventory_report/index.dart';
import 'screen/dashboard/inbound_mtp/index.dart';
import 'screen/dashboard/material_calculate/index.dart';
import 'screen/dashboard/help/index.dart';
import 'screen/dashboard/DirectPurchase/direct_purchase.dart';
import 'screen/dashboard/guest/index.dart';
import 'screen/admin_settings/index.dart';
import 'screen/admin_settings/approveUser/approve_user_page.dart';
import 'screen/admin_settings/managePosition/manage_position_page.dart';
import 'screen/admin_settings/manageRole/manage_role_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'HAUS Inventory',
      theme: ThemeData(
        primarySwatch: Colors.pink,
        fontFamily: 'Poppins',
        scaffoldBackgroundColor: const Color(0xFFF5F5F5),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(color: Colors.grey[300]!),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(color: Colors.grey[300]!),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(color: Colors.pink[300]!),
          ),
          contentPadding: const EdgeInsets.symmetric(
            vertical: 16.0,
            horizontal: 20.0,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.pink,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(foregroundColor: Colors.pink),
        ),
      ),
      initialRoute: '/login',
      routes: {
        '/dashboard': (context) => const DashboardPage(),
        '/guest_dashboard': (context) => const GuestDashboardPage(),
        '/direct_purchase': (context) => const DirectPurchase(),
        '/grpo': (context) => const GRPO(),
        '/transfer_stock': (context) => const TransferStock(),
        '/material_request': (context) => const MaterialRequestPage(),
        '/stock_opname': (context) => const StockOPName(),
        '/waste': (context) => const WastePage(),
        '/account_settings': (context) => const AccountSettingsPage(),
        '/admin_settings': (context) => const AdminSettingsPage(),
        '/approve_user': (context) => const ApproveUserPage(),
        '/manage_position': (context) => const ManagePositionPage(),
        '/manage_role': (context) => const ManageRolePage(),
        '/inbound_mtp': (context) => const InboundMTP(),
        '/material_calculate': (context) => const MaterialCalculatePage(),
        '/inventory_report': (context) => const InventoryReportPage(),
        '/help': (context) => const HelpPage(),
      },
      onGenerateRoute: (settings) {
        return MaterialPageRoute(
          builder: (context) => const LoginPage(),
          settings: const RouteSettings(name: '/login'),
        );
      },
    );
  }
}
