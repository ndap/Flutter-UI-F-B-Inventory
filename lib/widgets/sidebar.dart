import 'package:flutter/material.dart';
import '../services/profile_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../services/authService/auth_service.dart';
import '../services/user_service.dart';
import 'profile_widget.dart';
import '../utils/navigation_helper.dart';
import '../config/theme_config.dart';
import '../config/app_routes.dart';
import 'logout.dart';

// Item submenu sederhana untuk helper expandable menu
class _SubItem {
  final String title;
  final String route;
  final String parentMenu;

  const _SubItem({
    required this.title,
    required this.route,
    required this.parentMenu,
  });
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
        UserDataListenerMixin {
  bool _isAuthenticated = true;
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
    _checkAuthentication();
  }

  Future<void> _loadUserData() async {
    try {
      final authService = AuthService();
      final result = await authService.getCurrentUser();

      if (result?['success'] == true && result?['data'] != null) {
        if (mounted) {
          setState(() => _userData = result?['data']);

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

  // Update UserDataManager for real-time sync
  Future<void> _updateUserDataManager(Map<String, dynamic>? userData) async {
    if (userData != null) {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user', jsonEncode(userData));

        final userDataManager = UserDataManager();
        await userDataManager.updateUserData(userData);
      } catch (e) {
        debugPrint('Error updating UserDataManager: $e');
      }
    }
  }

  void _ensureUserDataConsistency() {
    if (currentUserData != null && _userData != null) {
      final currentName = currentUserData!['full_name']?.toString();
      final localName = _userData!['full_name']?.toString();

      if (currentName != localName) {
        setState(() {
          _userData = currentUserData;
        });
      }
    }
  }

  void _onUserDataChanged() {
    if (mounted && currentUserData != null) {
      setState(() {
        _userData = currentUserData;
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
    _ensureUserDataConsistency();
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
    // Jika parent sudah mengirim currentRoute, gunakan langsung.
    if (widget.currentRoute != null) {
      _updateActiveStatesForRoute(widget.currentRoute!);
      return;
    }

    // Set default terlebih dahulu agar tidak null selama initState
    _updateActiveStatesForRoute('/dashboard');

    // Membaca ModalRoute membutuhkan context yang sudah terpasang;
    // jalankan setelah frame pertama untuk menghindari error dependOnInheritedWidget di initState.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final detectedRoute = ModalRoute.of(context)?.settings.name;
      final currentRoute = detectedRoute ?? '/dashboard';
      setState(() {
        _updateActiveStatesForRoute(currentRoute);
      });
    });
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
      '/transfer_in': {
        'menu': 'Stock Management',
        'submenu': 'Transfer In',
      },
      '/transfer_out': {
        'menu': 'Stock Management',
        'submenu': 'Transfer Out',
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
      '/master_data': {'menu': 'Master Data'},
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

    try {
      // Update navigation state
      _updateNavigationState(route, submenuItem, parentMenu);

      // Perform navigation tanpa animasi dengan error handling
      if (mounted) {
        // Menggunakan NavigationHelper untuk navigasi tanpa animasi
        final widget = AppRoutes.routes[route]?.call(context);
        if (widget != null) {
          await NavigationHelper.pushReplacementNoAnimation(
            context,
            widget,
            routeName: route,
          );
        }
      }

      // Callback setelah navigasi berhasil
      widget.onNavigate?.call();
    } catch (e) {
      debugPrint('Error navigating to $route: $e');

      // Fallback ke dashboard jika ada error
      if (mounted) {
        try {
          final dashboardWidget = AppRoutes.routes['/dashboard']?.call(context);
          if (dashboardWidget != null) {
            await NavigationHelper.pushReplacementNoAnimation(
              context,
              dashboardWidget,
              routeName: '/dashboard',
            );
          }
        } catch (fallbackError) {
          debugPrint('Fallback navigation failed: $fallbackError');
        }
      }
    }
  }

  void _updateNavigationState(
    String route,
    String? submenuItem,
    String? parentMenu,
  ) {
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
      '/master_data': 'Master Data',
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
    if (currentUserData != null) {
      final name = currentUserData!['full_name']?.toString();
      if (name != null && name.isNotEmpty) return name;
    }

    if (_userData == null) return 'User';
    return _userData!['full_name']?.toString().isNotEmpty == true
        ? _userData!['full_name']
        : _userData!['data']?['full_name'] ?? _userData!['name'] ?? 'User';
  }

  String _getUserPosition() {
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

  bool _isITHeadOffice() {
    final position = _getUserPosition();
    return position.toLowerCase() == 'it head office';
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
        child: _isAuthenticated
            ? Column(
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
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  Expanded(child: _buildNotLoggedInAnnouncement()),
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

  Future<void> _checkAuthentication() async {
    try {
      final isLoggedIn = await AuthService.isLoggedIn();
      if (mounted) {
        setState(() {
          _isAuthenticated = isLoggedIn;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isAuthenticated = false;
        });
      }
    }
  }

  Widget _buildNotLoggedInAnnouncement() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey[50],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: const [
                Icon(Icons.info_outline, color: Colors.orange),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Silahkan login terlebih dahulu',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: Colors.black87,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Anda belum masuk. Navigasi disembunyikan sampai Anda login.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  if (!mounted) return;
                  try {
                    final loginWidget = AppRoutes.routes['/login']?.call(
                      context,
                    );
                    if (loginWidget != null) {
                      await NavigationHelper.pushReplacementNoAnimation(
                        context,
                        loginWidget,
                        routeName: '/login',
                      );
                    }
                  } catch (_) {}
                },
                icon: const Icon(Icons.login, size: 18),
                label: const Text('Ke Halaman Login'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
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
        _buildMenuItem(
          icon: Icons.storage_outlined,
          title: 'Master Data',
          isActive: _isMainMenuActive('Master Data'),
          onTap: () => _navigateToPage('/master_data'),
        ),
      ],
    );
  }

  Widget _buildPurchasingMenu() {
    return _buildExpandableMenu(
      title: 'Purchasing',
      icon: Icons.shopping_bag_outlined,
      isExpanded: isPurchasingExpanded,
      animation: _purchasingAnimation,
      onToggle: _togglePurchasing,
      items: const [
        _SubItem(
          title: 'Direct Purchase',
          route: '/direct_purchase',
          parentMenu: 'Purchasing',
        ),
        _SubItem(
          title: 'Inbound MTP',
          route: '/inbound_mtp',
          parentMenu: 'Purchasing',
        ),
        _SubItem(title: 'GRPO', route: '/grpo', parentMenu: 'Purchasing'),
      ],
    );
  }

  Widget _buildStockManagementMenu() {
    return _buildExpandableMenu(
      title: 'Stock Management',
      icon: Icons.warehouse_outlined,
      isExpanded: isStockManagementExpanded,
      animation: _stockAnimation,
      onToggle: _toggleStockManagement,
      items: const [
        _SubItem(
          title: 'Transfer In',
          route: '/transfer_in',
          parentMenu: 'Stock Management',
        ),
        _SubItem(
          title: 'Transfer Out',
          route: '/transfer_out',
          parentMenu: 'Stock Management',
        ),
        _SubItem(
          title: 'Material Request',
          route: '/material_request',
          parentMenu: 'Stock Management',
        ),
        _SubItem(
          title: 'Stock Opname',
          route: '/stock_opname',
          parentMenu: 'Stock Management',
        ),
        _SubItem(
          title: 'Material Calculate',
          route: '/material_calculate',
          parentMenu: 'Stock Management',
        ),
        _SubItem(
          title: 'Waste',
          route: '/waste',
          parentMenu: 'Stock Management',
        ),
      ],
    );
  }

  // Helper untuk membangun menu expandable generik agar mengurangi duplikasi
  Widget _buildExpandableMenu({
    required String title,
    required IconData icon,
    required bool isExpanded,
    required Animation<double> animation,
    required VoidCallback onToggle,
    required List<_SubItem> items,
  }) {
    return Column(
      children: [
        _buildMenuItem(
          icon: icon,
          title: title,
          isActive: _isParentMenuActive(title),
          hasSubmenu: true,
          isExpanded: isExpanded,
          onTap: onToggle,
        ),
        ClipRect(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            height: isExpanded ? null : 0,
            child: SizeTransition(
              sizeFactor: animation,
              child: FadeTransition(
                opacity: animation,
                child: Column(
                  children: items
                      .map(
                        (item) => _buildSubmenuItem(
                          title: item.title,
                          isActive: _isSubmenuActive(item.title),
                          onTap: () => _navigateToPage(
                            item.route,
                            submenuItem: item.title,
                            parentMenu: item.parentMenu,
                          ),
                        ),
                      )
                      .toList(),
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
    required VoidCallback? onTap,
    bool isDisabled = false,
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
          onTap: isDisabled ? null : onTap,
          onHover: isDisabled
              ? null
              : (isHovered) {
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
                      (isDisabled
                          ? Colors.grey[400]
                          : isActive || isHovered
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
                          (isDisabled
                              ? Colors.grey[400]
                              : isActive || isHovered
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
                      color: isDisabled
                          ? Colors.grey[400]
                          : isActive || isHovered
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
    required VoidCallback? onTap,
    bool isDisabled = false,
  }) {
    final isHovered = hoveredSubmenuItem == title;

    return Container(
      margin: const EdgeInsets.only(left: 48, right: 16, top: 2, bottom: 2),
      decoration: BoxDecoration(
        color: isDisabled
            ? Colors.grey[100]
            : isActive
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
          onTap: isDisabled ? null : onTap,
          onHover: isDisabled
              ? null
              : (isHovered) {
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
                    color: isDisabled
                        ? Colors.grey[300]
                        : isActive || isHovered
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
                      color: isDisabled
                          ? Colors.grey[400]
                          : isActive || isHovered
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
    LogoutDialog.show(context);
  }
}
