import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../../services/auth_service.dart';

class Sidebar extends StatefulWidget {
  final String? currentRoute;
  final VoidCallback? onNavigate;

  const Sidebar({super.key, this.currentRoute, this.onNavigate});

  @override
  State<Sidebar> createState() => _SidebarState();
}

class _SidebarState extends State<Sidebar> with TickerProviderStateMixin {
  bool isPurchasingExpanded = false;
  bool isStockManagementExpanded = false;
  String activeMenuItem = '';
  String? activeSubmenuItem;

  late AnimationController _purchasingController;
  late AnimationController _stockController;
  late Animation<double> _purchasingAnimation;
  late Animation<double> _stockAnimation;

  // Tambahkan variabel untuk menyimpan data user
  Map<String, dynamic>? _userData;
  String? _userStatus;

  @override
  void initState() {
    super.initState();

    // Initialize animation controllers
    _purchasingController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _stockController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _purchasingAnimation = CurvedAnimation(
      parent: _purchasingController,
      curve: Curves.easeInOut,
    );
    _stockAnimation = CurvedAnimation(
      parent: _stockController,
      curve: Curves.easeInOut,
    );

    _setActiveMenuFromRoute();
    // Hapus _loadUserData() dari sini!
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadUserData(); // Panggil di sini agar setiap navigasi data user di-refresh
  }

  @override
  void didUpdateWidget(Sidebar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentRoute != widget.currentRoute) {
      _setActiveMenuFromRoute();
    }
  }

  @override
  void dispose() {
    _purchasingController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  void _setActiveMenuFromRoute() {
    // Safely get current route
    String currentRoute = widget.currentRoute ?? '/dashboard';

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
    activeSubmenuItem = null;
    isPurchasingExpanded = false;
    isStockManagementExpanded = false;

    switch (currentRoute) {
      case '/dashboard':
      case '/guest_dashboard':
        activeMenuItem = 'Dashboard';
        break;
      case '/direct_purchase':
        activeMenuItem = 'Purchasing';
        activeSubmenuItem = 'Direct Purchase';
        isPurchasingExpanded = true;
        _scheduleAnimation(() => _purchasingController.forward());
        break;
      case '/grpo':
        activeMenuItem = 'Purchasing';
        activeSubmenuItem = 'GRPO';
        isPurchasingExpanded = true;
        _scheduleAnimation(() => _purchasingController.forward());
        break;
      case '/transfer_stock':
        activeMenuItem = 'Stock Management';
        activeSubmenuItem = 'Transfer Stock';
        isStockManagementExpanded = true;
        _scheduleAnimation(() => _stockController.forward());
        break;
      case '/material_request':
        activeMenuItem = 'Stock Management';
        activeSubmenuItem = 'Material Request';
        isStockManagementExpanded = true;
        _scheduleAnimation(() => _stockController.forward());
        break;
      case '/stock_opname':
        activeMenuItem = 'Stock Management';
        activeSubmenuItem = 'Stock Opname';
        isStockManagementExpanded = true;
        _scheduleAnimation(() => _stockController.forward());
        break;
      case '/waste':
        activeMenuItem = 'Stock Management';
        activeSubmenuItem = 'Waste';
        isStockManagementExpanded = true;
        _scheduleAnimation(() => _stockController.forward());
        break;
      case '/material_calculate':
        activeMenuItem = 'Stock Management';
        activeSubmenuItem = 'Material Calculate';
        isStockManagementExpanded = true;
        _scheduleAnimation(() => _stockController.forward());
        break;
      case '/account_settings':
        activeMenuItem = 'Account & Settings';
        break;
      case '/inventory_report':
        activeMenuItem = 'Inventory Report';
        break;
      case '/help':
        activeMenuItem = 'Help';
        break;
      case '/api_test':
        activeMenuItem = 'API Test';
        break;
      case '/inbound_mtp':
        activeMenuItem = 'Purchasing';
        activeSubmenuItem = 'Inbound MTP';
        isPurchasingExpanded = true;
        _scheduleAnimation(() => _purchasingController.forward());
        break;
      default:
        activeMenuItem = 'Dashboard';
        break;
    }
  }

  void _scheduleAnimation(VoidCallback animationCallback) {
    if (mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          animationCallback();
        }
      });
    }
  }

  Future<void> _navigateToPage(
    String route, {
    String? submenuItem,
    String? parentMenu,
  }) async {
    // Prevent navigation if widget is not mounted
    if (!mounted) return;

    // For pending users, only allow navigation to specific routes
    if (_isUserPending()) {
      final allowedRoutes = [
        '/dashboard',
        '/guest_dashboard',
        '/account_settings',
        '/api_test',
      ];
      if (!allowedRoutes.contains(route)) {
        // Show message for restricted access
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.lock_outline, color: Colors.white),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Fitur ini hanya tersedia untuk akun yang sudah disetujui',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.orange,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            margin: const EdgeInsets.all(16),
          ),
        );
        return;
      }
    }

    // Prevent navigation to the same route
    String? currentRoute;
    try {
      currentRoute = ModalRoute.of(context)?.settings.name;
    } catch (e) {
      // Context might not be available yet
      currentRoute = widget.currentRoute;
    }

    if (currentRoute == route) return;

    // Update state immediately for better UX
    if (mounted) {
      setState(() {
        if (parentMenu != null) {
          activeMenuItem = parentMenu;
          if (submenuItem != null) {
            activeSubmenuItem = submenuItem;
            // Keep appropriate dropdown expanded
            if (parentMenu == 'Purchasing') {
              isPurchasingExpanded = true;
              _scheduleAnimation(() => _purchasingController.forward());
              // Close stock management
              if (isStockManagementExpanded) {
                isStockManagementExpanded = false;
                _scheduleAnimation(() => _stockController.reverse());
              }
            } else if (parentMenu == 'Stock Management') {
              isStockManagementExpanded = true;
              _scheduleAnimation(() => _stockController.forward());
              // Close purchasing
              if (isPurchasingExpanded) {
                isPurchasingExpanded = false;
                _scheduleAnimation(() => _purchasingController.reverse());
              }
            }
          }
        } else {
          // Main menu item
          activeSubmenuItem = null;
          switch (route) {
            case '/dashboard':
            case '/guest_dashboard':
              activeMenuItem = 'Dashboard';
              break;
            case '/account_settings':
              activeMenuItem = 'Account & Settings';
              break;
            case '/inventory_report':
              activeMenuItem = 'Inventory Report';
              break;
            case '/help':
              activeMenuItem = 'Help';
              break;
          }

          // Close all dropdowns for main menu items
          isPurchasingExpanded = false;
          isStockManagementExpanded = false;
          _scheduleAnimation(() {
            _purchasingController.reverse();
            _stockController.reverse();
          });
        }
      });
    }

    // Add a small delay to ensure UI updates before navigation
    await Future.delayed(const Duration(milliseconds: 50));

    if (!mounted) return;

    try {
      // Use pushNamed instead of pushReplacementNamed to maintain proper navigation stack
      await Navigator.pushNamed(context, route);
    } catch (e) {
      // Handle navigation error - fallback to dashboard
      debugPrint('Navigation error: $e');
      if (route != '/dashboard' && mounted) {
        try {
          await Navigator.pushNamed(context, '/dashboard');
        } catch (fallbackError) {
          debugPrint('Fallback navigation error: $fallbackError');
        }
      }
    }

    // Call the callback if provided
    if (mounted) {
      widget.onNavigate?.call();
    }
  }

  void _togglePurchasing() {
    if (!mounted) return;

    setState(() {
      isPurchasingExpanded = !isPurchasingExpanded;

      if (isPurchasingExpanded) {
        activeMenuItem = 'Purchasing';
        _scheduleAnimation(() => _purchasingController.forward());
        // Close stock management if it's open
        if (isStockManagementExpanded) {
          isStockManagementExpanded = false;
          _scheduleAnimation(() => _stockController.reverse());
        }
      } else {
        _scheduleAnimation(() => _purchasingController.reverse());
        if (activeMenuItem == 'Purchasing' && activeSubmenuItem == null) {
          activeMenuItem = '';
        }
      }
    });
  }

  void _toggleStockManagement() {
    if (!mounted) return;

    setState(() {
      isStockManagementExpanded = !isStockManagementExpanded;

      if (isStockManagementExpanded) {
        activeMenuItem = 'Stock Management';
        _scheduleAnimation(() => _stockController.forward());
        // Close purchasing if it's open
        if (isPurchasingExpanded) {
          isPurchasingExpanded = false;
          _scheduleAnimation(() => _purchasingController.reverse());
        }
      } else {
        _scheduleAnimation(() => _stockController.reverse());
        if (activeMenuItem == 'Stock Management' && activeSubmenuItem == null) {
          activeMenuItem = '';
        }
      }
    });
  }

  // Helper methods to check active states
  bool _isMainMenuActive(String menuTitle) {
    return activeMenuItem == menuTitle && activeSubmenuItem == null;
  }

  bool _isSubmenuActive(String submenuTitle) {
    return activeSubmenuItem == submenuTitle;
  }

  bool _isParentMenuActive(String menuTitle) {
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
                  Container(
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

            // API Status Indicator
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                children: [
                  const Spacer(),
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
                    backgroundColor: Colors.purple,
                    radius: 20,
                    child: const Icon(
                      Icons.store,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Toko',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                        Text(
                          _getOutletName(),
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

            // Pending Status Info (only for pending users)
            if (_isUserPending())
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.orange.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.orange, size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Akun Pending',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.orange,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Text(
                            'Akses terbatas',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.orange,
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
                      onTap: () => _navigateToDashboard(),
                    ),

                    // Show full menu only for approved users
                    if (!_isUserPending()) ...[
                      // Purchasing with dropdown
                      _buildMenuItem(
                        icon: Icons.shopping_bag_outlined,
                        title: 'Purchasing',
                        isActive: _isParentMenuActive('Purchasing'),
                        hasSubmenu: true,
                        isExpanded: isPurchasingExpanded,
                        onTap: _togglePurchasing,
                      ),

                      // Animated Submenu items for Purchasing
                      ClipRect(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                          height: isPurchasingExpanded ? null : 0,
                          child: SizeTransition(
                            sizeFactor: _purchasingAnimation,
                            child: FadeTransition(
                              opacity: _purchasingAnimation,
                              child: Column(
                                children: [
                                  _buildSubmenuItem(
                                    title: 'Direct Purchase',
                                    isActive: _isSubmenuActive(
                                      'Direct Purchase',
                                    ),
                                    onTap: () => _navigateToPage(
                                      '/direct_purchase',
                                      submenuItem: 'Direct Purchase',
                                      parentMenu: 'Purchasing',
                                    ),
                                  ),
                                  _buildSubmenuItem(
                                    title: 'Inbound MTP',
                                    isActive: _isSubmenuActive('Inbound MTP'),
                                    onTap: () => _navigateToPage(
                                      '/inbound_mtp',
                                      submenuItem: 'Inbound MTP',
                                      parentMenu: 'Purchasing',
                                    ),
                                  ),
                                  _buildSubmenuItem(
                                    title: 'GRPO',
                                    isActive: _isSubmenuActive('GRPO'),
                                    onTap: () => _navigateToPage(
                                      '/grpo',
                                      submenuItem: 'GRPO',
                                      parentMenu: 'Purchasing',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),

                      // Stock Management with dropdown
                      _buildMenuItem(
                        icon: Icons.warehouse_outlined,
                        title: 'Stock Management',
                        isActive: _isParentMenuActive('Stock Management'),
                        hasSubmenu: true,
                        isExpanded: isStockManagementExpanded,
                        onTap: _toggleStockManagement,
                      ),

                      // Animated Submenu items for Stock Management
                      ClipRect(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                          height: isStockManagementExpanded ? null : 0,
                          child: SizeTransition(
                            sizeFactor: _stockAnimation,
                            child: FadeTransition(
                              opacity: _stockAnimation,
                              child: Column(
                                children: [
                                  _buildSubmenuItem(
                                    title: 'Transfer Stock',
                                    isActive: _isSubmenuActive(
                                      'Transfer Stock',
                                    ),
                                    onTap: () => _navigateToPage(
                                      '/transfer_stock',
                                      submenuItem: 'Transfer Stock',
                                      parentMenu: 'Stock Management',
                                    ),
                                  ),
                                  _buildSubmenuItem(
                                    title: 'Material Request',
                                    isActive: _isSubmenuActive(
                                      'Material Request',
                                    ),
                                    onTap: () => _navigateToPage(
                                      '/material_request',
                                      submenuItem: 'Material Request',
                                      parentMenu: 'Stock Management',
                                    ),
                                  ),
                                  _buildSubmenuItem(
                                    title: 'Stock Opname',
                                    isActive: _isSubmenuActive('Stock Opname'),
                                    onTap: () => _navigateToPage(
                                      '/stock_opname',
                                      submenuItem: 'Stock Opname',
                                      parentMenu: 'Stock Management',
                                    ),
                                  ),
                                  _buildSubmenuItem(
                                    title: 'Material Calculate',
                                    isActive: _isSubmenuActive(
                                      'Material Calculate',
                                    ),
                                    onTap: () => _navigateToPage(
                                      '/material_calculate',
                                      submenuItem: 'Material Calculate',
                                      parentMenu: 'Stock Management',
                                    ),
                                  ),
                                  _buildSubmenuItem(
                                    title: 'Waste',
                                    isActive: _isSubmenuActive('Waste'),
                                    onTap: () => _navigateToPage(
                                      '/waste',
                                      submenuItem: 'Waste',
                                      parentMenu: 'Stock Management',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),

                      _buildMenuItem(
                        icon: Icons.analytics_outlined,
                        title: 'Inventory Report',
                        isActive: _isMainMenuActive('Inventory Report'),
                        onTap: () => _navigateToPage('/inventory_report'),
                      ),
                    ],

                    const SizedBox(height: 16),

                    // Tools Category
                    const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 8,
                      ),
                      child: Text(
                        'TOOLS',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),

                    _buildMenuItem(
                      icon: Icons.manage_accounts_outlined,
                      title: 'Account & Settings',
                      isActive: _isMainMenuActive('Account & Settings'),
                      onTap: () => _navigateToPage('/account_settings'),
                    ),

                    _buildMenuItem(
                      icon: Icons.support_outlined,
                      title: 'Help',
                      isActive: _isMainMenuActive('Help'),
                      onTap: () {
                        // Placeholder for future implementation
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Help page not implemented yet'),
                          ),
                        );
                      },
                    ),

                    _buildMenuItem(
                      icon: Icons.wifi_find_outlined,
                      title: 'API Test',
                      isActive: _isMainMenuActive('API Test'),
                      onTap: () => _navigateToPage('/api_test'),
                    ),

                    const SizedBox(height: 16),

                    // Logout button
                    _buildMenuItem(
                      icon: Icons.logout_outlined,
                      title: 'Logout',
                      isActive: false,
                      textColor: Colors.red[600],
                      iconColor: Colors.red[600],
                      onTap: () {
                        _showLogoutDialog();
                      },
                    ),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),

            // User Profile - Fixed at bottom
            Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Theme.of(context).primaryColor,
                    radius: 18,
                    backgroundImage:
                        _userData != null &&
                            _userData!['profile_picture'] != null &&
                            (_userData!['profile_picture'] as String).isNotEmpty
                        ? NetworkImage(_userData!['profile_picture'])
                        : null,
                    child:
                        _userData != null &&
                            (_userData!['profile_picture'] == null ||
                                (_userData!['profile_picture'] as String)
                                    .isEmpty)
                        ? Text(
                            _getInitials(_userData!['name'] ?? ''),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _getUserName(),
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        Row(
                          children: [
                            Text(
                              _userData != null
                                  ? _userData!['position'] ?? 'Position'
                                  : 'Position',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                            if (_isUserPending()) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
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
    final rootContext = context; // Simpan context root di sini
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return LayoutBuilder(
          builder: (context, constraints) {
            // Determine device type based on screen width
            final screenWidth = constraints.maxWidth;
            final isMobile = screenWidth < 600;
            final isTablet = screenWidth >= 600 && screenWidth < 1024;
            final isDesktop = screenWidth >= 1024;

            // Responsive values
            final dialogWidth = isMobile
                ? screenWidth * 0.9
                : isTablet
                ? 400.0
                : 450.0;

            final iconSize = isMobile
                ? 70.0
                : isTablet
                ? 75.0
                : 80.0;
            final iconInnerSize = isMobile
                ? 35.0
                : isTablet
                ? 37.0
                : 40.0;
            final titleFontSize = isMobile
                ? 20.0
                : isTablet
                ? 21.0
                : 22.0;
            final contentFontSize = isMobile
                ? 14.0
                : isTablet
                ? 15.0
                : 16.0;
            final buttonHeight = isMobile
                ? 45.0
                : isTablet
                ? 48.0
                : 50.0;
            final buttonFontSize = isMobile
                ? 14.0
                : isTablet
                ? 15.0
                : 16.0;
            final padding = isMobile
                ? 20.0
                : isTablet
                ? 22.0
                : 24.0;
            final borderRadius = isMobile
                ? 16.0
                : isTablet
                ? 18.0
                : 20.0;
            final buttonBorderRadius = isMobile
                ? 10.0
                : isTablet
                ? 11.0
                : 12.0;

            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(borderRadius),
              ),
              elevation: 16,
              child: Container(
                width: dialogWidth,
                constraints: BoxConstraints(
                  maxWidth: dialogWidth,
                  maxHeight: isMobile
                      ? constraints.maxHeight * 0.8
                      : double.infinity,
                ),
                padding: EdgeInsets.all(padding),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(borderRadius),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Colors.white, Colors.grey.shade50],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: isMobile ? 15 : 20,
                      offset: Offset(0, isMobile ? 8 : 10),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Icon dengan animasi
                    Container(
                      width: iconSize,
                      height: iconSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [Colors.red.shade400, Colors.red.shade600],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.red.withOpacity(0.3),
                            blurRadius: isMobile ? 12 : 15,
                            offset: Offset(0, isMobile ? 4 : 5),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.logout_rounded,
                        color: Colors.white,
                        size: iconInnerSize,
                      ),
                    ),
                    SizedBox(
                      height: isMobile
                          ? 20
                          : isTablet
                          ? 22
                          : 24,
                    ),

                    // Title
                    Text(
                      'Konfirmasi Logout',
                      style: TextStyle(
                        fontSize: titleFontSize,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF2D3748),
                        letterSpacing: 0.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: isMobile ? 10 : 12),

                    // Content
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: isMobile ? 8.0 : 0.0,
                      ),
                      child: Text(
                        'Apakah Anda yakin ingin keluar dari aplikasi?',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: contentFontSize,
                          color: Colors.grey.shade600,
                          height: 1.5,
                        ),
                      ),
                    ),
                    SizedBox(
                      height: isMobile
                          ? 28
                          : isTablet
                          ? 30
                          : 32,
                    ),

                    // Action buttons
                    isMobile
                        ? Column(
                            children: [
                              // Cancel button (full width on mobile)
                              SizedBox(
                                width: double.infinity,
                                height: buttonHeight,
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(
                                      buttonBorderRadius,
                                    ),
                                    border: Border.all(
                                      color: Colors.grey.shade300,
                                      width: 1.5,
                                    ),
                                  ),
                                  child: Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(
                                        buttonBorderRadius,
                                      ),
                                      onTap: () => Navigator.of(context).pop(),
                                      child: Center(
                                        child: Text(
                                          'Batal',
                                          style: TextStyle(
                                            fontSize: buttonFontSize,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.grey.shade700,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),

                              // Logout button (full width on mobile)
                              SizedBox(
                                width: double.infinity,
                                height: buttonHeight,
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(
                                      buttonBorderRadius,
                                    ),
                                    gradient: LinearGradient(
                                      colors: [
                                        Colors.red.shade500,
                                        Colors.red.shade600,
                                      ],
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.red.withOpacity(0.3),
                                        blurRadius: 8,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(
                                        buttonBorderRadius,
                                      ),
                                      onTap: () => _handleLogout(rootContext),
                                      child: Center(
                                        child: Text(
                                          'Logout',
                                          style: TextStyle(
                                            fontSize: buttonFontSize,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          )
                        : Row(
                            children: [
                              // Cancel button (side by side on tablet/desktop)
                              Expanded(
                                child: Container(
                                  height: buttonHeight,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(
                                      buttonBorderRadius,
                                    ),
                                    border: Border.all(
                                      color: Colors.grey.shade300,
                                      width: 1.5,
                                    ),
                                  ),
                                  child: Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(
                                        buttonBorderRadius,
                                      ),
                                      onTap: () => Navigator.of(context).pop(),
                                      child: Center(
                                        child: Text(
                                          'Batal',
                                          style: TextStyle(
                                            fontSize: buttonFontSize,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.grey.shade700,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(width: isMobile ? 12 : 16),

                              // Logout button
                              Expanded(
                                child: Container(
                                  height: buttonHeight,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(
                                      buttonBorderRadius,
                                    ),
                                    gradient: LinearGradient(
                                      colors: [
                                        Colors.red.shade500,
                                        Colors.red.shade600,
                                      ],
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.red.withOpacity(0.3),
                                        blurRadius: 8,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(
                                        buttonBorderRadius,
                                      ),
                                      onTap: () => _handleLogout(rootContext),
                                      child: Center(
                                        child: Text(
                                          'Logout',
                                          style: TextStyle(
                                            fontSize: buttonFontSize,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _handleLogout(BuildContext rootContext) async {
    Navigator.of(rootContext).pop();

    // Show loading indicator
    showDialog(
      context: rootContext,
      barrierDismissible: false,
      builder: (context) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final isMobile = constraints.maxWidth < 600;
            final loadingSize = isMobile ? 24.0 : 28.0;
            final fontSize = isMobile ? 14.0 : 16.0;
            final padding = isMobile ? 16.0 : 20.0;

            return Center(
              child: Container(
                padding: EdgeInsets.all(padding),
                margin: EdgeInsets.symmetric(horizontal: isMobile ? 32 : 0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: loadingSize,
                      height: loadingSize,
                      child: const CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Color(0xFFD23F8D),
                        ),
                        strokeWidth: 3,
                      ),
                    ),
                    SizedBox(height: isMobile ? 12 : 16),
                    Text(
                      'Logging out...',
                      style: TextStyle(
                        color: Colors.grey.shade700,
                        fontSize: fontSize,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    final success = await _logoutUser();

    // Close loading dialog
    if (mounted) {
      Navigator.of(rootContext).pop();
    }

    if (success && mounted) {
      // Gunakan rootContext di sini!
      Navigator.of(
        rootContext,
        rootNavigator: true,
      ).pushNamedAndRemoveUntil('/login', (route) => false);
    } else if (mounted) {
      ScaffoldMessenger.of(rootContext).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.error_outline, color: Colors.white),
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
      final result = await authService.getUser();

      if (result['success'] == true && result['data'] != null) {
        setState(() {
          _userData = result['data'];
          _userStatus = result['data']['status'] ?? 'approved';
        });
      } else {
        // Fallback ke data dari SharedPreferences jika API gagal
        final prefs = await SharedPreferences.getInstance();
        final userString = prefs.getString('user');
        final profilePicture = prefs.getString('profile_picture');
        final position = prefs.getString('position');

        setState(() {
          if (userString != null) {
            _userData = json.decode(userString);
            _userStatus = _userData!['status'] ?? 'approved';

            // Ambil profile_picture dari SharedPreferences jika ada, jika tidak fallback ke user
            if (profilePicture != null && profilePicture.isNotEmpty) {
              _userData!['profile_picture'] = profilePicture;
            } else if (_userData!['profile_picture'] == null &&
                _userData!['user']?['profile_picture'] != null) {
              _userData!['profile_picture'] =
                  _userData!['user']['profile_picture'];
            }

            // Ambil posisi dari SharedPreferences jika ada, jika tidak fallback ke user
            if (position != null && position.isNotEmpty) {
              _userData!['position'] = position;
            } else if (_userData!['position'] == null &&
                _userData!['user']?['position'] != null) {
              _userData!['position'] = _userData!['user']['position'];
            }
          }
        });
      }
    } catch (e) {
      print('Error loading user data: $e');
      // Fallback ke data dari SharedPreferences jika terjadi error
      final prefs = await SharedPreferences.getInstance();
      final userString = prefs.getString('user');

      if (userString != null) {
        setState(() {
          _userData = json.decode(userString);
          _userStatus = _userData!['status'] ?? 'approved';
        });
      }
    }
  }

  String _getOutletName() {
    String outletName = '';

    if (_userData != null) {
      // Cek outlet_name dari response API
      if (_userData!['outlet_name'] != null &&
          _userData!['outlet_name'].toString().isNotEmpty) {
        outletName = _userData!['outlet_name'];
      }
      // Cek dari nested user object
      else if (_userData!['user'] != null &&
          _userData!['user']['outlet'] != null &&
          _userData!['user']['outlet']['name'] != null) {
        outletName = _userData!['user']['outlet']['name'];
      }
      // Cek dari outlet object langsung
      else if (_userData!['outlet'] != null &&
          _userData!['outlet']['name'] != null) {
        outletName = _userData!['outlet']['name'];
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
    bool hasSubmenu = false,
    bool isExpanded = false,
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
                if (hasSubmenu)
                  AnimatedRotation(
                    turns: isExpanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 300),
                    child: Icon(
                      Icons.keyboard_arrow_down,
                      size: 18,
                      color: isActive ? Colors.pink : Colors.grey[600],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSubmenuItem({
    required String title,
    bool isActive = false,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(left: 48, right: 16, top: 2, bottom: 2),
      decoration: BoxDecoration(
        color: isActive ? Colors.pink.withOpacity(0.1) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: isActive ? Colors.pink : Colors.grey[400],
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      color: isActive ? Colors.pink : Colors.black87,
                      fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                      fontSize: 13,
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
    if (name.isEmpty) return '';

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
    if (_userData == null) return 'User';
    // Cek struktur data, fallback ke field yang benar
    if (_userData!['name'] != null &&
        (_userData!['name'] as String).isNotEmpty) {
      return _userData!['name'];
    }
    if (_userData!['user'] != null && _userData!['user']['name'] != null) {
      return _userData!['user']['name'];
    }
    return 'User';
  }

  // Check if user is pending
  bool _isUserPending() {
    return _userStatus == 'pending';
  }

  // Navigate to appropriate dashboard based on user status
  Future<void> _navigateToDashboard() async {
    if (_isUserPending()) {
      // For pending users, navigate to guest dashboard
      await _navigateToPage('/guest_dashboard');
    } else {
      // For approved users, navigate to regular dashboard
      await _navigateToPage('/dashboard');
    }
  }
}
