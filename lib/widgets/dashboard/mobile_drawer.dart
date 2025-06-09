import 'package:flutter/material.dart';

class MobileDrawer extends StatefulWidget {
  const MobileDrawer({super.key});

  @override
  State<MobileDrawer> createState() => _MobileDrawerState();
}

class _MobileDrawerState extends State<MobileDrawer> {
  String? activeMenuItem;
  String? activeSubmenuItem;
  bool isPurchasingExpanded = false;
  bool isStockManagementExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        color: Colors.white,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Logo and Close Button
            Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Image.asset('assets/haus.jpg', width: 32, height: 32),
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
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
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
                        Navigator.pop(context);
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
                                      Navigator.pop(context);
                                    },
                                  ),
                                  _buildSubmenuItem(
                                    title: 'Inbound MTP',
                                    isActive: activeSubmenuItem == 'Inbound MTP',
                                    onTap: () {
                                      setState(() {
                                        activeSubmenuItem = 'Inbound MTP';
                                      });
                                      Navigator.pop(context);
                                    },
                                  ),
                                  _buildSubmenuItem(
                                    title: 'GRPO',
                                    isActive: activeSubmenuItem == 'GRPO',
                                    onTap: () {
                                      setState(() {
                                        activeSubmenuItem = 'GRPO';
                                      });
                                      Navigator.pop(context);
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
                                      Navigator.pop(context);
                                    },
                                  ),
                                  _buildSubmenuItem(
                                    title: 'Material Request',
                                    isActive: activeSubmenuItem == 'Material Request',
                                    onTap: () {
                                      setState(() {
                                        activeSubmenuItem = 'Material Request';
                                      });
                                      Navigator.pop(context);
                                    },
                                  ),
                                  _buildSubmenuItem(
                                    title: 'Stock Opname',
                                    isActive: activeSubmenuItem == 'Stock Opname',
                                    onTap: () {
                                      setState(() {
                                        activeSubmenuItem = 'Stock Opname';
                                      });
                                      Navigator.pop(context);
                                    },
                                  ),
                                  _buildSubmenuItem(
                                    title: 'Material Calculate',
                                    isActive: activeSubmenuItem == 'Material Calculate',
                                    onTap: () {
                                      setState(() {
                                        activeSubmenuItem = 'Material Calculate';
                                      });
                                      Navigator.pop(context);
                                    },
                                  ),
                                  _buildSubmenuItem(
                                    title: 'Waste',
                                    isActive: activeSubmenuItem == 'Waste',
                                    onTap: () {
                                      setState(() {
                                        activeSubmenuItem = 'Waste';
                                      });
                                      Navigator.pop(context);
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
                        Navigator.pop(context);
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
                        Navigator.pop(context);
                      },
                    ),
                    
                    _buildMenuItem(
                      icon: Icons.help_outline,
                      title: 'Help & Support',
                      isActive: activeMenuItem == 'Help & Support',
                      onTap: () {
                        setState(() {
                          activeMenuItem = 'Help & Support';
                          activeSubmenuItem = null;
                        });
                        Navigator.pop(context);
                      },
                    ),
                  ],
                ),
              ),
            ),
            
            // Logout Button
            Container(
              padding: const EdgeInsets.all(16),
              child: ElevatedButton.icon(
                onPressed: () {
                  // Handle logout
                },
                icon: const Icon(Icons.logout, size: 18),
                label: const Text('Logout'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade50,
                  foregroundColor: Colors.red,
                  elevation: 0,
                  minimumSize: const Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required bool isActive,
    required VoidCallback onTap,
    bool hasSubmenu = false,
    bool isExpanded = false,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFFFDF2F8) : Colors.transparent,
          border: isActive
              ? const Border(
                  left: BorderSide(
                    color: Color(0xFFE91E63),
                    width: 3,
                  ),
                )
              : null,
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isActive ? const Color(0xFFE91E63) : Colors.grey.shade600,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: isActive ? const Color(0xFFE91E63) : Colors.grey.shade800,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
            if (hasSubmenu)
              Icon(
                isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                color: isActive ? const Color(0xFFE91E63) : Colors.grey.shade600,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubmenuItem({
    required String title,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.only(left: 48, right: 16, top: 12, bottom: 12),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFFFDF2F8) : Colors.transparent,
          border: isActive
              ? const Border(
                  left: BorderSide(
                    color: Color(0xFFE91E63),
                    width: 3,
                  ),
                )
              : null,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: isActive ? const Color(0xFFE91E63) : Colors.grey.shade800,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}