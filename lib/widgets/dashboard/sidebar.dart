import 'package:flutter/material.dart';

class Sidebar extends StatefulWidget {
  const Sidebar({super.key});

  @override
  State<Sidebar> createState() => _SidebarState();
}

class _SidebarState extends State<Sidebar> {
  bool isPurchasingExpanded = false;
  bool isStockManagementExpanded = false;
  String activeMenuItem = 'Dashboard';
  String? activeSubmenuItem;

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
                    isActive: activeMenuItem == 'Dashboard',
                    onTap: () {
                      setState(() {
                        activeMenuItem = 'Dashboard';
                        activeSubmenuItem = null;
                      });
                    },
                  ),
                  
                  // Purchasing with dropdown
                  _buildMenuItem(
                    icon: Icons.shopping_cart_outlined,
                    title: 'Purchasing',
                    isActive: activeMenuItem == 'Purchasing',
                    hasSubmenu: true,
                    isExpanded: isPurchasingExpanded,
                    onTap: () {
                      setState(() {
                        isPurchasingExpanded = !isPurchasingExpanded;
                        activeMenuItem = 'Purchasing';
                      });
                    },
                  ),
                  
                  // Animated Submenu items for Purchasing
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    height: isPurchasingExpanded ? null : 0,
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 250),
                      opacity: isPurchasingExpanded ? 1.0 : 0.0,
                      child: isPurchasingExpanded
                          ? Column(
                              children: [
                                _buildSubmenuItem(
                                  title: 'Direct Purchase',
                                  isActive: activeSubmenuItem == 'Direct Purchase',
                                  onTap: () {
                                    setState(() {
                                      activeSubmenuItem = 'Direct Purchase';
                                    });
                                  },
                                ),
                                _buildSubmenuItem(
                                  title: 'Inbound MTP',
                                  isActive: activeSubmenuItem == 'Inbound MTP',
                                  onTap: () {
                                    setState(() {
                                      activeSubmenuItem = 'Inbound MTP';
                                    });
                                  },
                                ),
                                _buildSubmenuItem(
                                  title: 'GRPO',
                                  isActive: activeSubmenuItem == 'GRPO',
                                  onTap: () {
                                    setState(() {
                                      activeSubmenuItem = 'GRPO';
                                    });
                                  },
                                ),
                              ],
                            )
                          : const SizedBox.shrink(),
                    ),
                  ),
                  
                  // Stock Management with dropdown
                  _buildMenuItem(
                    icon: Icons.inventory_2_outlined,
                    title: 'Stock Management',
                    isActive: activeMenuItem == 'Stock Management',
                    hasSubmenu: true,
                    isExpanded: isStockManagementExpanded,
                    onTap: () {
                      setState(() {
                        isStockManagementExpanded = !isStockManagementExpanded;
                        activeMenuItem = 'Stock Management';
                      });
                    },
                  ),
                  
                  // Animated Submenu items for Stock Management
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    height: isStockManagementExpanded ? null : 0,
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 250),
                      opacity: isStockManagementExpanded ? 1.0 : 0.0,
                      child: isStockManagementExpanded
                          ? Column(
                              children: [
                                _buildSubmenuItem(
                                  title: 'Transfer Stock',
                                  isActive: activeSubmenuItem == 'Transfer Stock',
                                  onTap: () {
                                    setState(() {
                                      activeSubmenuItem = 'Transfer Stock';
                                    });
                                  },
                                ),
                                _buildSubmenuItem(
                                  title: 'Material Request',
                                  isActive: activeSubmenuItem == 'Material Request',
                                  onTap: () {
                                    setState(() {
                                      activeSubmenuItem = 'Material Request';
                                    });
                                  },
                                ),
                                _buildSubmenuItem(
                                  title: 'Stock Opname',
                                  isActive: activeSubmenuItem == 'Stock Opname',
                                  onTap: () {
                                    setState(() {
                                      activeSubmenuItem = 'Stock Opname';
                                    });
                                  },
                                ),
                                _buildSubmenuItem(
                                  title: 'Material Calculate',
                                  isActive: activeSubmenuItem == 'Material Calculate',
                                  onTap: () {
                                    setState(() {
                                      activeSubmenuItem = 'Material Calculate';
                                    });
                                  },
                                ),
                                _buildSubmenuItem(
                                  title: 'Waste',
                                  isActive: activeSubmenuItem == 'Waste',
                                  onTap: () {
                                    setState(() {
                                      activeSubmenuItem = 'Waste';
                                    });
                                  },
                                ),
                              ],
                            )
                          : const SizedBox.shrink(),
                    ),
                  ),
                  
                  _buildMenuItem(
                    icon: Icons.bar_chart_outlined,
                    title: 'Inventory Report',
                    isActive: activeMenuItem == 'Inventory Report',
                    onTap: () {
                      setState(() {
                        activeMenuItem = 'Inventory Report';
                        activeSubmenuItem = null;
                      });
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
                    isActive: activeMenuItem == 'Account & Settings',
                    onTap: () {
                      setState(() {
                        activeMenuItem = 'Account & Settings';
                        activeSubmenuItem = null;
                      });
                    },
                  ),
                  
                  _buildMenuItem(
                    icon: Icons.help_outline,
                    title: 'Help',
                    isActive: activeMenuItem == 'Help',
                    onTap: () {
                      setState(() {
                        activeMenuItem = 'Help';
                        activeSubmenuItem = null;
                      });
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
                      // Handle logout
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
            ? Icon(
                isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down, 
                size: 18,
                color: Colors.grey,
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
      ),
    );
  }
}