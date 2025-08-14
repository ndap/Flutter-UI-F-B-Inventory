import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:async'; // Added for Timer
import '../../../services/auth_service.dart';
import '../../../services/user_service.dart';
import '../../services/Profile_service.dart';
import '../Profilewidget.dart';
import '../../../utils/navigation_helper.dart';

class Sidebar extends StatefulWidget {
  final String? currentRoute;
  final VoidCallback? onNavigate;

  const Sidebar({super.key, this.currentRoute, this.onNavigate});

  @override
  State<Sidebar> createState() => _SidebarState();
}


class _SidebarState extends State<Sidebar> with TickerProviderStateMixin, ProfileImageListenerMixin, NavigationOptimizer {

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
    _initializeServices();
  }

  Future<void> _initializeServices() async {
    // Load initial user data
    await _loadUserData();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // _loadUserData() sudah dipanggil di _initializeServices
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
      case '/admin_settings':
        activeMenuItem = 'Admin Settings';
        break;
      case '/approve_user':
        activeMenuItem = 'Admin Settings';
        break;
      case '/manage_position':
        activeMenuItem = 'Admin Settings';
        break;
      case '/manage_role':
        activeMenuItem = 'Admin Settings';
        break;
      case '/inventory_report':
        activeMenuItem = 'Inventory Report';
        break;
      case '/help':
        activeMenuItem = 'Help';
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
    if (!mounted) return;

    final String? currentRoute = ModalRoute.of(context)?.settings.name ?? widget.currentRoute;
    if (currentRoute == route) return;

    await navigateOptimized(
      route,
      onStateUpdate: () {
        if (parentMenu != null) {
          activeMenuItem = parentMenu;
          if (submenuItem != null) {
            activeSubmenuItem = submenuItem;
            if (parentMenu == 'Purchasing') {
              isPurchasingExpanded = true;
              _scheduleAnimation(() => _purchasingController.forward());
              if (isStockManagementExpanded) {
                isStockManagementExpanded = false;
                _scheduleAnimation(() => _stockController.reverse());
              }
            } else if (parentMenu == 'Stock Management') {
              isStockManagementExpanded = true;
              _scheduleAnimation(() => _stockController.forward());
              if (isPurchasingExpanded) {
                isPurchasingExpanded = false;
                _scheduleAnimation(() => _purchasingController.reverse());
              }
            }
          }
        } else {
          activeSubmenuItem = null;
          switch (route) {
            case '/dashboard':
            case '/guest_dashboard':
              activeMenuItem = 'Dashboard';
              break;
            case '/account_settings':
              activeMenuItem = 'Account & Settings';
              break;
            case '/admin_settings':
              activeMenuItem = 'Admin Settings';
              break;
            case '/inventory_report':
              activeMenuItem = 'Inventory Report';
              break;
            case '/help':
              activeMenuItem = 'Help';
              break;
          }
          isPurchasingExpanded = false;
          isStockManagementExpanded = false;
          _scheduleAnimation(() {
            _purchasingController.reverse();
            _stockController.reverse();
          });
        }
      },
      fallbackRoute: parentMenu == null ? '/dashboard' : '/dashboard',
      onNavigationComplete: widget.onNavigate,
    );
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
                                  isActive: _isSubmenuActive('Direct Purchase'),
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
                                  isActive: _isSubmenuActive('Transfer Stock'),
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
                      icon: Icons.settings_outlined,
                      title: 'Admin Settings',
                      isActive: _isMainMenuActive('Admin Settings'),
                      onTap: () => _navigateToPage('/admin_settings'),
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
                  // Profile Image menggunakan ProfileImageWidget yang baru
                  ProfileImageBuilder.sidebar(
                    radius: 18,
                    imagePath: currentProfileImage,
                    fallbackInitials: _getInitials(_getUserName()),
                    backgroundColor: Theme.of(context).primaryColor,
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
                          overflow: TextOverflow.ellipsis,
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                _getUserPosition(),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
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
      // Show success dialog
      await _showLogoutSuccessDialog(rootContext);
      
      // Navigate to login after success dialog
      if (mounted) {
        Navigator.of(
          rootContext,
          rootNavigator: true,
        ).pushNamedAndRemoveUntil('/login', (route) => false);
      }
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
      final result = await AuthService().logout();
      return result['success'] == true; // Check if logout was successful
    } catch (e) {
      debugPrint('Logout error in sidebar: $e');
      return false; // Logout failed
    }
  }

  Future<void> _showLogoutSuccessDialog(BuildContext rootContext) async {
    return showDialog(
      context: rootContext,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final screenWidth = constraints.maxWidth;
            final isMobile = screenWidth < 600;
            final isTablet = screenWidth >= 600 && screenWidth < 1024;

            final dialogWidth = isMobile
                ? screenWidth * 0.9
                : isTablet
                ? 400.0
                : 450.0;

            final iconSize = isMobile ? 70.0 : 80.0;
            final iconInnerSize = isMobile ? 35.0 : 40.0;
            final titleFontSize = isMobile ? 20.0 : 22.0;
            final contentFontSize = isMobile ? 14.0 : 16.0;
            final buttonHeight = isMobile ? 45.0 : 50.0;
            final buttonFontSize = isMobile ? 14.0 : 16.0;
            final buttonBorderRadius = isMobile ? 8.0 : 10.0;

            return Center(
              child: Container(
                width: dialogWidth,
                margin: EdgeInsets.symmetric(
                  horizontal: isMobile ? 16.0 : 0.0,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Padding(
                  padding: EdgeInsets.all(isMobile ? 20.0 : 24.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Success Icon
                      Container(
                        width: iconSize,
                        height: iconSize,
                        decoration: BoxDecoration(
                          color: Colors.green.shade50,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.green.shade200,
                            width: 2,
                          ),
                        ),
                        child: Icon(
                          Icons.check_circle,
                          size: iconInnerSize,
                          color: Colors.green.shade600,
                        ),
                      ),
                      SizedBox(height: isMobile ? 16 : 20),

                      // Title
                      Text(
                        'Logout Berhasil',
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
                          'Anda telah berhasil keluar dari aplikasi. Terima kasih telah menggunakan HAUS Inventory.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: contentFontSize,
                            color: Colors.grey.shade600,
                            height: 1.5,
                          ),
                        ),
                      ),
                      SizedBox(height: isMobile ? 28 : 32),

                      // OK Button
                      Container(
                        width: double.infinity,
                        height: buttonHeight,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF4CAF50), Color(0xFF45A049)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(buttonBorderRadius),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.green.withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(buttonBorderRadius),
                            onTap: () => Navigator.of(context).pop(),
                            child: Center(
                              child: Text(
                                'OK',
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
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _loadUserData() async {
    try {
      // Coba ambil data terbaru dari API
      final authService = AuthService();
      final result = await authService.getUser();

      if (result['success'] == true && result['data'] != null) {
        setState(() {
          _userData = result['data'];
        });
        print('Sidebar: User data loaded from API');
      } else {
        // Fallback ke data dari SharedPreferences jika API gagal
        final prefs = await SharedPreferences.getInstance();
        final userString = prefs.getString('user');

        setState(() {
          if (userString != null) {
            _userData = json.decode(userString);
            print('Sidebar: User data loaded from SharedPreferences');
          }
        });
      }
      
      // Setelah load data, start listening untuk updates
      // _updateService.startListening() sudah dipanggil di _initializeServices
    } catch (e) {
      print('Error loading user data: $e');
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



  // Method untuk mendapatkan inisial dari nama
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

  // Method untuk mendapatkan nama user yang konsisten
  String _getUserName() {
    if (_userData == null) return 'User';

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

    return 'User';
  }

  // Method untuk mendapatkan posisi user yang konsisten
  String _getUserPosition() {
    if (_userData == null) return 'Position';

    // Cek struktur data dari API response - position adalah object
    if (_userData!['position'] != null) {
      if (_userData!['position'] is Map) {
        // Position adalah object dengan field position_name
        final positionObj = _userData!['position'] as Map<String, dynamic>;
        if (positionObj['position_name'] != null) {
          return positionObj['position_name'] as String;
        }
      } else if (_userData!['position'] is String) {
        // Position adalah string langsung
        return _userData!['position'] as String;
      }
    }

    // Cek dari nested data jika ada
    if (_userData!['data'] != null && _userData!['data']['position'] != null) {
      if (_userData!['data']['position'] is Map) {
        final positionObj =
            _userData!['data']['position'] as Map<String, dynamic>;
        if (positionObj['position_name'] != null) {
          return positionObj['position_name'] as String;
        }
      } else if (_userData!['data']['position'] is String) {
        return _userData!['data']['position'] as String;
      }
    }

    return 'Position';
  }

  // Navigate to dashboard
  Future<void> _navigateToDashboard() async {
    await _navigateToPage('/dashboard');
  }
}
