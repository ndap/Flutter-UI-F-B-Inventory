import 'package:flutter/material.dart';
import '../../screen/dashboard/dashboard.dart';
import '../../screen/dashboard/account_and_setting.dart';
import '../../screen/dashboard/material_request.dart';
import '../../screen/dashboard/grpo.dart';
import '../../screen/dashboard/direct_purchase.dart';
import '../../screen/dashboard/stock_opname.dart';
import '../../screen/dashboard/transfer_stock.dart';
import '../../screen/dashboard/waste.dart';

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
    String currentRoute = widget.currentRoute ?? '';
    
    // Reset states
    activeMenuItem = '';
    activeSubmenuItem = null;
    isPurchasingExpanded = false;
    isStockManagementExpanded = false;
    
    switch (currentRoute) {
      case '/dashboard':
        activeMenuItem = 'Dashboard';
        break;
      case '/direct_purchase':
        activeMenuItem = 'Purchasing';
        activeSubmenuItem = 'Direct Purchase';
        isPurchasingExpanded = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _purchasingController.forward();
        });
        break;
      case '/grpo':
        activeMenuItem = 'Purchasing';
        activeSubmenuItem = 'GRPO';
        isPurchasingExpanded = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _purchasingController.forward();
        });
        break;
      case '/transfer_stock':
        activeMenuItem = 'Stock Management';
        activeSubmenuItem = 'Transfer Stock';
        isStockManagementExpanded = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _stockController.forward();
        });
        break;
      case '/material_request':
        activeMenuItem = 'Stock Management';
        activeSubmenuItem = 'Material Request';
        isStockManagementExpanded = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _stockController.forward();
        });
        break;
      case '/stock_opname':
        activeMenuItem = 'Stock Management';
        activeSubmenuItem = 'Stock Opname';
        isStockManagementExpanded = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _stockController.forward();
        });
        break;
      case '/waste':
        activeMenuItem = 'Stock Management';
        activeSubmenuItem = 'Waste';
        isStockManagementExpanded = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _stockController.forward();
        });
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
      default:
        activeMenuItem = 'Dashboard';
        break;
    }
    
    if (mounted) {
      setState(() {});
    }
  }

  void _navigateToPage(String route, Widget page, {String? submenuItem, String? parentMenu}) {
    // Call the onNavigate callback if provided (for mobile drawer)
    if (widget.onNavigate != null) {
      widget.onNavigate!();
    }

    // Update state immediately for better UX
    setState(() {
      if (parentMenu != null) {
        activeMenuItem = parentMenu;
        if (submenuItem != null) {
          activeSubmenuItem = submenuItem;
          // Keep appropriate dropdown expanded
          if (parentMenu == 'Purchasing') {
            isPurchasingExpanded = true;
            _purchasingController.forward();
            // Close stock management
            if (isStockManagementExpanded) {
              isStockManagementExpanded = false;
              _stockController.reverse();
            }
          } else if (parentMenu == 'Stock Management') {
            isStockManagementExpanded = true;
            _stockController.forward();
            // Close purchasing
            if (isPurchasingExpanded) {
              isPurchasingExpanded = false;
              _purchasingController.reverse();
            }
          }
        }
      } else {
        // Main menu item
        if (route == '/dashboard') {
          activeMenuItem = 'Dashboard';
        } else if (route == '/account_settings') {
          activeMenuItem = 'Account & Settings';
        } else if (route == '/inventory_report') {
          activeMenuItem = 'Inventory Report';
        } else if (route == '/help') {
          activeMenuItem = 'Help';
        }
        
        activeSubmenuItem = null;
        // Close all dropdowns for main menu items
        isPurchasingExpanded = false;
        isStockManagementExpanded = false;
        _purchasingController.reverse();
        _stockController.reverse();
      }
    });

    // Use Future.delayed to ensure the drawer closes before navigation
    Future.delayed(const Duration(milliseconds: 100), () {
      // Navigate to page
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => page,
          settings: RouteSettings(name: route),
        ),
      );
    });
  }

  void _togglePurchasing() {
    setState(() {
      isPurchasingExpanded = !isPurchasingExpanded;
      
      if (isPurchasingExpanded) {
        activeMenuItem = 'Purchasing';
        _purchasingController.forward();
        // Close stock management if it's open
        if (isStockManagementExpanded) {
          isStockManagementExpanded = false;
          _stockController.reverse();
        }
      } else {
        _purchasingController.reverse();
        activeSubmenuItem = null;
      }
    });
  }

  void _toggleStockManagement() {
    setState(() {
      isStockManagementExpanded = !isStockManagementExpanded;
      
      if (isStockManagementExpanded) {
        activeMenuItem = 'Stock Management';
        _stockController.forward();
        // Close purchasing if it's open
        if (isPurchasingExpanded) {
          isPurchasingExpanded = false;
          _purchasingController.reverse();
        }
      } else {
        _stockController.reverse();
        activeSubmenuItem = null;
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
    return Container(
      width: 240,
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Logo
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Image.asset('assets/haus.jpg', width: 40, height: 40),
                const SizedBox(width: 8),
                const Text(
                  'haus! Inventory',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          
          // Store Info
          Container(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: Colors.purple,
                  child: const Icon(Icons.store, color: Colors.white),
                ),
                const SizedBox(width: 12),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Toko',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                    Text(
                      'HAUS Jakarta',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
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
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Text(
                      'GENERAL',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  
                  // Menu Items
                  _buildMenuItem(
                    icon: Icons.home_outlined,
                    title: 'Dashboard',
                    isActive: _isMainMenuActive('Dashboard'),
                    onTap: () {
                      _navigateToPage('/dashboard', const DashboardPage());
                    },
                  ),
                  
                  // Purchasing with dropdown
                  _buildMenuItem(
                    icon: Icons.shopping_cart_outlined,
                    title: 'Purchasing',
                    isActive: _isParentMenuActive('Purchasing'),
                    hasSubmenu: true,
                    isExpanded: isPurchasingExpanded,
                    onTap: _togglePurchasing,
                  ),
                  
                  // Animated Submenu items for Purchasing
                  SizeTransition(
                    sizeFactor: _purchasingAnimation,
                    child: FadeTransition(
                      opacity: _purchasingAnimation,
                      child: Column(
                        children: [
                          _buildSubmenuItem(
                            title: 'Direct Purchase',
                            isActive: _isSubmenuActive('Direct Purchase'),
                            onTap: () {
                              _navigateToPage(
                                '/direct_purchase', 
                                const DirectPurchase(), 
                                submenuItem: 'Direct Purchase',
                                parentMenu: 'Purchasing'
                              );
                            },
                          ),
                          _buildSubmenuItem(
                            title: 'Inbound MTP',
                            isActive: _isSubmenuActive('Inbound MTP'),
                            onTap: () {
                              setState(() {
                                activeMenuItem = 'Purchasing';
                                activeSubmenuItem = 'Inbound MTP';
                              });
                              // Tambahkan navigasi ke halaman Inbound MTP jika ada
                            },
                          ),
                          _buildSubmenuItem(
                            title: 'GRPO',
                            isActive: _isSubmenuActive('GRPO'),
                            onTap: () {
                              _navigateToPage(
                                '/grpo', 
                                const GRPO(), 
                                submenuItem: 'GRPO',
                                parentMenu: 'Purchasing'
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  // Stock Management with dropdown
                  _buildMenuItem(
                    icon: Icons.inventory_2_outlined,
                    title: 'Stock Management',
                    isActive: _isParentMenuActive('Stock Management'),
                    hasSubmenu: true,
                    isExpanded: isStockManagementExpanded,
                    onTap: _toggleStockManagement,
                  ),
                  
                  // Animated Submenu items for Stock Management
                  SizeTransition(
                    sizeFactor: _stockAnimation,
                    child: FadeTransition(
                      opacity: _stockAnimation,
                      child: Column(
                        children: [
                          _buildSubmenuItem(
                            title: 'Transfer Stock',
                            isActive: _isSubmenuActive('Transfer Stock'),
                            onTap: () {
                              _navigateToPage(
                                '/transfer_stock', 
                                const TransferStock(), 
                                submenuItem: 'Transfer Stock',
                                parentMenu: 'Stock Management'
                              );
                            },
                          ),
                          _buildSubmenuItem(
                            title: 'Material Request',
                            isActive: _isSubmenuActive('Material Request'),
                            onTap: () {
                              _navigateToPage(
                                '/material_request', 
                                const MaterialRequestPage(), 
                                submenuItem: 'Material Request',
                                parentMenu: 'Stock Management'
                              );
                            },
                          ),
                          _buildSubmenuItem(
                            title: 'Stock Opname',
                            isActive: _isSubmenuActive('Stock Opname'),
                            onTap: () {
                              _navigateToPage(
                                '/stock_opname', 
                                const StockOPName(), 
                                submenuItem: 'Stock Opname',
                                parentMenu: 'Stock Management'
                              );
                            },
                          ),
                          _buildSubmenuItem(
                            title: 'Material Calculate',
                            isActive: _isSubmenuActive('Material Calculate'),
                            onTap: () {
                              setState(() {
                                activeMenuItem = 'Stock Management';
                                activeSubmenuItem = 'Material Calculate';
                              });
                              // Tambahkan navigasi ke halaman Material Calculate jika ada
                            },
                          ),
                          _buildSubmenuItem(
                            title: 'Waste',
                            isActive: _isSubmenuActive('Waste'),
                            onTap: () {
                              _navigateToPage(
                                '/waste', 
                                const WastePage(), 
                                submenuItem: 'Waste',
                                parentMenu: 'Stock Management'
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  _buildMenuItem(
                    icon: Icons.bar_chart_outlined,
                    title: 'Inventory Report',
                    isActive: _isMainMenuActive('Inventory Report'),
                    onTap: () {
                      setState(() {
                        activeMenuItem = 'Inventory Report';
                        activeSubmenuItem = null;
                        // Close all dropdowns
                        isPurchasingExpanded = false;
                        isStockManagementExpanded = false;
                        _purchasingController.reverse();
                        _stockController.reverse();
                      });
                      // Tambahkan navigasi ke halaman Inventory Report jika ada
                      // _navigateToPage('/inventory_report', const InventoryReportPage());
                    },
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Tools Category
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Text(
                      'TOOLS',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  
                  _buildMenuItem(
                    icon: Icons.settings_outlined,
                    title: 'Account & Settings',
                    isActive: _isMainMenuActive('Account & Settings'),
                    onTap: () {
                      _navigateToPage('/account_settings', const AccountSettingsPage());
                    },
                  ),
                  
                  _buildMenuItem(
                    icon: Icons.help_outline,
                    title: 'Help',
                    isActive: _isMainMenuActive('Help'),
                    onTap: () {
                      setState(() {
                        activeMenuItem = 'Help';
                        activeSubmenuItem = null;
                        // Close all dropdowns
                        isPurchasingExpanded = false;
                        isStockManagementExpanded = false;
                        _purchasingController.reverse();
                        _stockController.reverse();
                      });
                      // Tambahkan navigasi ke halaman Help jika ada
                      // _navigateToPage('/help', const HelpPage());
                    },
                  ),
                  
                  // Logout button
                  _buildMenuItem(
                    icon: Icons.logout,
                    title: 'Logout',
                    isActive: false,
                    textColor: Colors.red,
                    iconColor: Colors.red,
                    onTap: () {
                      _showLogoutDialog();
                    },
                  ),
                  
                  // User Profile
                  Container(
                    padding: const EdgeInsets.all(16),
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: Theme.of(context).primaryColor,
                          child: const Text(
                            'JD',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'John Doe',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'Manager',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.keyboard_arrow_down),
                      ],
                    ),
                  ),
                  
                  // Add padding at the bottom for better scrolling experience
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text('Apakah Anda yakin ingin logout?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                // Implementasi logout logic di sini
                // Contoh: Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
              },
              child: const Text('Logout', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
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
        color: isActive ? const Color(0xFFFCE4EC) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: iconColor ?? (isActive ? Colors.pink : Colors.grey[600]),
          size: 20,
        ),
        title: Text(
          title,
          style: TextStyle(
            color: textColor ?? (isActive ? Colors.pink : Colors.black87),
            fontWeight: isActive ? FontWeight.w500 : FontWeight.normal,
            fontSize: 14,
          ),
        ),
        trailing: hasSubmenu 
            ? AnimatedRotation(
                turns: isExpanded ? 0.5 : 0,
                duration: const Duration(milliseconds: 300),
                child: Icon(
                  Icons.keyboard_arrow_down, 
                  size: 18,
                  color: isActive ? Colors.pink : Colors.grey,
                ),
              )
            : null,
        dense: true,
        visualDensity: const VisualDensity(horizontal: 0, vertical: -2),
        onTap: onTap,
      ),
    );
  }

  Widget _buildSubmenuItem({
    required String title,
    bool isActive = false,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(left: 50, right: 16, top: 2, bottom: 2),
      decoration: BoxDecoration(
        color: isActive ? const Color(0xFFFCE4EC) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        leading: Icon(
          Icons.article_outlined,
          color: isActive ? Colors.pink : Colors.grey[600],
          size: 18,
        ),
        title: Text(
          title,
          style: TextStyle(
            color: isActive ? Colors.pink : Colors.black87,
            fontWeight: isActive ? FontWeight.w500 : FontWeight.normal,
            fontSize: 14,
          ),
        ),
        dense: true,
        visualDensity: const VisualDensity(horizontal: 0, vertical: -3),
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
        minLeadingWidth: 20,
      ),
    );
  }
}