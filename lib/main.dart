import 'package:flutter/material.dart';
import 'config/theme_config.dart';
import 'config/app_routes.dart';
import 'config/system_ui_config.dart';
import 'utils/mobile_restriction_wrapper.dart';

void main() {
  runApp(
    MobileRestrictionWrapper(showDialogOnMobile: true, child: const MyApp()),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Configure system UI
    SystemUIConfig.configureSystemUI();

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'HAUS Inventory',
      theme: AppTheme.lightTheme,
      initialRoute: AppRoutes.splash,
      routes: AppRoutes.routes,
      onGenerateRoute: AppRoutes.onGenerateRoute,
    );
  }
}
