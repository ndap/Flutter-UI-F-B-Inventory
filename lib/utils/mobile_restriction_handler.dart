import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'platform_detector.dart';

class MobileRestrictionHandler {
  // Fungsi untuk mengecek dan menangani pembatasan akses
  static void checkAndHandleMobileRestriction(BuildContext context) {
    if (PlatformDetector.isMobilePlatform() ||
        PlatformDetector.isWebsiteWithMobileLayout(context)) {
      _showRestrictionDialog(context);
    }
  }

  // Widget wrapper untuk membatasi akses berdasarkan platform
  static Widget withMobileRestriction({
    required Widget child,
    required BuildContext context,
  }) {
    if (PlatformDetector.isMobilePlatform() ||
        PlatformDetector.isWebsiteWithMobileLayout(context)) {
      return PlatformDetector.buildMobileRestrictionScreen();
    }
    return child;
  }

  // Widget untuk menampilkan pesan jika layar terlalu kecil
  static Widget withScreenSizeRestriction({
    required Widget child,
    required BuildContext context,
    double minWidth = 768,
  }) {
    final mediaQuery = MediaQuery.of(context);
    final screenWidth = mediaQuery.size.width;

    if (screenWidth < minWidth) {
      return Scaffold(
        backgroundColor: Colors.grey.shade100,
        body: Center(child: PlatformDetector.buildExpandScreenWidget(context)),
      );
    }
    return child;
  }

  // Fungsi untuk menampilkan dialog pembatasan
  static void _showRestrictionDialog(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      PlatformDetector.showMobileRestrictionDialog(context);
    });
  }

  // Fungsi untuk mengecek apakah aplikasi bisa diakses
  static bool canAccessApp(BuildContext context) {
    if (PlatformDetector.isMobilePlatform()) {
      return false;
    }

    if (PlatformDetector.isWebsiteWithMobileLayout(context)) {
      return false;
    }

    return true;
  }

  // Widget untuk menampilkan loading screen selama pengecekan
  static Widget buildLoadingScreen() {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
            ),
            SizedBox(height: 20),
            Text(
              'Memeriksa kompatibilitas...',
              style: TextStyle(fontSize: 16, color: Colors.grey.shade700),
            ),
          ],
        ),
      ),
    );
  }

  // Fungsi untuk mendapatkan informasi platform yang mendetail
  static Map<String, dynamic> getPlatformInfo(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);

    return {
      'isWeb': kIsWeb,
      'isMobilePlatform': PlatformDetector.isMobilePlatform(),
      'isMobileLayout': PlatformDetector.isMobileLayout(context),
      'isWebsiteWithMobileLayout': PlatformDetector.isWebsiteWithMobileLayout(
        context,
      ),
      'screenWidth': mediaQuery.size.width,
      'screenHeight': mediaQuery.size.height,
      'pixelRatio': mediaQuery.devicePixelRatio,
      'textScaleFactor': mediaQuery.textScaleFactor,
      'canAccess': canAccessApp(context),
    };
  }

  // Widget untuk menampilkan info platform (untuk debugging)
  static Widget buildPlatformInfoWidget(BuildContext context) {
    final info = getPlatformInfo(context);

    return Container(
      padding: EdgeInsets.all(16),
      margin: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Platform Info:',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.blue.shade700,
            ),
          ),
          SizedBox(height: 8),
          ...info.entries
              .map(
                (entry) => Padding(
                  padding: EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      Text(
                        '${entry.key}: ',
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      Text(
                        '${entry.value}',
                        style: TextStyle(
                          color: entry.value is bool && entry.value
                              ? Colors.red
                              : Colors.grey.shade800,
                          fontWeight: entry.value is bool && entry.value
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              )
              .toList(),
        ],
      ),
    );
  }
}
