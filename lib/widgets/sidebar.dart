import 'package:flutter/material.dart';
import '../services/profile_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../services/auth_service.dart';
import '../services/user_service.dart';
import 'profile_widget.dart';
import '../utils/navigation_helper.dart';

class Sidebar extends StatefulWidget {
  final String? currentRoute;
  final VoidCallback? onNavigate;

  const Sidebar({super.key, this.currentRoute, this.onNavigate});

  @override
  State<Sidebar> createState() => _SidebarState();
}

class _SidebarState extends State<Sidebar>
    with TickerProviderStateMixin, ProfileImageListenerMixin, NavigationOptimizer {
  
  // Menu state
  bool isPurchasingExpanded = false;
  bool isStockManagementExpanded = false;
  String activeMenuItem = '';
  String? activeSubmenuItem;

  // Animation controllers
  late AnimationController _purchasingController;
  late AnimationController _stockController;
  late Animation<double> _purchasingAnimation;
  late Animation<double> _stockAnimation;

  // User data
  Map<String, dynamic>? _userData;

  @override
  void initState() {
    super.initState();
    initProfileImageListener(() {
      // Trigger rebuild when profile image changes
      if (mounted) {
        debugPrint('Sidebar: Profile image changed, triggering rebuild');
        setState(() {});
        // Also reload user data to ensure consistency
        _loadUserData();
      }
    });
    _initializeAnimations();
    _setActiveMenuFromRoute();
    _loadUserData();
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
    disposeProfileImageListener();
    _purchasingController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  void _initializeAnimations() {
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
  }

  void _setActiveMenuFromRoute() {
    String currentRoute = widget.currentRoute ?? '/dashboard';
    
    if (widget.currentRoute == null && mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          final route = ModalRoute.of(context)?.settings.name;
          if (route != null && route != currentRoute) {
            setState(() => _updateActiveStatesForRoute(route));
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

    // Define route mappings
    final Map<String, Map<String, dynamic>> routeConfig = {
      '/dashboard': {'menu': 'Dashboard'},
      '/direct_purchase': {'menu': 'Purchasing', 'submenu': 'Direct Purchase'},
      '/grpo': {'menu': 'Purchasing', 'submenu': 'GRPO'},
      '/inbound_mtp': {'menu': 'Purchasing', 'submenu': 'Inbound MTP'},
      '/transfer_stock': {'menu': 'Stock Management', 'submenu': 'Transfer Stock'},
      '/material_request': {'menu': 'Stock Management', 'submenu': 'Material Request'},
      '/stock_opname': {'menu': 'Stock Management', 'submenu': 'Stock Opname'},
      '/waste': {'menu': 'Stock Management', 'submenu': 'Waste'},
      '/material_calculate': {'menu': 'Stock Management', 'submenu': 'Material Calculate'},
      '/account_settings': {'menu': 'Account & Settings'},
      '/admin_settings': {'menu': 'Admin Settings'},
      '/approve_user': {'menu': 'Admin Settings'},
      '/manage_position': {'menu': 'Admin Settings'},
      '/manage_role': {'menu': 'Admin Settings'},
      '/inventory_report': {'menu': 'Inventory Report'},
      '/help': {'menu': 'Help'},
    };

    final config = routeConfig[currentRoute] ?? {'menu': 'Dashboard'};
    activeMenuItem = config['menu'] ?? 'Dashboard';
    activeSubmenuItem = config['submenu'];

    // Handle submenu expansion
    if (activeMenuItem == 'Purchasing' && activeSubmenuItem != null) {
      isPurchasingExpanded = true;
      _scheduleAnimation(() => _purchasingController.forward());
    } else if (activeMenuItem == 'Stock Management' && activeSubmenuItem != null) {
      isStockManagementExpanded = true;
      _scheduleAnimation(() => _stockController.forward());
    }
  }

  void _scheduleAnimation(VoidCallback animationCallback) {
    if (mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) animationCallback();
      });
    }
  }

  Future<void> _navigateToPage(String route, {String? submenuItem, String? parentMenu}) async {
    if (!mounted || ModalRoute.of(context)?.settings.name == route) return;

    await navigateOptimized(
      route,
      onStateUpdate: () => _updateNavigationState(route, submenuItem, parentMenu),
      fallbackRoute: '/dashboard',
      onNavigationComplete: widget.onNavigate,
    );
  }

  void _updateNavigationState(String route, String? submenuItem, String? parentMenu) {
    if (parentMenu != null) {
      activeMenuItem = parentMenu;
      activeSubmenuItem = submenuItem;
      _handleMenuExpansion(parentMenu);
    } else {
      activeSubmenuItem = null;
      _setMainMenuActive(route);
      _collapseAllMenus();
    }
  }

  void _handleMenuExpansion(String parentMenu) {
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

  void _setMainMenuActive(String route) {
    final mainMenuMap = {
      '/dashboard': 'Dashboard',
      '/account_settings': 'Account & Settings',
      '/admin_settings': 'Admin Settings',
      '/inventory_report': 'Inventory Report',
      '/help': 'Help',
    };
    activeMenuItem = mainMenuMap[route] ?? '';
  }

  void _collapseAllMenus() {
    isPurchasingExpanded = false;
    isStockManagementExpanded = false;
    _scheduleAnimation(() {
      _purchasingController.reverse();
      _stockController.reverse();
    });
  }

  void _togglePurchasing() {
    if (!mounted) return;
    setState(() {
      isPurchasingExpanded = !isPurchasingExpanded;
      if (isPurchasingExpanded) {
        activeMenuItem = 'Purchasing';
        _scheduleAnimation(() => _purchasingController.forward());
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

  bool _isMainMenuActive(String menuTitle) => 
    activeMenuItem == menuTitle && activeSubmenuItem == null;

  bool _isSubmenuActive(String submenuTitle) => 
    activeSubmenuItem == submenuTitle;

  bool _isParentMenuActive(String menuTitle) => 
    activeMenuItem == menuTitle;

  Future<void> _loadUserData() async {
    try {
      final authService = AuthService();
      final result = await authService.getCurrentUser();

      if (result?['success'] == true && result?['data'] != null) {
        if (mounted) {
          setState(() => _userData = result['data']);
          
          // Update profile image manager with the latest data
          final photoProfile = result['data']['photo_profile'];
          if (photoProfile != null) {
            ProfileImageManager().updateProfileImage(photoProfile);
          }
        }
      } else {
        await _loadUserDataFromPrefs();
      }
    } catch (e) {
      debugPrint('Error loading user data: $e');
      await _loadUserDataFromPrefs();
    }
  }

  Future<void> _loadUserDataFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final userString = prefs.getString('user');
    
    if (userString != null && mounted) {
      final userData = json.decode(userString);
      setState(() => _userData = userData);
      
      // Update profile image manager with data from SharedPreferences
      final photoProfile = userData['photo_profile'];
      if (photoProfile != null) {
        ProfileImageManager().updateProfileImage(photoProfile);
      }
    }
  }

  String _getOutletName() {
    if (_userData == null) return 'HAUS';

    final storeLocation = _userData!['store_location'] ?? 
                         _userData!['data']?['store_location'];
    
    if (storeLocation is Map && storeLocation['store_name'] != null) {
      return storeLocation['store_name'];
    }
    if (storeLocation is String && storeLocation.isNotEmpty) {
      return storeLocation;
    }
    
    return 'HAUS';
  }

  String _getUserName() {
    if (_userData == null) return 'User';
    
    return _userData!['full_name']?.toString().isNotEmpty == true 
      ? _userData!['full_name'] 
      : _userData!['data']?['full_name'] ?? 
        _userData!['name'] ?? 
        'User';
  }

  String _getUserPosition() {
    if (_userData == null) return 'Position';

    final position = _userData!['position'] ?? _userData!['data']?['position'];
    
    if (position is Map && position['position_name'] != null) {
      return position['position_name'];
    }
    if (position is String && position.isNotEmpty) {
      return position;
    }
    
    return 'Position';
  }

  String _getInitials(String name) {
    if (name.isEmpty) return '';
    
    final nameParts = name.split(' ').where((part) => part.isNotEmpty).toList();
    String initials = '';
    
    if (nameParts.isNotEmpty) {
      initials += nameParts[0][0];
      if (nameParts.length > 1) {
        initials += nameParts.last[0];
      }
    }
    
    return initials.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        width: 260,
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
            _buildHeader(),
            _buildStoreInfo(),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildGeneralSection(),
                    _buildToolsSection(),
                    _buildLogoutButton(),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
            _buildUserProfile(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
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
    );
  }

  Widget _buildStoreInfo() {
    return Container(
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
            child: const Icon(Icons.store, color: Colors.white, size: 20),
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
    );
  }

  Widget _buildGeneralSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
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
        _buildMenuItem(
          icon: Icons.grid_view_rounded,
          title: 'Dashboard',
          isActive: _isMainMenuActive('Dashboard'),
          onTap: () => _navigateToPage('/dashboard'),
        ),
        _buildPurchasingMenu(),
        _buildStockManagementMenu(),
        _buildMenuItem(
          icon: Icons.analytics_outlined,
          title: 'Inventory Report',
          isActive: _isMainMenuActive('Inventory Report'),
          onTap: () => _navigateToPage('/inventory_report'),
        ),
      ],
    );
  }

  Widget _buildPurchasingMenu() {
    return Column(
      children: [
        _buildMenuItem(
          icon: Icons.shopping_bag_outlined,
          title: 'Purchasing',
          isActive: _isParentMenuActive('Purchasing'),
          hasSubmenu: true,
          isExpanded: isPurchasingExpanded,
          onTap: _togglePurchasing,
        ),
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
      ],
    );
  }

  Widget _buildStockManagementMenu() {
    return Column(
      children: [
        _buildMenuItem(
          icon: Icons.warehouse_outlined,
          title: 'Stock Management',
          isActive: _isParentMenuActive('Stock Management'),
          hasSubmenu: true,
          isExpanded: isStockManagementExpanded,
          onTap: _toggleStockManagement,
        ),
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
                      isActive: _isSubmenuActive('Material Request'),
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
                      isActive: _isSubmenuActive('Material Calculate'),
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
      ],
    );
  }

  Widget _buildToolsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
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
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Help page not implemented yet'),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildLogoutButton() {
    return Column(
      children: [
        const SizedBox(height: 16),
        _buildMenuItem(
          icon: Icons.logout_outlined,
          title: 'Logout',
          isActive: false,
          textColor: Colors.red[600],
          iconColor: Colors.red[600],
          onTap: _showLogoutDialog,
        ),
      ],
    );
  }

  Widget _buildUserProfile() {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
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
                Text(
                  _getUserPosition(),
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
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
                  color: iconColor ?? (isActive ? Colors.pink : Colors.grey[600]),
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      color: textColor ?? (isActive ? Colors.pink : Colors.black87),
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

  void _showLogoutDialog() {
    final rootContext = context;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final screenWidth = constraints.maxWidth;
            final isMobile = screenWidth < 600;
            final isTablet = screenWidth >= 600 && screenWidth < 1024;

            final dialogWidth = isMobile ? screenWidth * 0.9 : isTablet ? 400.0 : 450.0;
            final iconSize = isMobile ? 70.0 : isTablet ? 75.0 : 80.0;
            final iconInnerSize = isMobile ? 35.0 : isTablet ? 37.0 : 40.0;
            final titleFontSize = isMobile ? 20.0 : isTablet ? 21.0 : 22.0;
            final contentFontSize = isMobile ? 14.0 : isTablet ? 15.0 : 16.0;
            final buttonHeight = isMobile ? 45.0 : isTablet ? 48.0 : 50.0;
            final buttonFontSize = isMobile ? 14.0 : isTablet ? 15.0 : 16.0;
            final padding = isMobile ? 20.0 : isTablet ? 22.0 : 24.0;
            final borderRadius = isMobile ? 16.0 : isTablet ? 18.0 : 20.0;
            final buttonBorderRadius = isMobile ? 10.0 : isTablet ? 11.0 : 12.0;

            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(borderRadius),
              ),
              elevation: 16,
              child: Container(
                width: dialogWidth,
                constraints: BoxConstraints(
                  maxWidth: dialogWidth,
                  maxHeight: isMobile ? constraints.maxHeight * 0.8 : double.infinity,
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
                    SizedBox(height: isMobile ? 20 : isTablet ? 22 : 24),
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
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: isMobile ? 8.0 : 0.0),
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
                    SizedBox(height: isMobile ? 28 : isTablet ? 30 : 32),
                    isMobile
                        ? Column(
                            children: [
                              _buildDialogButton(
                                text: 'Batal',
                                width: double.infinity,
                                height: buttonHeight,
                                borderRadius: buttonBorderRadius,
                                fontSize: buttonFontSize,
                                isPrimary: false,
                                onTap: () => Navigator.of(context).pop(),
                              ),
                              const SizedBox(height: 12),
                              _buildDialogButton(
                                text: 'Logout',
                                width: double.infinity,
                                height: buttonHeight,
                                borderRadius: buttonBorderRadius,
                                fontSize: buttonFontSize,
                                isPrimary: true,
                                onTap: () => _handleLogout(rootContext),
                              ),
                            ],
                          )
                        : Row(
                            children: [
                              Expanded(
                                child: _buildDialogButton(
                                  text: 'Batal',
                                  height: buttonHeight,
                                  borderRadius: buttonBorderRadius,
                                  fontSize: buttonFontSize,
                                  isPrimary: false,
                                  onTap: () => Navigator.of(context).pop(),
                                ),
                              ),
                              SizedBox(width: isMobile ? 12 : 16),
                              Expanded(
                                child: _buildDialogButton(
                                  text: 'Logout',
                                  height: buttonHeight,
                                  borderRadius: buttonBorderRadius,
                                  fontSize: buttonFontSize,
                                  isPrimary: true,
                                  onTap: () => _handleLogout(rootContext),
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

  Widget _buildDialogButton({
    required String text,
    double? width,
    required double height,
    required double borderRadius,
    required double fontSize,
    required bool isPrimary,
    required VoidCallback onTap,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        gradient: isPrimary
            ? LinearGradient(colors: [Colors.red.shade500, Colors.red.shade600])
            : null,
        border: isPrimary ? null : Border.all(color: Colors.grey.shade300, width: 1.5),
        boxShadow: isPrimary
            ? [
                BoxShadow(
                  color: Colors.red.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(borderRadius),
          onTap: onTap,
          child: Center(
            child: Text(
              text,
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.w600,
                color: isPrimary ? Colors.white : Colors.grey.shade700,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleLogout(BuildContext rootContext) async {
    Navigator.of(rootContext).pop();
    
    _showLoadingDialog(rootContext);
    
    final success = await _logoutUser();
    
    if (mounted) Navigator.of(rootContext).pop();

    if (success && mounted) {
      await _showLogoutSuccessDialog(rootContext);
      if (mounted) {
        Navigator.of(rootContext, rootNavigator: true)
            .pushNamedAndRemoveUntil('/login', (route) => false);
      }
    } else if (mounted) {
      _showErrorSnackBar(rootContext);
    }
  }

  void _showLoadingDialog(BuildContext rootContext) {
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
                        valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFD23F8D)),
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
  }

  void _showErrorSnackBar(BuildContext rootContext) {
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  Future<bool> _logoutUser() async {
    try {
      final result = await AuthService().logout();
      return result['success'] == true;
    } catch (e) {
      debugPrint('Logout error in sidebar: $e');
      return false;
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

            final dialogWidth = isMobile ? screenWidth * 0.9 : isTablet ? 400.0 : 450.0;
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
                margin: EdgeInsets.symmetric(horizontal: isMobile ? 16.0 : 0.0),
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
                      Container(
                        width: iconSize,
                        height: iconSize,
                        decoration: BoxDecoration(
                          color: Colors.green.shade50,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.green.shade200, width: 2),
                        ),
                        child: Icon(
                          Icons.check_circle,
                          size: iconInnerSize,
                          color: Colors.green.shade600,
                        ),
                      ),
                      SizedBox(height: isMobile ? 16 : 20),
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
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: isMobile ? 8.0 : 0.0),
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
}