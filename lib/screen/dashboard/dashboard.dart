import 'package:flutter/material.dart';
import '../../widgets/dashboard/sidebar.dart';
import '../../widgets/dashboard/task_card.dart';
import '../../widgets/dashboard/item_list.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage>
    with TickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  // Selected category for mobile item list
  String _selectedCategory = 'All Items';

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        bool isDesktop = constraints.maxWidth > 1024;
        bool isMobile = constraints.maxWidth <= 768;
        bool showSidebar = isDesktop;

        return Scaffold(
          key: _scaffoldKey,
          backgroundColor: isMobile
              ? const Color(0xFFF8FAFC)
              : const Color(0xFFF5F5F5),
          drawer: !showSidebar ? const Sidebar() : null,
          body: SafeArea(
            child: Row(
              children: [
                // Sidebar - only show on desktop
                if (showSidebar) const Sidebar(),

                // Main Content
                Expanded(
                  child: Column(
                    children: [
                      // Top Navigation Bar
                      _buildTopNavBar(!showSidebar),

                      // Dashboard Content
                      Expanded(
                        child: SingleChildScrollView(
                          padding: EdgeInsets.all(isMobile ? 20 : 24),
                          child: FadeTransition(
                            opacity: _fadeAnimation,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Dashboard Title with enhanced mobile styling
                                isMobile
                                    ? _buildMobileDashboardHeader()
                                    : const Text(
                                        'Dashboard',
                                        style: TextStyle(
                                          fontSize: 28,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF333333),
                                        ),
                                      ),
                                SizedBox(height: isMobile ? 32 : 24),

                                // For mobile, stack the sections vertically
                                if (isMobile) ...[
                                  _buildEnhancedStatsCardsMobile(),
                                  const SizedBox(height: 32),
                                  _buildEnhancedTasksSection(),
                                  const SizedBox(height: 32),
                                ] else ...[
                                  // For tablet and desktop, use side-by-side layout
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      // Tasks Section (wider)
                                      Expanded(
                                        flex:
                                            3, // Takes 3/5 of the available width
                                        child: _buildTasksSection(),
                                      ),
                                      const SizedBox(width: 24),

                                      // Stats Cards (vertical layout)
                                      Expanded(
                                        flex:
                                            2, // Takes 2/5 of the available width
                                        child: _buildStatsCardsVertical(),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 32),
                                ],

                                // Open Item List - Use responsive version
                                _buildResponsiveItemList(isMobile),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Enhanced mobile dashboard header
  Widget _buildMobileDashboardHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFD23F8D), Color(0xFFE91E63), Color(0xFFF06292)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFD23F8D).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Welcome Back!',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Dashboard',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Today, ${_getCurrentDate()}',
                  style: const TextStyle(fontSize: 14, color: Colors.white70),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.dashboard_rounded,
              color: Colors.white,
              size: 32,
            ),
          ),
        ],
      ),
    );
  }

  String _getCurrentDate() {
    final now = DateTime.now();
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${now.day} ${months[now.month - 1]} ${now.year}';
  }

  // New method to handle responsive item list
  Widget _buildResponsiveItemList(bool isMobile) {
    if (isMobile) {
      return _buildEnhancedMobileItemList();
    } else {
      return const ItemListSection();
    }
  }

  // Enhanced mobile-friendly item list with category filters
  Widget _buildEnhancedMobileItemList() {
    // Sample data - in a real app, this would come from your data source
    final items = [
      {
        'id': 'PO-2024-0125',
        'date': '12/03/2024',
        'supplier': 'PT. Karya Anugerah',
        'amount': 'Rp 5,000,000',
        'status': 'Pending',
        'icon': Icons.pending_actions,
        'color': Colors.orange,
        'type': 'Purchase Order',
      },
      {
        'id': 'DP-2024-0126',
        'date': '13/03/2024',
        'supplier': 'PT. Maju Jaya',
        'amount': 'Rp 3,500,000',
        'status': 'Approved',
        'icon': Icons.check_circle,
        'color': Colors.green,
        'type': 'Direct Purchase',
      },
      {
        'id': 'TO-2024-0127',
        'date': '14/03/2024',
        'supplier': 'PT. Sentosa',
        'amount': 'Rp 7,200,000',
        'status': 'Pending',
        'icon': Icons.pending_actions,
        'color': Colors.orange,
        'type': 'Transfer Out',
      },
    ];

    // Category filter options
    final categories = [
      {'name': 'All Items', 'icon': Icons.list_alt_rounded},
      {'name': 'Purchase Order', 'icon': Icons.shopping_cart_outlined},
      {'name': 'Direct Purchase', 'icon': Icons.local_mall_outlined},
      {'name': 'Transfer Out', 'icon': Icons.swap_horiz_outlined},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Enhanced section header with stats
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFD23F8D).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.list_alt_rounded,
                  color: Color(0xFFD23F8D),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Open Items',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFD23F8D).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${items.where((item) => _selectedCategory == 'All Items' || item['type'] == _selectedCategory).length} items',
                  style: const TextStyle(
                    color: Color(0xFFD23F8D),
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),

        // Category filter buttons
        Container(
          height: 48,
          margin: const EdgeInsets.only(bottom: 24),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              final isSelected = category['name'] == _selectedCategory;

              return Container(
                margin: EdgeInsets.only(
                  left: index == 0 ? 4 : 8,
                  right: index == categories.length - 1 ? 4 : 0,
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        _selectedCategory = category['name'] as String;
                      });
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFF1E293B)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? const Color(0xFF1E293B)
                              : const Color(0xFFE2E8F0),
                          width: 1,
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: const Color(
                                    0xFF1E293B,
                                  ).withOpacity(0.08),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ]
                            : null,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            category['icon'] as IconData,
                            size: 18,
                            color: isSelected
                                ? Colors.white
                                : const Color(0xFF64748B),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            category['name'] as String,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: isSelected
                                  ? Colors.white
                                  : const Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),

        // Filter and display items based on selected category
        ...items
            .where((item) {
              if (_selectedCategory == 'All Items') return true;
              return item['type'] == _selectedCategory;
            })
            .toList()
            .asMap()
            .entries
            .map((entry) {
              final index = entry.key;
              final item = entry.value;
              return AnimatedContainer(
                duration: Duration(milliseconds: 200 + (index * 100)),
                child: _buildEnhancedItemCard(item),
              );
            }),

        // Show empty state if no items match the filter
        if (items
            .where(
              (item) =>
                  _selectedCategory == 'All Items' ||
                  item['type'] == _selectedCategory,
            )
            .isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 32),
            alignment: Alignment.center,
            child: Column(
              children: [
                Icon(Icons.inbox_outlined, size: 48, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text(
                  'No items found for $_selectedCategory',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Try selecting a different category',
                  style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                ),
              ],
            ),
          ),

        // Enhanced view more button
        Container(
          margin: const EdgeInsets.only(top: 20),
          width: double.infinity,
          height: 56,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color(0xFFD23F8D).withOpacity(0.1),
                const Color(0xFFE91E63).withOpacity(0.1),
              ],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: const Color(0xFFD23F8D).withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {},
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.visibility_outlined,
                    color: Color(0xFFD23F8D),
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'View All Items',
                    style: TextStyle(
                      color: Color(0xFFD23F8D),
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(
                    Icons.arrow_forward_ios,
                    color: Color(0xFFD23F8D),
                    size: 16,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Enhanced individual item card for mobile view
  Widget _buildEnhancedItemCard(Map<String, dynamic> item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: Colors.grey.withOpacity(0.1), width: 1),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {},
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header row with ID and status
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFD23F8D).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.receipt_long,
                              color: Color(0xFFD23F8D),
                              size: 16,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              item['id'],
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: (item['color'] as Color).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: (item['color'] as Color).withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            item['icon'] as IconData,
                            color: item['color'] as Color,
                            size: 14,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            item['status'],
                            style: TextStyle(
                              color: item['color'] as Color,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Info rows with enhanced styling
                _buildEnhancedInfoRow(
                  Icons.calendar_today,
                  'Date',
                  item['date'],
                ),
                const SizedBox(height: 12),
                _buildEnhancedInfoRow(
                  Icons.business,
                  'Supplier',
                  item['supplier'],
                ),
                const SizedBox(height: 12),
                _buildEnhancedInfoRow(
                  Icons.attach_money,
                  'Amount',
                  item['amount'],
                ),

                const SizedBox(height: 20),

                // Enhanced Details button
                Container(
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFFE2E8F0),
                      width: 1,
                    ),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () {},
                      child: const Center(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.visibility_outlined,
                              size: 18,
                              color: Color(0xFF64748B),
                            ),
                            SizedBox(width: 8),
                            Text(
                              'View Details',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ),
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

  // Enhanced helper method for item card info rows
  Widget _buildEnhancedInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: const Color(0xFF64748B)),
        const SizedBox(width: 8),
        SizedBox(
          width: 80,
          child: Text(
            label,
            style: const TextStyle(
              color: Color(0xFF64748B),
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1E293B),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTopNavBar(bool isMobile) {
    return Container(
      height: isMobile ? 72 : 64,
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 20 : 24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: const Color(0x0D000000),
            blurRadius: isMobile ? 8 : 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Enhanced hamburger menu for mobile
          if (isMobile)
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFD23F8D).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: IconButton(
                icon: const Icon(Icons.menu_rounded, color: Color(0xFFD23F8D)),
                onPressed: () {
                  _scaffoldKey.currentState?.openDrawer();
                },
              ),
            ),

          const SizedBox(width: 16),

          // Enhanced Search Bar for mobile
          Expanded(
            child: Container(
              height: isMobile ? 48 : 40,
              decoration: BoxDecoration(
                color: isMobile ? const Color(0xFFF8FAFC) : Colors.white,
                borderRadius: BorderRadius.circular(isMobile ? 16 : 20),
                border: Border.all(
                  color: isMobile
                      ? const Color(0xFFE2E8F0)
                      : const Color(0xFFE0E0E0),
                ),
                boxShadow: isMobile
                    ? [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.02),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: isMobile
                      ? 'Search anything...'
                      : 'Search transactions',
                  hintStyle: TextStyle(
                    color: Colors.grey[400],
                    fontSize: isMobile ? 16 : 14,
                  ),
                  prefixIcon: Container(
                    padding: const EdgeInsets.all(12),
                    child: Icon(
                      Icons.search_rounded,
                      color: isMobile
                          ? const Color(0xFFD23F8D)
                          : Colors.grey[400],
                      size: isMobile ? 22 : 20,
                    ),
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    vertical: isMobile ? 14 : 10,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),

          // Enhanced Notification Icon for mobile
          Container(
            decoration: BoxDecoration(
              color: isMobile ? const Color(0xFFF8FAFC) : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Stack(
              children: [
                IconButton(
                  icon: Icon(
                    Icons.notifications_outlined,
                    size: isMobile ? 26 : 24,
                    color: isMobile ? const Color(0xFF64748B) : null,
                  ),
                  onPressed: () {},
                ),
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    width: isMobile ? 18 : 16,
                    height: isMobile ? 18 : 16,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFF6B6B), Color(0xFFEE5A24)],
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFF6B6B).withOpacity(0.3),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        '1',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isMobile ? 11 : 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Enhanced Message Icon - Hide on very small screens
          if (!isMobile || MediaQuery.of(context).size.width > 360)
            Container(
              decoration: BoxDecoration(
                color: isMobile ? const Color(0xFFF8FAFC) : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Stack(
                children: [
                  IconButton(
                    icon: Icon(
                      Icons.email_outlined,
                      size: isMobile ? 26 : 24,
                      color: isMobile ? const Color(0xFF64748B) : null,
                    ),
                    onPressed: () {},
                  ),
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      width: isMobile ? 18 : 16,
                      height: isMobile ? 18 : 16,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF10AC84), Color(0xFF1DD1A1)],
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF10AC84).withOpacity(0.3),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          '1',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: isMobile ? 11 : 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

          if (isMobile) const SizedBox(width: 8),

          // Enhanced User Profile for mobile
          if (isMobile)
            Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFD23F8D), Color(0xFFE91E63)],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: CircleAvatar(
                radius: 20,
                backgroundColor: Colors.white,
                child: CircleAvatar(
                  radius: 18,
                  backgroundColor: const Color(0xFFD23F8D),
                  child: const Text(
                    'ND',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            )
          else
            Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: Theme.of(context).primaryColor,
                  child: const Text(
                    'ND',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  'ndap',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
              ],
            ),
        ],
      ),
    );
  }

  // Enhanced tasks section for mobile with modern design
  Widget _buildEnhancedTasksSection() {
    final tasks = [
      {
        'priority': 'High Priority',
        'title': 'Stock Opname has not been performed',
        'date': '12/03/2025 09:41',
        'status': 'Needs Attention',
        'statusColor': Colors.red,
        'icon': Icons.inventory_2_outlined,
        'iconColor': Colors.red,
        'bgColor': const Color(0xFFFFEBEE),
      },
      {
        'priority': 'Medium Priority',
        'title': 'PO-2024-0125 awaiting acceptance from PT. K...',
        'date': '12/03/2025 09:41',
        'status': 'Waiting for Action',
        'statusColor': Colors.orange,
        'icon': Icons.pending_actions_outlined,
        'iconColor': Colors.orange,
        'bgColor': const Color(0xFFFFF3E0),
      },
      {
        'priority': 'High Priority',
        'title': 'PO-2025-0222 awaiting acceptance from PT. K...',
        'date': '12/03/2025 09:41',
        'status': 'Needs Attention',
        'statusColor': Colors.red,
        'icon': Icons.priority_high_outlined,
        'iconColor': Colors.red,
        'bgColor': const Color(0xFFFFEBEE),
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Enhanced section header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFD23F8D).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.task_alt_rounded,
                  color: Color(0xFFD23F8D),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Recent Tasks',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFD23F8D).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${tasks.length} tasks',
                  style: const TextStyle(
                    color: Color(0xFFD23F8D),
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),

        // Enhanced task cards
        ...tasks.asMap().entries.map((entry) {
          final index = entry.key;
          final task = entry.value;
          return AnimatedContainer(
            duration: Duration(milliseconds: 300 + (index * 150)),
            child: _buildEnhancedTaskCard(task),
          );
        }),

        // View all tasks button
        Container(
          margin: const EdgeInsets.only(top: 20),
          width: double.infinity,
          height: 56,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: const Color(0xFFD23F8D).withOpacity(0.3),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {},
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.list_alt_outlined,
                    color: Color(0xFFD23F8D),
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'View All Tasks',
                    style: TextStyle(
                      color: Color(0xFFD23F8D),
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(
                    Icons.arrow_forward_ios,
                    color: Color(0xFFD23F8D),
                    size: 16,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Enhanced task card for mobile
  Widget _buildEnhancedTaskCard(Map<String, dynamic> task) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: (task['statusColor'] as Color).withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {},
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with priority and status
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: task['bgColor'] as Color,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        task['icon'] as IconData,
                        color: task['iconColor'] as Color,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            task['priority'],
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: task['statusColor'] as Color,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: (task['statusColor'] as Color).withOpacity(
                                0.1,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              task['status'],
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: task['statusColor'] as Color,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Task title
                Text(
                  task['title'],
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1E293B),
                    height: 1.4,
                  ),
                ),

                const SizedBox(height: 12),

                // Date and action
                Row(
                  children: [
                    Icon(
                      Icons.schedule_outlined,
                      size: 16,
                      color: Colors.grey[600],
                    ),
                    const SizedBox(width: 6),
                    Text(
                      task['date'],
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                    ),
                    const Spacer(),
                    Icon(
                      Icons.arrow_forward_ios,
                      size: 14,
                      color: Colors.grey[400],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTasksSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            // ignore: deprecated_member_use
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Tasks',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              TextButton.icon(
                onPressed: () {},
                icon: const Text('Show All'),
                label: const Icon(Icons.arrow_forward, size: 16),
                style: TextButton.styleFrom(foregroundColor: Colors.grey[600]),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Task Cards
          const TaskCard(
            priority: 'High Priority',
            title: 'Stock Opname has not been performed',
            date: '12/03/2025 09:41',
            status: 'Needs Attention',
            statusColor: Colors.red,
            icon: Icons.error_outline,
            iconColor: Colors.red,
          ),
          const Divider(height: 24),
          const TaskCard(
            priority: 'Medium Priority',
            title: 'PO-2024-0125 awaiting acceptance from PT. K...',
            date: '12/03/2025 09:41',
            status: 'Waiting for Action',
            statusColor: Colors.orange,
            icon: Icons.warning_amber_outlined,
            iconColor: Colors.orange,
          ),
          const Divider(height: 24),
          const TaskCard(
            priority: 'High Priority',
            title: 'PO-2025-0222 awaiting acceptance from PT. K...',
            date: '12/03/2025 09:41',
            status: 'Needs Attention',
            statusColor: Colors.red,
            icon: Icons.error_outline,
            iconColor: Colors.red,
          ),
        ],
      ),
    );
  }

  // Stats cards for mobile view - grid layout with action buttons
  Widget _buildEnhancedStatsCardsMobile() {
    // Adapt layout based on the available width. When the usable width is
    // extremely narrow we fall back to a single-column list to guarantee that
    // no horizontal overflow can ever occur.
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool veryNarrow = constraints.maxWidth < 360;

        if (veryNarrow) {
          return Column(
            children: [
              _buildMobileStatsCard(
                title: 'Outstanding PO',
                value: '3',
                onPressed: _navigateToPOPage,
                isSmall: false,
              ),
              const SizedBox(height: 16),
              _buildMobileStatsCard(
                title: 'Outstanding Direct Purchase',
                value: '5',
                onPressed: _navigateToDirectPurchasePage,
                isSmall: false,
              ),
              const SizedBox(height: 16),
              _buildMobileStatsCard(
                title: 'Outstanding Transfer Out',
                value: '8',
                onPressed: _navigateToTransferOutPage,
                isSmall: false,
              ),
            ],
          );
        }

        // Default two-column + one-row layout for typical phone widths.
        return Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildMobileStatsCard(
                    title: 'Outstanding PO',
                    value: '3',
                    onPressed: _navigateToPOPage,
                    isSmall: true,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildMobileStatsCard(
                    title: 'Outstanding Direct Purchase',
                    value: '5',
                    onPressed: _navigateToDirectPurchasePage,
                    isSmall: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildMobileStatsCard(
              title: 'Outstanding Transfer Out',
              value: '8',
              onPressed: _navigateToTransferOutPage,
              isSmall: false,
            ),
          ],
        );
      },
    );
  }

  // Enhanced mobile stats card with clean design
  Widget _buildMobileStatsCard({
    required String title,
    required String value,
    required VoidCallback onPressed,
    required bool isSmall,
  }) {
    // Different icons for each card type
    IconData cardIcon;
    Color accentColor;

    if (title.contains('PO')) {
      cardIcon = Icons.shopping_cart_outlined;
      accentColor = const Color(0xFF475569);
    } else if (title.contains('Direct Purchase')) {
      cardIcon = Icons.local_mall_outlined;
      accentColor = const Color(0xFF475569);
    } else {
      cardIcon = Icons.swap_horiz_outlined;
      accentColor = const Color(0xFF475569);
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onPressed,
          child: Padding(
            padding: EdgeInsets.all(isSmall ? 16 : 20),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: isSmall ? 13 : 14,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF64748B),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: isSmall ? 8 : 10),
                      Text(
                        value,
                        style: TextStyle(
                          fontSize: isSmall ? 24 : 32,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF1E293B),
                        ),
                      ),
                      SizedBox(height: isSmall ? 8 : 10),
                      Row(
                        children: [
                          Text(
                            'View Details',
                            style: TextStyle(
                              fontSize: isSmall ? 12 : 13,
                              fontWeight: FontWeight.w500,
                              color: accentColor,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.arrow_forward_ios,
                            color: accentColor,
                            size: isSmall ? 12 : 14,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.all(isSmall ? 10 : 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    cardIcon,
                    color: accentColor,
                    size: isSmall ? 20 : 24,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Vertical stats cards for desktop/tablet
  Widget _buildStatsCardsVertical() {
    return Column(
      children: [
        // First row - 2 cards
        Row(
          children: [
            // Outstanding PO
            Expanded(
              child: _buildStatsCardWithAction(
                title: 'Outstanding PO',
                value: '3',
                onPressed: _navigateToPOPage,
              ),
            ),
            const SizedBox(width: 16),

            // Outstanding Direct Purchase
            Expanded(
              child: _buildStatsCardWithAction(
                title: 'Outstanding Direct Purchase',
                value: '5',
                onPressed: _navigateToDirectPurchasePage,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Second row - 1 card
        _buildStatsCardWithAction(
          title: 'Outstanding Transfer Out',
          value: '8',
          onPressed: _navigateToTransferOutPage,
        ),
      ],
    );
  }

  // Stats card with action button for desktop/tablet
  Widget _buildStatsCardWithAction({
    required String title,
    required String value,
    required VoidCallback onPressed,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            // ignore: deprecated_member_use
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontSize: 14, color: Colors.grey[700])),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFD23F8D),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Navigation functions for the buttons
  void _navigateToPOPage() {
    // Navigate to PO page
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Navigating to Purchase Orders')),
    );
    // In a real app, you would use Navigator to navigate to the PO page
    // Navigator.push(context, MaterialPageRoute(builder: (context) => POPage()));
  }

  void _navigateToDirectPurchasePage() {
    // Navigate to Direct Purchase page
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Navigating to Direct Purchase')),
    );
    // In a real app, you would use Navigator to navigate to the Direct Purchase page
    // Navigator.push(context, MaterialPageRoute(builder: (context) => DirectPurchasePage()));
  }

  void _navigateToTransferOutPage() {
    // Navigate to Transfer Out page
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Navigating to Transfer Out')));
    // In a real app, you would use Navigator to navigate to the Transfer Out page
    // Navigator.push(context, MaterialPageRoute(builder: (context) => TransferOutPage()));
  }
}
