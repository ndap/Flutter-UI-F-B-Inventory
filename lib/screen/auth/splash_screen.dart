import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../utils/auth_routing.dart';
import 'login.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    try {
      // Show splash screen for at least 2 seconds
      await Future.delayed(const Duration(seconds: 2));
      
      // Check if user is logged in and token is valid
      final isLoggedIn = await AuthService.isLoggedIn();
      
      if (!mounted) return;
      
      if (isLoggedIn) {
        // Validate token
        final authService = AuthService();
        final isTokenValid = await AuthService.validateToken();
        
        if (!mounted) return;
        
        if (isTokenValid) {
          // Token is valid, navigate to appropriate dashboard
          final authRouting = AuthRouting();
          await AuthRouting.navigateToAppropriateDashboard(context);
        } else {
          // Token is invalid, go to login
          _navigateToLogin();
        }
      } else {
        // User not logged in, go to login
        _navigateToLogin();
      }
    } catch (e) {
      debugPrint('Splash screen error: $e');
      // On error, navigate to login
      if (mounted) {
        _navigateToLogin();
      }
    }
  }

  void _navigateToLogin() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => const LoginPage(),
        settings: const RouteSettings(name: '/login'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // App Logo
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.pink[50],
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                Icons.inventory_2_outlined,
                size: 60,
                color: Colors.pink[400],
              ),
            ),
            const SizedBox(height: 24),
            
            // App Name
            Text(
              'HAUS Inventory',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.pink[600],
              ),
            ),
            const SizedBox(height: 8),
            
            // App Description
            Text(
              'Comprehensive Inventory Management',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 48),
            
            // Loading Indicator
            SizedBox(
              width: 40,
              height: 40,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.pink[400]!),
              ),
            ),
            const SizedBox(height: 16),
            
            // Loading Text
            Text(
              'Initializing...',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
      ),
    );
  }
}