import 'package:flutter/material.dart';
import 'config/theme_config.dart';
import 'config/app_routes.dart';
import 'config/system_ui_config.dart';

void main() {
  runApp(const HausApp());
}

class HausApp extends StatelessWidget {
  const HausApp({super.key});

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
      // Menghilangkan animasi default untuk semua transisi
      themeAnimationDuration: Duration.zero,
      themeAnimationCurve: Curves.linear,
    );
  }
}
