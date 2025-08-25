import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../services/auth_service.dart';
import '../../utils/navigation_helper.dart';

class SidebarGuest extends StatefulWidget {
  final String? currentRoute;
  final VoidCallback? onNavigate;

  const SidebarGuest({super.key, this.currentRoute, this.onNavigate});

  @override
  State<SidebarGuest> createState() => _SidebarGuestState();
}

class _SidebarGuestState extends State<SidebarGuest> with NavigationOptimizer {
  String activeMenuItem = '';

  // Tambahkan variabel untuk menyimpan data user
  Map<String, dynamic>? _userData;

  @override
  void initState() {
    super.initState();
    _setActiveMenuFromRoute();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadUserData(); // Panggil di sini agar setiap navigasi data user di-refresh
  }

  @override
  void didUpdateWidget(SidebarGuest oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentRoute != widget.currentRoute) {
      _setActiveMenuFromRoute();
    }
  }

  void _setActiveMenuFromRoute() {
    // Safely get current route
    String currentRoute = widget.currentRoute ?? '/guest_dashboard';

    // If widget.currentRoute is null, try to get it from context after layout
    if (widget.currentRoute == null && mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          final route = ModalRoute.of(context)?.settings.name;
          if (route != null && route != currentRoute) {
            setState(() {
              _updateActiveStatesForRoute(route);
            });
          }
        }
      });
    }

    _updateActiveStatesForRoute(currentRoute);
  }

  void _updateActiveStatesForRoute(String currentRoute) {
    // Reset states
    activeMenuItem = '';

    switch (currentRoute) {
      case '/guest_dashboard':
        activeMenuItem = 'Dashboard';
        break;
      default:
        activeMenuItem = 'Dashboard';
        break;
    }
  }

  Future<void> _navigateToPage(String route) async {
    if (!mounted) return;

    final String? currentRoute =
        ModalRoute.of(context)?.settings.name ?? widget.currentRoute;
    if (currentRoute == route) return;

    await navigateOptimized(
      route,
      onStateUpdate: () {
        switch (route) {
          case '/guest_dashboard':
            activeMenuItem = 'Dashboard';
            break;
        }
      },
      fallbackRoute: '/guest_dashboard',
      onNavigationComplete: widget.onNavigate,
    );
  }

  // Helper methods to check active states
  bool _isMainMenuActive(String menuTitle) {
    return activeMenuItem == menuTitle;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        width: 260, // Slightly wider for better content display
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              spreadRadius: 1,
              blurRadius: 5,
              offset: const Offset(2, 0),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Logo
            Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 50,
                    height: 60,
                    child: Image.asset(
                      'assets/logoSideBar.png',
                      width: 50,
                      height: 60,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 80,
                          height: 70,
                          decoration: BoxDecoration(color: Colors.pink),
                          child: const Icon(
                            Icons.store,
                            color: Colors.white,
                            size: 32,
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Expanded(
                    child: Text(
                      'Inventory',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Store Info
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: _isLoggedIn
                        ? Colors.purple
                        : Colors.purple,
                    radius: 20,
                    child: Icon(
                      _isLoggedIn ? Icons.person : Icons.person_outline,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _isLoggedIn ? _getUserPosition() : 'Guest',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                        Text(
                          _isLoggedIn ? _getStoreLocation() : 'HAUS',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Make the menu items scrollable
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),

                    // Menu Categories
                    const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 8,
                      ),
                      child: Text(
                        'GENERAL',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),

                    // Menu Items
                    _buildMenuItem(
                      icon: Icons.grid_view_rounded,
                      title: 'Dashboard',
                      isActive: _isMainMenuActive('Dashboard'),
                      onTap: () => _navigateToPage('/guest_dashboard'),
                    ),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),

            // Bottom section with logout
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: Colors.grey.shade200, width: 1),
                ),
              ),
              child: Column(
                children: [
                  // User Profile Section
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: _isLoggedIn
                              ? Colors.purple
                              : Colors.pink,
                          radius: 20,
                          child: Text(
                            _getInitials(_getUserName()),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _getUserName(),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                _isLoggedIn ? _getUserPosition() : 'Guest User',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Logout Button
                  _buildMenuItem(
                    icon: Icons.logout,
                    title: 'Logout',
                    isActive: false,
                    textColor: Colors.red[600],
                    iconColor: Colors.red[600],
                    onTap: _showLogoutDialog,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Row(
            children: [
              Icon(Icons.logout, color: Colors.red, size: 24),
              SizedBox(width: 12),
              Text(
                'Konfirmasi Logout',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: const Text(
            'Apakah Anda yakin ingin keluar dari aplikasi?',
            style: TextStyle(fontSize: 16),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                'Batal',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(context).pop();
                await _performLogout();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
              ),
              child: const Text(
                'Logout',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _performLogout() async {
    // Show loading indicator
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return const Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Colors.pink),
          ),
        );
      },
    );

    try {
      final success = await _logoutUser();

      // Hide loading indicator
      if (mounted) {
        Navigator.of(context).pop();
      }

      if (success) {
        // Show success message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.white),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Logout berhasil!',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
              backgroundColor: Colors.green.shade600,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              margin: const EdgeInsets.all(16),
            ),
          );
        }

        // Navigate to login page
        if (mounted) {
          Navigator.of(
            context,
          ).pushNamedAndRemoveUntil('/login', (route) => false);
        }
      } else {
        // Show error message
        if (mounted) {
          _showLogoutErrorSnackBar();
        }
      }
    } catch (e) {
      // Hide loading indicator
      if (mounted) {
        Navigator.of(context).pop();
        _showLogoutErrorSnackBar();
      }
    }
  }

  void _showLogoutErrorSnackBar() {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.error, color: Colors.white),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Logout gagal. Silakan coba lagi.',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
          backgroundColor: Colors.red.shade600,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.all(16),
        ),
      );
    }
  }

  Future<bool> _logoutUser() async {
    try {
      final authService = AuthService();
      final result = await authService.logout();

      if (result['success'] == true) {
        return true;
      } else {
        return false;
      }
    } catch (e) {
      return false;
    }
  }

  Future<void> _loadUserData() async {
    try {
      // Coba ambil data terbaru dari API
      final authService = AuthService();
      final result = await authService.getCurrentUser();

      if (result?['success'] == true && result?['data'] != null) {
        setState(() {
          _userData = result?['data'];
        });
      } else {
        // Fallback ke data dari SharedPreferences jika API gagal
        final prefs = await SharedPreferences.getInstance();
        final userString = prefs.getString('user');

        setState(() {
          if (userString != null) {
            _userData = json.decode(userString);
          }
        });
      }
    } catch (e) {
      debugPrint('Error loading user data: $e');
      // Fallback ke data dari SharedPreferences jika terjadi error
      final prefs = await SharedPreferences.getInstance();
      final userString = prefs.getString('user');

      if (userString != null) {
        setState(() {
          _userData = json.decode(userString);
        });
      }
    }
  }

  String _getOutletName() {
    String outletName = '';

    if (_userData != null) {
      // Cek store_location dari response API - store_location adalah object
      if (_userData!['store_location'] != null) {
        if (_userData!['store_location'] is Map) {
          final storeLocationObj =
              _userData!['store_location'] as Map<String, dynamic>;
          if (storeLocationObj['store_name'] != null) {
            outletName = storeLocationObj['store_name'] as String;
          }
        } else if (_userData!['store_location'] is String) {
          outletName = _userData!['store_location'] as String;
        }
      }
      // Cek dari nested data jika ada
      else if (_userData!['data'] != null &&
          _userData!['data']['store_location'] != null) {
        if (_userData!['data']['store_location'] is Map) {
          final storeLocationObj =
              _userData!['data']['store_location'] as Map<String, dynamic>;
          if (storeLocationObj['store_name'] != null) {
            outletName = storeLocationObj['store_name'] as String;
          }
        } else if (_userData!['data']['store_location'] is String) {
          outletName = _userData!['data']['store_location'] as String;
        }
      }
    }

    // Jika ada nama outlet, format sebagai "HAUS [outlet_name]"
    if (outletName.isNotEmpty) {
      return 'HAUS $outletName';
    }

    // Fallback ke default
    return 'HAUS';
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    bool isActive = false,
    Color? textColor,
    Color? iconColor,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      decoration: BoxDecoration(
        color: isActive ? Colors.pink.withOpacity(0.1) : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Icon(
                  icon,
                  color:
                      iconColor ?? (isActive ? Colors.pink : Colors.grey[600]),
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      color:
                          textColor ??
                          (isActive ? Colors.pink : Colors.black87),
                      fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Helper method untuk mendapatkan inisial dari nama
  String _getInitials(String name) {
    if (name.isEmpty) return 'G';

    List<String> nameParts = name
        .split(' ')
        .where((part) => part.isNotEmpty)
        .toList();
    String initials = '';

    if (nameParts.isNotEmpty) {
      initials += nameParts[0][0];
      if (nameParts.length > 1) {
        initials += nameParts[nameParts.length - 1][0];
      }
    }

    return initials.toUpperCase();
  }

  String _getUserName() {
    if (_userData == null) return 'Guest User';

    // Cek struktur data dari API response
    if (_userData!['full_name'] != null &&
        (_userData!['full_name'] as String).isNotEmpty) {
      return _userData!['full_name'];
    }

    // Cek dari nested data jika ada
    if (_userData!['data'] != null && _userData!['data']['full_name'] != null) {
      return _userData!['data']['full_name'];
    }

    // Fallback ke field name jika ada
    if (_userData!['name'] != null &&
        (_userData!['name'] as String).isNotEmpty) {
      return _userData!['name'];
    }

    return 'Guest User';
  }

  String _getUserPosition() {
    if (_userData == null) return 'Guest';

    if (_userData!['position'] != null) {
      return _userData!['position'];
    }

    if (_userData!['data'] != null && _userData!['data']['position'] != null) {
      return _userData!['data']['position'];
    }

    return 'Guest';
  }

  String _getStoreLocation() {
    if (_userData == null) return 'HAUS';

    if (_userData!['store_location'] != null) {
      if (_userData!['store_location'] is Map) {
        final storeLocationObj =
            _userData!['store_location'] as Map<String, dynamic>;
        if (storeLocationObj['store_name'] != null) {
          return 'HAUS ${storeLocationObj['store_name']}';
        }
      } else if (_userData!['store_location'] is String) {
        return 'HAUS ${_userData!['store_location']}';
      }
    } else if (_userData!['data'] != null &&
        _userData!['data']['store_location'] != null) {
      if (_userData!['data']['store_location'] is Map) {
        final storeLocationObj =
            _userData!['data']['store_location'] as Map<String, dynamic>;
        if (storeLocationObj['store_name'] != null) {
          return 'HAUS ${storeLocationObj['store_name']}';
        }
      } else if (_userData!['data']['store_location'] is String) {
        return 'HAUS ${_userData!['data']['store_location']}';
      }
    }

    return 'HAUS';
  }

  bool get _isLoggedIn {
    return _userData != null && _userData!['id'] != null;
  }
}
