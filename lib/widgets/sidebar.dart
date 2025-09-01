import 'package:flutter/material.dart';
import '../services/profile_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../services/auth_service.dart';
import '../services/user_service.dart';
import 'profile_widget.dart';
import '../utils/navigation_helper.dart';
import '../config/theme_config.dart';
import 'dart:collection';

// Performance optimization: Cache for frequently accessed data
class _SidebarCache {
  static final Map<String, dynamic> _cache = HashMap();
  static const int _maxCacheSize = 100;
  static const Duration _cacheExpiry = Duration(minutes: 5);
  static final Map<String, DateTime> _cacheTimestamps = HashMap();

  static T? get<T>(String key) {
    if (_cache.containsKey(key)) {
      final timestamp = _cacheTimestamps[key];
      if (timestamp != null &&
          DateTime.now().difference(timestamp) < _cacheExpiry) {
        return _cache[key] as T?;
      } else {
        _remove(key);
      }
    }
    return null;
  }

  static void set(String key, dynamic value) {
    if (_cache.length >= _maxCacheSize) {
      _evictOldest();
    }
    _cache[key] = value;
    _cacheTimestamps[key] = DateTime.now();
  }

  static void _remove(String key) {
    _cache.remove(key);
    _cacheTimestamps.remove(key);
  }

  static void _evictOldest() {
    if (_cacheTimestamps.isEmpty) return;

    String? oldestKey;
    DateTime? oldestTime;

    for (final entry in _cacheTimestamps.entries) {
      if (oldestTime == null || entry.value.isBefore(oldestTime)) {
        oldestTime = entry.value;
        oldestKey = entry.key;
      }
    }

    if (oldestKey != null) {
      _remove(oldestKey);
    }
  }

  static void clear() {
    _cache.clear();
    _cacheTimestamps.clear();
  }
}

class Sidebar extends StatefulWidget {
  final String? currentRoute;
  final VoidCallback? onNavigate;

  const Sidebar({super.key, this.currentRoute, this.onNavigate});

  @override
  State<Sidebar> createState() => _SidebarState();
}

class _SidebarState extends State<Sidebar>
    with
        TickerProviderStateMixin,
        ProfileImageListenerMixin,
        UserDataListenerMixin,
        NavigationOptimizer {
  bool isPurchasingExpanded = false;
  bool isStockManagementExpanded = false;
  String activeMenuItem = '';
  String? activeSubmenuItem;
  String? hoveredMenuItem;
  String? hoveredSubmenuItem;

  late AnimationController _purchasingController;
  late AnimationController _stockController;
  late Animation<double> _purchasingAnimation;
  late Animation<double> _stockAnimation;

  Map<String, dynamic>? _userData;

  @override
  void initState() {
    super.initState();
    initProfileImageListener(() {
      if (mounted) {
        setState(() {});
      }
    });
    initUserDataListener(_onUserDataChanged);
    _initializeAnimations();
    _setActiveMenuFromRoute();
    _loadUserData();

    // Start periodic user data consistency check
    _startUserDataConsistencyCheck();
  }

  // Performance optimization: Force refresh sidebar with latest user data
  void _forceRefreshSidebar() {
    if (mounted) {
      setState(() {
        // Force rebuild with latest data
        _refreshUserDataFromListener();
        _ensureUserDataConsistency();
      });
    }
  }

  // Performance optimization: Enhanced user data refresh with immediate UI update
  void _refreshUserDataFromListener() {
    if (currentUserData != null) {
      // Update local user data with latest from listener
      _userData = currentUserData;

      // Update profile image if changed
      final photoProfile = currentUserData!['photo_profile'];
      if (photoProfile != null) {
        ProfileImageManager().updateProfileImage(photoProfile);
      }

      debugPrint(
        'Sidebar: User data refreshed from listener - Name: ${currentUserData!['full_name']}',
      );
    }
  }

  // Performance optimization: Enhanced user data loading with real-time sync
  Future<void> _loadUserData() async {
    try {
      final authService = AuthService();
      final result = await authService.getCurrentUser();

      if (result?['success'] == true && result?['data'] != null) {
        if (mounted) {
          setState(() => _userData = result?['data']);

          // Update UserDataManager to ensure consistency
          await _updateUserDataManager(result?['data']);

          final photoProfile = result?['data']['photo_profile'];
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

  // Performance optimization: Update UserDataManager for real-time sync
  Future<void> _updateUserDataManager(Map<String, dynamic>? userData) async {
    if (userData != null) {
      try {
        // Update SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user', jsonEncode(userData));

        // Update UserDataManager to notify all listeners
        final userDataManager = UserDataManager();
        await userDataManager.updateUserData(userData);

        debugPrint('Sidebar: UserDataManager updated with new data');
      } catch (e) {
        debugPrint('Error updating UserDataManager: $e');
      }
    }
  }

  // Performance optimization: Ensure user data consistency
  void _ensureUserDataConsistency() {
    if (currentUserData != null && _userData != null) {
      // Check if there are differences in key fields
      final currentName = currentUserData!['full_name']?.toString();
      final localName = _userData!['full_name']?.toString();

      if (currentName != localName) {
        debugPrint(
          'Sidebar: User name inconsistency detected - Current: $currentName, Local: $localName',
        );
        // Update local data to match current data
        setState(() {
          _userData = currentUserData;
        });
      }
    }
  }

  // Performance optimization: Enhanced user data listener callback
  void _onUserDataChanged() {
    if (mounted && currentUserData != null) {
      setState(() {
        _refreshUserDataFromListener();
        _ensureUserDataConsistency();
      });
    }
  }

  @override
  void didUpdateWidget(Sidebar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentRoute != widget.currentRoute) {
      _setActiveMenuFromRoute();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _checkCurrentRoute();
    _ensureUserDataConsistency();
  }

  // Performance optimization: Periodic user data consistency check
  void _startUserDataConsistencyCheck() {
    // Check for user data consistency every 2 seconds
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        _ensureUserDataConsistency();
        _startUserDataConsistencyCheck(); // Continue checking
      }
    });
  }

  @override
  void dispose() {
    disposeProfileImageListener();
    disposeUserDataListener();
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
    _updateActiveStatesForRoute(currentRoute);
  }

  void _updateActiveStatesForRoute(String currentRoute) {
    activeMenuItem = '';
    activeSubmenuItem = null;
    isPurchasingExpanded = false;
    isStockManagementExpanded = false;

    final routeConfig = {
      '/dashboard': {'menu': 'Dashboard'},
      '/direct_purchase': {'menu': 'Purchasing', 'submenu': 'Direct Purchase'},
      '/grpo': {'menu': 'Purchasing', 'submenu': 'GRPO'},
      '/inbound_mtp': {'menu': 'Purchasing', 'submenu': 'Inbound MTP'},
      '/transfer_stock': {
        'menu': 'Stock Management',
        'submenu': 'Transfer Stock',
      },
      '/material_request': {
        'menu': 'Stock Management',
        'submenu': 'Material Request',
      },
      '/stock_opname': {'menu': 'Stock Management', 'submenu': 'Stock Opname'},
      '/waste': {'menu': 'Stock Management', 'submenu': 'Waste'},
      '/material_calculate': {
        'menu': 'Stock Management',
        'submenu': 'Material Calculate',
      },
      '/account_settings': {'menu': 'Account & Settings'},
      '/admin_settings': {'menu': 'Admin Settings'},
      '/inventory_report': {'menu': 'Inventory Report'},
      '/help': {'menu': 'Help'},
    };

    final config = routeConfig[currentRoute] ?? {'menu': 'Dashboard'};
    activeMenuItem = config['menu'] ?? 'Dashboard';
    activeSubmenuItem = config['submenu'];

    if (activeMenuItem == 'Purchasing' && activeSubmenuItem != null) {
      isPurchasingExpanded = true;
      _purchasingController.forward();
    } else if (activeMenuItem == 'Stock Management' &&
        activeSubmenuItem != null) {
      isStockManagementExpanded = true;
      _stockController.forward();
    }
  }

  Future<void> _navigateToPage(
    String route, {
    String? submenuItem,
    String? parentMenu,
  }) async {
    if (!mounted || ModalRoute.of(context)?.settings.name == route) return;

    await navigateOptimized(
      route,
      onStateUpdate: () =>
          _updateNavigationState(route, submenuItem, parentMenu),
      fallbackRoute: '/dashboard',
      onNavigationComplete: widget.onNavigate,
    );
  }

  void _updateNavigationState(
    String route,
    String? submenuItem,
    String? parentMenu,
  ) {
    // Reset hover states when navigation changes
    hoveredMenuItem = null;
    hoveredSubmenuItem = null;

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
      _purchasingController.forward();
      if (isStockManagementExpanded) {
        isStockManagementExpanded = false;
        _stockController.reverse();
      }
    } else if (parentMenu == 'Stock Management') {
      isStockManagementExpanded = true;
      _stockController.forward();
      if (isPurchasingExpanded) {
        isPurchasingExpanded = false;
        _purchasingController.reverse();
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
    _purchasingController.reverse();
    _stockController.reverse();
  }

  void _togglePurchasing() {
    if (!mounted) return;
    setState(() {
      isPurchasingExpanded = !isPurchasingExpanded;
      if (isPurchasingExpanded) {
        activeMenuItem = 'Purchasing';
        _purchasingController.forward();
        if (isStockManagementExpanded) {
          isStockManagementExpanded = false;
          _stockController.reverse();
        }
      } else {
        _purchasingController.reverse();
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
        _stockController.forward();
        if (isPurchasingExpanded) {
          isPurchasingExpanded = false;
          _purchasingController.reverse();
        }
      } else {
        _stockController.reverse();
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
  bool _isParentMenuActive(String menuTitle) => activeMenuItem == menuTitle;

  Future<void> _loadUserDataFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final userString = prefs.getString('user');

    if (userString != null && mounted) {
      final userData = json.decode(userString);
      setState(() => _userData = userData);
      final photoProfile = userData['photo_profile'];
      if (photoProfile != null) {
        ProfileImageManager().updateProfileImage(photoProfile);
      }
    }
  }

  String _getOutletName() {
    if (_userData == null) return 'HAUS';
    final storeLocation =
        _userData!['store_location'] ?? _userData!['data']?['store_location'];
    if (storeLocation is Map && storeLocation['store_name'] != null) {
      return storeLocation['store_name'];
    }
    if (storeLocation is String && storeLocation.isNotEmpty) {
      return storeLocation;
    }
    return 'HAUS';
  }

  String _getUserName() {
    // Prioritize current user data from listener
    if (currentUserData != null) {
      final name = currentUserData!['full_name']?.toString();
      if (name != null && name.isNotEmpty) return name;
    }

    // Fallback to local user data
    if (_userData == null) return 'User';
    return _userData!['full_name']?.toString().isNotEmpty == true
        ? _userData!['full_name']
        : _userData!['data']?['full_name'] ?? _userData!['name'] ?? 'User';
  }

  String _getUserPosition() {
    // Prioritize current user data from listener
    if (currentUserData != null) {
      final position = currentUserData!['position'];
      if (position is Map && position['position_name'] != null) {
        return position['position_name'];
      }
      if (position is String && position.isNotEmpty) {
        return position;
      }
    }

    // Fallback to local user data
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
        children: [
          SizedBox(
            width: 50,
            height: 60,
            child: Image.asset(
              'assets/logoSideBar.png',
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  decoration: const BoxDecoration(color: AppTheme.primaryColor),
                  child: const Icon(Icons.store, color: Colors.white, size: 32),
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
            backgroundColor: AppTheme.primaryColor,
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
              const SnackBar(content: Text('Help page not implemented yet')),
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
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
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
    final isHovered = hoveredMenuItem == title;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      decoration: BoxDecoration(
        color: isActive
            ? AppTheme.primaryColor.withOpacity(0.1)
            : isHovered
            ? AppTheme.primaryColor.withOpacity(0.05)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          onHover: (isHovered) {
            if (mounted) {
              setState(() {
                if (isHovered) {
                  hoveredMenuItem = title;
                } else if (hoveredMenuItem == title) {
                  hoveredMenuItem = null;
                }
              });
            }
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Icon(
                  icon,
                  color:
                      iconColor ??
                      (isActive || isHovered
                          ? AppTheme.primaryColor
                          : Colors.grey[600]),
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      color:
                          textColor ??
                          (isActive || isHovered
                              ? AppTheme.primaryColor
                              : Colors.black87),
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
                      color: isActive || isHovered
                          ? AppTheme.primaryColor
                          : Colors.grey[600],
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
    final isHovered = hoveredSubmenuItem == title;

    return Container(
      margin: const EdgeInsets.only(left: 48, right: 16, top: 2, bottom: 2),
      decoration: BoxDecoration(
        color: isActive
            ? AppTheme.primaryColor.withOpacity(0.1)
            : isHovered
            ? AppTheme.primaryColor.withOpacity(0.05)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(6),
          onTap: onTap,
          onHover: (isHovered) {
            if (mounted) {
              setState(() {
                if (isHovered) {
                  hoveredSubmenuItem = title;
                } else if (hoveredSubmenuItem == title) {
                  hoveredSubmenuItem = null;
                }
              });
            }
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: isActive || isHovered
                        ? AppTheme.primaryColor
                        : Colors.grey[400],
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      color: isActive || isHovered
                          ? AppTheme.primaryColor
                          : Colors.black87,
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
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          elevation: 16,
          child: Container(
            width: 450,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Colors.white, Colors.grey.shade50],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [Colors.red.shade400, Colors.red.shade600],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.red.withOpacity(0.3),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.logout_rounded,
                    color: Colors.white,
                    size: 40,
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Konfirmasi Logout',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2D3748),
                    letterSpacing: 0.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Apakah Anda yakin ingin keluar dari aplikasi?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 32),
                Row(
                  children: [
                    Expanded(
                      child: _buildDialogButton(
                        text: 'Batal',
                        height: 50,
                        borderRadius: 12,
                        fontSize: 16,
                        isPrimary: false,
                        onTap: () => Navigator.of(context).pop(),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildDialogButton(
                        text: 'Logout',
                        height: 50,
                        borderRadius: 12,
                        fontSize: 16,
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
        border: isPrimary
            ? null
            : Border.all(color: Colors.grey.shade300, width: 1.5),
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
        Navigator.of(
          rootContext,
          rootNavigator: true,
        ).pushNamedAndRemoveUntil('/login', (route) => false);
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
        return Center(
          child: Container(
            padding: const EdgeInsets.all(20),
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
                const SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppTheme.primaryColor,
                    ),
                    strokeWidth: 3,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Logging out...',
                  style: TextStyle(
                    color: Colors.grey.shade700,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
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
        return Center(
          child: Container(
            width: 450,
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
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 80,
                    height: 80,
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
                      size: 40,
                      color: Colors.green.shade600,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Logout Berhasil',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2D3748),
                      letterSpacing: 0.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Anda telah berhasil keluar dari aplikasi. Terima kasih telah menggunakan HAUS Inventory.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 32),
                  Container(
                    width: double.infinity,
                    height: 50,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF4CAF50), Color(0xFF45A049)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(10),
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
                        borderRadius: BorderRadius.circular(10),
                        onTap: () => Navigator.of(context).pop(),
                        child: const Center(
                          child: Text(
                            'OK',
                            style: TextStyle(
                              fontSize: 16,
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
  }

  // Performance optimization: Memoized route checking with caching
  void _checkCurrentRoute() {
    if (mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          final route = ModalRoute.of(context)?.settings.name;
          if (route != null) {
            // Check cache first for performance
            final cachedMenu = _SidebarCache.get<String>('route_$route');
            if (cachedMenu != null && cachedMenu != activeMenuItem) {
              setState(() {
                _updateActiveStatesForRoute(route);
              });
              return;
            }

            // If not in cache, calculate and cache
            final expectedMenu = _getMenuFromRoute(route);
            if (expectedMenu != null && expectedMenu != activeMenuItem) {
              _SidebarCache.set('route_$route', expectedMenu);
              setState(() {
                _updateActiveStatesForRoute(route);
              });
            }
          }
        }
      });
    }
  }

  // Performance optimization: Memoized route to menu mapping with caching
  String? _getMenuFromRoute(String route) {
    // Check cache first for performance
    final cachedMenu = _SidebarCache.get<String>('menu_$route');
    if (cachedMenu != null) {
      return cachedMenu;
    }

    // Lazy loading: Only load route config when needed
    final routeConfig = _getRouteConfig();
    final menu = routeConfig[route];

    if (menu != null) {
      _SidebarCache.set('menu_$route', menu);
    }
    return menu;
  }

  // Performance optimization: Lazy loading for route configuration
  static Map<String, String>? _cachedRouteConfig;
  Map<String, String> _getRouteConfig() {
    if (_cachedRouteConfig != null) {
      return _cachedRouteConfig!;
    }

    _cachedRouteConfig = {
      '/dashboard': 'Dashboard',
      '/direct_purchase': 'Purchasing',
      '/grpo': 'Purchasing',
      '/inbound_mtp': 'Purchasing',
      '/transfer_stock': 'Stock Management',
      '/material_request': 'Stock Management',
      '/stock_opname': 'Stock Management',
      '/waste': 'Stock Management',
      '/material_calculate': 'Stock Management',
      '/account_settings': 'Account & Settings',
      '/admin_settings': 'Admin Settings',
      '/inventory_report': 'Inventory Report',
      '/help': 'Help',
    };

    return _cachedRouteConfig!;
  }
}
