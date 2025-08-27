import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PlatformDetector {
  static bool isMobilePlatform() {
    if (kIsWeb) {
      // Deteksi mobile browser di web
      return _isMobileWeb();
    } else {
      // Deteksi platform native
      return _isMobileNative();
    }
  }

  // Deteksi layout mobile pada website
  static bool isMobileLayout(BuildContext context) {
    if (kIsWeb) {
      final mediaQuery = MediaQuery.of(context);
      final screenWidth = mediaQuery.size.width;

      // Deteksi berdasarkan lebar layar
      return screenWidth < 768; // Breakpoint untuk mobile layout
    }
    return false;
  }

  // Deteksi apakah website diakses dengan layout mobile
  static bool isWebsiteWithMobileLayout(BuildContext context) {
    if (kIsWeb) {
      final mediaQuery = MediaQuery.of(context);
      final screenWidth = mediaQuery.size.width;
      final userAgent = _getUserAgent();

      // Deteksi mobile browser atau layout mobile
      bool isMobileBrowser =
          userAgent.contains('Mobile') ||
          userAgent.contains('Android') ||
          userAgent.contains('iPhone') ||
          userAgent.contains('iPad') ||
          userAgent.contains('iPod') ||
          userAgent.contains('BlackBerry') ||
          userAgent.contains('Windows Phone');

      // Deteksi layout mobile (responsive design)
      bool isMobileLayout = screenWidth < 768;

      return isMobileBrowser || isMobileLayout;
    }
    return false;
  }

  static bool _isMobileWeb() {
    // Deteksi mobile browser berdasarkan user agent
    if (kIsWeb) {
      final userAgent = _getUserAgent();
      return userAgent.contains('Mobile') ||
          userAgent.contains('Android') ||
          userAgent.contains('iPhone') ||
          userAgent.contains('iPad') ||
          userAgent.contains('iPod') ||
          userAgent.contains('BlackBerry') ||
          userAgent.contains('Windows Phone');
    }
    return false;
  }

  static bool _isMobileNative() {
    // Deteksi platform native menggunakan Platform
    try {
      if (kIsWeb) return false;

      // Untuk Android dan iOS
      return defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS;
    } catch (e) {
      return false;
    }
  }

  static String _getUserAgent() {
    // Mendapatkan user agent di web
    if (kIsWeb) {
      try {
        return _getWebUserAgent();
      } catch (e) {
        return '';
      }
    }
    return '';
  }

  static String _getWebUserAgent() {
    if (kIsWeb) {
      try {
        // Untuk web, kita akan menggunakan pendekatan yang lebih sederhana
        // atau bisa menggunakan package universal_html jika diperlukan
        return '';
      } catch (e) {
        return '';
      }
    }
    return '';
  }

  static void showMobileRestrictionDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          title: Row(
            children: [
              Icon(Icons.phone_android, color: Colors.red, size: 28),
              SizedBox(width: 10),
              Text(
                'Akses Dibatasi',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Aplikasi ini tidak bisa digunakan di handphone atau dalam mode mobile layout',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 15),
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: Colors.orange.shade700,
                      size: 20,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Silakan gunakan desktop atau laptop dengan lebar layar minimal 768px untuk mengakses aplikasi ini',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.orange.shade700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                // Keluar dari aplikasi
                SystemNavigator.pop();
              },
              child: Text(
                'Keluar',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  static Widget buildMobileRestrictionScreen() {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      body: Center(
        child: Container(
          margin: EdgeInsets.all(20),
          padding: EdgeInsets.all(30),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.phone_android, size: 80, color: Colors.red),
              SizedBox(height: 20),
              Text(
                'Aplikasi Tidak Tersedia',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 15),
              Text(
                'Aplikasi ini tidak bisa digunakan di handphone atau dalam mode mobile layout',
                style: TextStyle(fontSize: 16, color: Colors.grey.shade700),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 25),
              Container(
                padding: EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.computer,
                          color: Colors.blue.shade700,
                          size: 24,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Gunakan desktop atau laptop dengan:',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.blue.shade700,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.aspect_ratio,
                          color: Colors.blue.shade700,
                          size: 20,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '• Lebar layar minimal 768px',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.blue.shade700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.zoom_out,
                          color: Colors.blue.shade700,
                          size: 20,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '• Zoom level normal (100%)',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.blue.shade700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.view_compact,
                          color: Colors.blue.shade700,
                          size: 20,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '• Mode desktop (bukan responsive mobile)',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.blue.shade700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: 25),
              ElevatedButton.icon(
                onPressed: () {
                  SystemNavigator.pop();
                },
                icon: Icon(Icons.exit_to_app),
                label: Text('Keluar dari Aplikasi'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Widget untuk menampilkan pesan peningkatan ukuran layar
  static Widget buildExpandScreenWidget(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.screen_lock_rotation, size: 60, color: Colors.orange),
          SizedBox(height: 15),
          Text(
            'Ukuran Layar Terlalu Kecil',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.orange,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 10),
          Text(
            'Silakan perbesar ukuran browser atau gunakan device dengan layar yang lebih besar',
            style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Icon(Icons.zoom_in, color: Colors.blue, size: 20),
              Icon(Icons.keyboard_arrow_right, color: Colors.grey),
              Icon(Icons.aspect_ratio, color: Colors.blue, size: 20),
              Icon(Icons.keyboard_arrow_right, color: Colors.grey),
              Icon(Icons.check_circle, color: Colors.green, size: 20),
            ],
          ),
        ],
      ),
    );
  }
}
