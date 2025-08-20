import 'package:flutter/material.dart';
import '../../widgets/sidebar.dart';
import '../../widgets/task_card.dart';
import '../../widgets/top_nav_bar.dart';
import '../../services/direct_purchase_service.dart';
import '../../models/direct_purchase.dart';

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

  // Selected tab for desktop item list
  String _selectedDesktopTab = 'Direct Purchase';

  // Direct Purchase data
  List<DirectPurchase> _directPurchases = [];
  bool _isLoadingDirectPurchases = false;

  // Expanded rows for desktop table
  final Set<String> _expandedRows = <String>{};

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
    _loadDirectPurchases();
  }

  Future<void> _loadDirectPurchases() async {
    setState(() {
      _isLoadingDirectPurchases = true;
    });

    try {
      final directPurchases = await DirectPurchaseService.getDirectPurchases();
      setState(() {
        _directPurchases = directPurchases;
        _isLoadingDirectPurchases = false;
      });
    } catch (e) {
      // If API fails, use sample data for testing
      setState(() {
        _directPurchases = _getSampleDirectPurchases();
        _isLoadingDirectPurchases = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Using sample data - API unavailable: $e'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
  }

  // Sample data for testing when API is not available
  List<DirectPurchase> _getSampleDirectPurchases() {
    return [
      DirectPurchase(
        id: 1,
        userId: '1',
        purchaseDate: '2024-03-15',
        supplier: 'PT. Supplier Utama',
        expenseType: 'Operational',
        notes: 'Pembelian rutin bulanan',
        totalAmount: '5000000',
        status: 'Pending',
        items: [],
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
        updatedAt: DateTime.now().subtract(const Duration(days: 1)),
        user: {'name': 'Admin User'},
        no: 'DP-2024-001',
      ),
      DirectPurchase(
        id: 2,
        userId: '1',
        purchaseDate: '2024-03-14',
        supplier: 'CV. Mitra Sejahtera',
        expenseType: 'Maintenance',
        notes: 'Pembelian spare part',
        totalAmount: '2500000',
        status: 'Approved',
        items: [],
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
        updatedAt: DateTime.now().subtract(const Duration(days: 2)),
        user: {'name': 'Admin User'},
        no: 'DP-2024-002',
      ),
      DirectPurchase(
        id: 3,
        userId: '1',
        purchaseDate: '2024-03-13',
        supplier: 'PT. Global Supply',
        expenseType: 'Inventory',
        notes: 'Restocking inventory',
        totalAmount: '7500000',
        status: 'Rejected',
        items: [],
        createdAt: DateTime.now().subtract(const Duration(days: 4)),
        updatedAt: DateTime.now().subtract(const Duration(days: 3)),
        user: {'name': 'Admin User'},
        no: 'DP-2024-003',
        remarks: 'Budget exceeded',
      ),
      DirectPurchase(
        id: 4,
        userId: '1',
        purchaseDate: '2024-03-12',
        supplier: 'UD. Berkah Jaya',
        expenseType: 'Office Supplies',
        notes: 'Pembelian alat tulis kantor',
        totalAmount: '1200000',
        status: 'Approved',
        items: [],
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
        updatedAt: DateTime.now().subtract(const Duration(days: 4)),
        user: {'name': 'Admin User'},
        no: 'DP-2024-004',
      ),
      DirectPurchase(
        id: 5,
        userId: '1',
        purchaseDate: '2024-03-11',
        supplier: 'PT. Tech Solutions',
        expenseType: 'IT Equipment',
        notes: 'Upgrade komputer kantor',
        totalAmount: '15000000',
        status: 'Pending',
        items: [],
        createdAt: DateTime.now().subtract(const Duration(days: 6)),
        updatedAt: DateTime.now().subtract(const Duration(days: 5)),
        user: {'name': 'Admin User'},
        no: 'DP-2024-005',
      ),
    ];
  }

  // Sample data for PO items
  List<Map<String, dynamic>> _getSamplePOItems() {
    return [
      {'name': 'Office Supplies', 'quantity': 10, 'price': 'Rp 500,000'},
      {'name': 'Computer Equipment', 'quantity': 2, 'price': 'Rp 4,000,000'},
    ];
  }

  // Sample data for Transfer items
  List<Map<String, dynamic>> _getSampleTransferItems() {
    return [
      {'name': 'Inventory Stock A', 'quantity': 50, 'price': 'Rp 2,500,000'},
      {'name': 'Inventory Stock B', 'quantity': 25, 'price': 'Rp 1,700,000'},
    ];
  }

  // Sample PO data
  List<Map<String, dynamic>> _getSamplePOData() {
    return [
      {
        'id': 'PO-2024-001',
        'date': '2024-03-16',
        'supplier': 'PT. Karya Anugerah',
        'amount': 'Rp 8,500,000',
        'status': 'Pending',
        'type': 'Purchase Order',
        'notes': 'Urgent order for office supplies',
        'expenseType': 'Operational',
        'items': _getSamplePOItems(),
      },
      {
        'id': 'PO-2024-002',
        'date': '2024-03-15',
        'supplier': 'CV. Maju Bersama',
        'amount': 'Rp 12,000,000',
        'status': 'Approved',
        'type': 'Purchase Order',
        'notes': 'Regular monthly procurement',
        'expenseType': 'Maintenance',
        'items': _getSamplePOItems(),
      },
      {
        'id': 'PO-2024-003',
        'date': '2024-03-14',
        'supplier': 'PT. Sentosa Jaya',
        'amount': 'Rp 6,750,000',
        'status': 'Rejected',
        'type': 'Purchase Order',
        'notes': 'Equipment upgrade project',
        'expenseType': 'Capital',
        'items': _getSamplePOItems(),
      },
    ];
  }

  // Sample Transfer Out data
  List<Map<String, dynamic>> _getSampleTransferOutData() {
    return [
      {
        'id': 'TO-2024-001',
        'date': '2024-03-16',
        'supplier': 'HAUS Surabaya',
        'amount': 'Rp 4,200,000',
        'status': 'Pending',
        'type': 'Transfer Out',
        'notes': 'Monthly stock redistribution',
        'expenseType': 'Inventory',
        'items': _getSampleTransferItems(),
      },
      {
        'id': 'TO-2024-002',
        'date': '2024-03-15',
        'supplier': 'HAUS Bandung',
        'amount': 'Rp 7,800,000',
        'status': 'Approved',
        'type': 'Transfer Out',
        'notes': 'Emergency stock transfer',
        'expenseType': 'Operational',
        'items': _getSampleTransferItems(),
      },
      {
        'id': 'TO-2024-003',
        'date': '2024-03-14',
        'supplier': 'HAUS Medan',
        'amount': 'Rp 3,500,000',
        'status': 'In Transit',
        'type': 'Transfer Out',
        'notes': 'Quarterly inventory balance',
        'expenseType': 'Inventory',
        'items': _getSampleTransferItems(),
      },
    ];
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
        bool isTablet =
            constraints.maxWidth > 768 && constraints.maxWidth <= 1024;
        bool isMobile = constraints.maxWidth <= 768;
        bool showSidebar = isDesktop;

        return Scaffold(
          key: _scaffoldKey,
          backgroundColor: isMobile
              ? const Color(0xFFF5F5F5)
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
                      TopNavBar(
                        isMobile: !showSidebar,
                        scaffoldKey: _scaffoldKey,
                        showMenuButton: !showSidebar,
                        searchController: _searchController,
                      ),

                      // Dashboard Content
                      Expanded(
                        child: RefreshIndicator(
                          onRefresh: _loadDirectPurchases,
                          color: const Color(0xFFE91E63),
                          child: SingleChildScrollView(
                            padding: EdgeInsets.all(
                              isMobile ? 20 : (isTablet ? 32 : 40),
                            ),
                            physics: const AlwaysScrollableScrollPhysics(),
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
                                  SizedBox(
                                    height: isMobile
                                        ? 32
                                        : (isTablet ? 32 : 40),
                                  ),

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
                                    SizedBox(
                                      height: isMobile
                                          ? 32
                                          : (isTablet ? 32 : 40),
                                    ),
                                  ],

                                  // Open Item List - Use responsive version
                                  _buildResponsiveItemList(isMobile),
                                ],
                              ),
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
        color: const Color(0xFFE91E63),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFE91E63).withOpacity(0.3),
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
      return _buildDesktopItemList();
    }
  }

  // Desktop item list with all types (DP, PO, Transfer Out)
  Widget _buildDesktopItemList() {
    // Get data based on selected tab
    List<Map<String, dynamic>> currentItems = [];

    switch (_selectedDesktopTab) {
      case 'Direct Purchase':
        currentItems = _directPurchases
            .map(
              (dp) => {
                'id': dp.no ?? 'DP-${dp.id}',
                'date': dp.getFormattedPurchaseDate(),
                'supplier': dp.supplier,
                'amount': dp.getFormattedTotalAmount(),
                'status': dp.status,
                'type': 'Direct Purchase',
                'icon': Icons.local_mall_outlined,
                'color': const Color(0xFF8B5CF6),
                'notes': dp.notes,
                'expenseType': dp.expenseType,
                'items': dp.items,
              },
            )
            .toList();
        break;
      case 'Purchase Order':
        currentItems = _getSamplePOData()
            .map(
              (po) => {
                ...po,
                'icon': Icons.shopping_cart_outlined,
                'color': const Color(0xFF3B82F6),
                'notes': 'Purchase order for operational needs',
                'expenseType': 'Operational',
                'items': _getSamplePOItems(),
              },
            )
            .toList();
        break;
      case 'Transfer Out':
        currentItems = _getSampleTransferOutData()
            .map(
              (to) => {
                ...to,
                'icon': Icons.swap_horiz_outlined,
                'color': const Color(0xFF10B981),
              },
            )
            .toList();
        break;
    }

    // Sort by date (newest first)
    currentItems.sort((a, b) => b['date'].compareTo(a['date']));

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Enhanced Header
          Container(
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFF8FAFC), Color(0xFFE2E8F0)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE91E63).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.list_alt_rounded,
                        color: Color(0xFFE91E63),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Open Item List',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                        Text(
                          '${currentItems.length} ${_selectedDesktopTab.toLowerCase()} items',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Row(
                  children: [
                    if (_isLoadingDirectPurchases)
                      const Padding(
                        padding: EdgeInsets.only(right: 16),
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Color(0xFFE91E63),
                          ),
                        ),
                      ),
                    ElevatedButton.icon(
                      onPressed: _loadDirectPurchases,
                      icon: const Icon(Icons.refresh, size: 18),
                      label: const Text('Refresh'),
                      style: ElevatedButton.styleFrom(
                        foregroundColor: const Color(0xFF475569),
                        backgroundColor: Colors.white,
                        elevation: 0,
                        side: const BorderSide(color: Color(0xFFCBD5E1)),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Enhanced Table
          _buildEnhancedOpenItemTable(currentItems),

          // Enhanced Footer
          if (currentItems.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: Color(0xFFFAFAFA),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(12),
                  bottomRight: Radius.circular(12),
                ),
                border: Border(top: BorderSide(color: Color(0xFFE5E7EB))),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Showing ${currentItems.take(10).length} of ${currentItems.length} items',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF6B7280),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (currentItems.length > 10)
                    ElevatedButton(
                      onPressed: () {
                        // Navigate to full list
                      },
                      style: ElevatedButton.styleFrom(
                        foregroundColor: const Color(0xFFE91E63),
                        backgroundColor: Colors.white,
                        elevation: 0,
                        side: const BorderSide(color: Color(0xFFE91E63)),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 8,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      child: const Text(
                        'View All Items',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // Enhanced Open Item Table with tabs like in the image
  Widget _buildEnhancedOpenItemTable(List<Map<String, dynamic>> items) {
    return _buildTabularOpenItemList(items);
  }

  // Build tabular open item list with expandable rows
  Widget _buildTabularOpenItemList(List<Map<String, dynamic>> items) {
    if (_isLoadingDirectPurchases && _selectedDesktopTab == 'Direct Purchase') {
      return SizedBox(
        height: 500,
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: Color(0xFFE91E63)),
              SizedBox(height: 16),
              Text(
                'Loading items...',
                style: TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with title and filter button
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Open Item List',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1F2937),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFFD1D5DB)),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.tune, size: 16, color: Color(0xFF6B7280)),
                      SizedBox(width: 6),
                      Text(
                        'Filter',
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF6B7280),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Tab buttons
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                _buildFunctionalTabButton('Direct Purchase'),
                const SizedBox(width: 8),
                _buildFunctionalTabButton('Purchase Order'),
                const SizedBox(width: 8),
                _buildFunctionalTabButton('Transfer Out'),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Table Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: const BoxDecoration(
              color: Color(0xFFF9FAFB),
              border: Border(
                top: BorderSide(color: Color(0xFFE5E7EB), width: 1),
                bottom: BorderSide(color: Color(0xFFE5E7EB), width: 1),
              ),
            ),
            child: Row(
              children: [
                const Expanded(
                  flex: 1,
                  child: Text(
                    '',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: Color(0xFF374151),
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Row(
                    children: [
                      Text(
                        _getTableHeaderTitle(),
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color: Color(0xFF374151),
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.unfold_more,
                        size: 14,
                        color: Color(0xFF9CA3AF),
                      ),
                    ],
                  ),
                ),
                const Expanded(
                  flex: 2,
                  child: Row(
                    children: [
                      Text(
                        'Date',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color: Color(0xFF374151),
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(
                        Icons.unfold_more,
                        size: 14,
                        color: Color(0xFF9CA3AF),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Row(
                    children: [
                      Text(
                        _getSupplierHeaderTitle(),
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color: Color(0xFF374151),
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.unfold_more,
                        size: 14,
                        color: Color(0xFF9CA3AF),
                      ),
                    ],
                  ),
                ),
                const Expanded(
                  flex: 2,
                  child: Row(
                    children: [
                      Text(
                        'Status',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color: Color(0xFF374151),
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(
                        Icons.unfold_more,
                        size: 14,
                        color: Color(0xFF9CA3AF),
                      ),
                    ],
                  ),
                ),
                const Expanded(
                  flex: 2,
                  child: Text(
                    'Action',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: Color(0xFF374151),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Expandable Table Rows
          Container(
            constraints: const BoxConstraints(maxHeight: 600),
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: items.take(10).length,
              itemBuilder: (context, index) {
                final item = items[index];
                final itemId = item['id'] as String? ?? 'unknown_$index';
                final isExpanded = _expandedRows.contains(itemId);
                final isLastItem = index == items.take(10).length - 1;

                return Column(
                  children: [
                    // Main Row
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 16,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border(
                          bottom: BorderSide(
                            color: (isLastItem && !isExpanded)
                                ? Colors.transparent
                                : const Color(0xFFE5E7EB),
                            width: 1,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          // Expand/Collapse Button
                          Expanded(
                            flex: 1,
                            child: IconButton(
                              onPressed: () {
                                setState(() {
                                  if (isExpanded) {
                                    _expandedRows.remove(itemId);
                                  } else {
                                    _expandedRows.add(itemId);
                                  }
                                });
                              },
                              icon: Icon(
                                isExpanded
                                    ? Icons.keyboard_arrow_down
                                    : Icons.keyboard_arrow_right,
                                size: 20,
                                color: const Color(0xFF6B7280),
                              ),
                              style: IconButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: const Size(24, 24),
                              ),
                            ),
                          ),
                          // ID/Number
                          Expanded(
                            flex: 3,
                            child: Text(
                              itemId,
                              style: const TextStyle(
                                fontSize: 14,
                                color: Color(0xFF374151),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          // Date
                          Expanded(
                            flex: 2,
                            child: Text(
                              item['date'] as String? ?? 'N/A',
                              style: const TextStyle(
                                fontSize: 14,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                          ),
                          // Supplier/Destination
                          Expanded(
                            flex: 3,
                            child: Text(
                              item['supplier'] as String? ?? 'N/A',
                              style: const TextStyle(
                                fontSize: 14,
                                color: Color(0xFF6B7280),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          // Status
                          Expanded(
                            flex: 2,
                            child: _buildStatusChip(
                              item['status'] as String? ?? 'Unknown',
                            ),
                          ),
                          // Action
                          Expanded(
                            flex: 2,
                            child: ElevatedButton(
                              onPressed: () {
                                _showItemDetails(item);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFE91E63),
                                foregroundColor: Colors.white,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                              child: const Text(
                                'Detail',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Expanded Details
                    if (isExpanded) _buildExpandedDetails(item),
                  ],
                );
              },
            ),
          ),

          // Pagination footer
          Container(
            padding: const EdgeInsets.all(24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '1 - 10 of 13 Pages',
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                ),
                Row(
                  children: [
                    const Text(
                      'Page on',
                      style: TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFFD1D5DB)),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        '1',
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF374151),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(Icons.chevron_left, size: 20),
                      style: IconButton.styleFrom(
                        backgroundColor: const Color(0xFFF9FAFB),
                        foregroundColor: const Color(0xFF6B7280),
                        padding: const EdgeInsets.all(8),
                        minimumSize: const Size(32, 32),
                      ),
                    ),
                    const SizedBox(width: 4),
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(Icons.chevron_right, size: 20),
                      style: IconButton.styleFrom(
                        backgroundColor: const Color(0xFFF9FAFB),
                        foregroundColor: const Color(0xFF6B7280),
                        padding: const EdgeInsets.all(8),
                        minimumSize: const Size(32, 32),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Build Direct Purchase Table for Desktop (Legacy - keeping for reference)
  Widget _buildDirectPurchaseTable() {
    if (_isLoadingDirectPurchases) {
      return Container(
        height: 400,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: Color(0xFFE91E63)),
              SizedBox(height: 16),
              Text(
                'Loading direct purchases...',
                style: TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
              ),
            ],
          ),
        ),
      );
    }

    if (_directPurchases.isEmpty) {
      return Container(
        height: 400,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.inbox_outlined, size: 48, color: Colors.grey[400]),
              const SizedBox(height: 16),
              Text(
                'No direct purchases found',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Direct purchases will appear here once created',
                style: TextStyle(fontSize: 14, color: Colors.grey[500]),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Table Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            decoration: const BoxDecoration(
              color: Color(0xFFF8F9FA),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
              border: Border(bottom: BorderSide(color: Color(0xFFE5E7EB))),
            ),
            child: const Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Text(
                    'No. Direct Purchase',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: Color(0xFF374151),
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Date',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: Color(0xFF374151),
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    'Supplier',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: Color(0xFF374151),
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Total Amount',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: Color(0xFF374151),
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Status',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: Color(0xFF374151),
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Actions',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: Color(0xFF374151),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Table Rows
          SizedBox(
            height: 400,
            child: ListView.builder(
              itemCount: _directPurchases.take(10).length,
              itemBuilder: (context, index) {
                final dp = _directPurchases[index];
                final isLastItem =
                    index == _directPurchases.take(10).length - 1;

                Color statusColor;
                Color statusBgColor;
                switch (dp.status.toLowerCase()) {
                  case 'approved':
                    statusColor = const Color(0xFF16A34A);
                    statusBgColor = const Color(0xFFF0FDF4);
                    break;
                  case 'rejected':
                    statusColor = const Color(0xFFDC2626);
                    statusBgColor = const Color(0xFFFEF2F2);
                    break;
                  case 'pending':
                    statusColor = const Color(0xFFD97706);
                    statusBgColor = const Color(0xFFFEF3C7);
                    break;
                  default:
                    statusColor = const Color(0xFF6B7280);
                    statusBgColor = const Color(0xFFF3F4F6);
                }

                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: isLastItem
                            ? Colors.transparent
                            : const Color(0xFFE5E7EB),
                        width: 1,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Text(
                          dp.no ?? 'DP-${dp.id}',
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF374151),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          dp.getFormattedPurchaseDate(),
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: Text(
                          dp.supplier,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF6B7280),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          dp.getFormattedTotalAmount(),
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF374151),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: statusBgColor,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            dp.status,
                            style: TextStyle(
                              fontSize: 12,
                              color: statusColor,
                              fontWeight: FontWeight.w500,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              onPressed: () {
                                // View action
                              },
                              icon: const Icon(
                                Icons.visibility_outlined,
                                size: 18,
                              ),
                              style: IconButton.styleFrom(
                                backgroundColor: const Color(0xFFF3F4F6),
                                foregroundColor: const Color(0xFF6B7280),
                                padding: const EdgeInsets.all(8),
                                minimumSize: const Size(32, 32),
                              ),
                              tooltip: 'View Details',
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              onPressed: () {
                                // Edit action
                              },
                              icon: const Icon(Icons.edit_outlined, size: 18),
                              style: IconButton.styleFrom(
                                backgroundColor: const Color(
                                  0xFFE91E63,
                                ).withOpacity(0.1),
                                foregroundColor: const Color(0xFFE91E63),
                                padding: const EdgeInsets.all(8),
                                minimumSize: const Size(32, 32),
                              ),
                              tooltip: 'Edit',
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          // Pagination Footer
          if (_directPurchases.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: Color(0xFFE5E7EB))),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(12),
                  bottomRight: Radius.circular(12),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Showing ${_directPurchases.take(10).length} of ${_directPurchases.length} entries',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                  if (_directPurchases.length > 10)
                    Row(
                      children: [
                        Text(
                          'Page 1 of ${(_directPurchases.length / 10).ceil()}',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                        const SizedBox(width: 16),
                        IconButton(
                          onPressed: null,
                          icon: const Icon(Icons.chevron_left),
                          style: IconButton.styleFrom(
                            backgroundColor: const Color(0xFFF3F4F6),
                            foregroundColor: const Color(0xFF9CA3AF),
                            padding: const EdgeInsets.all(8),
                            minimumSize: const Size(32, 32),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          onPressed: () {
                            // Next page action
                          },
                          icon: const Icon(Icons.chevron_right),
                          style: IconButton.styleFrom(
                            backgroundColor: const Color(0xFFE91E63),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.all(8),
                            minimumSize: const Size(32, 32),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // Enhanced mobile-friendly item list with category filters
  Widget _buildEnhancedMobileItemList() {
    return _buildMobileItemListContent();
  }

  Widget _buildMobileItemListContent() {
    // Convert DirectPurchase data to display format
    final directPurchaseItems = _directPurchases.map((dp) {
      Color statusColor;
      IconData statusIcon;

      switch (dp.status.toLowerCase()) {
        case 'approved':
          statusColor = Colors.green;
          statusIcon = Icons.check_circle;
          break;
        case 'rejected':
          statusColor = Colors.red;
          statusIcon = Icons.cancel;
          break;
        case 'pending':
          statusColor = Colors.orange;
          statusIcon = Icons.pending_actions;
          break;
        default:
          statusColor = Colors.blue;
          statusIcon = Icons.info;
      }

      return {
        'id': dp.no ?? 'DP-${dp.id}',
        'date': dp.getFormattedPurchaseDate(),
        'supplier': dp.supplier,
        'amount': dp.getFormattedTotalAmount(),
        'status': dp.status,
        'icon': statusIcon,
        'color': statusColor,
        'type': 'Direct Purchase',
      };
    }).toList();

    // Sample data for other types (PO and Transfer Out)
    final otherItems = [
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

    // Combine all items
    final items = [...directPurchaseItems, ...otherItems];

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
                  color: const Color(0xFFE91E63).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.list_alt_rounded,
                  color: Color(0xFFE91E63),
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
                  color: const Color(0xFFE91E63).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${items.where((item) => _selectedCategory == 'All Items' || item['type'] == _selectedCategory).length} items',
                  style: const TextStyle(
                    color: Color(0xFFE91E63),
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
                        _selectedCategory =
                            category['name'] as String? ?? 'Unknown';
                      });
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFFE91E63)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? const Color(0xFFE91E63)
                              : const Color(0xFFE2E8F0),
                          width: 1,
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: const Color(
                                    0xFFE91E63,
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
                            category['name'] as String? ?? 'Unknown',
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

        // Show loading indicator or filter and display items
        if (_isLoadingDirectPurchases)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 40),
            alignment: Alignment.center,
            child: Column(
              children: [
                const CircularProgressIndicator(color: Color(0xFFE91E63)),
                const SizedBox(height: 16),
                Text(
                  'Loading direct purchases...',
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                ),
              ],
            ),
          )
        else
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
                const Color(0xFFE91E63).withOpacity(0.1),
                const Color(0xFFD23F8D).withOpacity(0.1),
              ],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: const Color(0xFFE91E63).withOpacity(0.3),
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
                    color: Color(0xFFE91E63),
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'View All Items',
                    style: TextStyle(
                      color: Color(0xFFE91E63),
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(
                    Icons.arrow_forward_ios,
                    color: Color(0xFFE91E63),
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
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _showItemDetails(item),
          child: Padding(
            padding: const EdgeInsets.all(16),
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
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE91E63).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Icon(
                              item['icon'] as IconData,
                              color: const Color(0xFFE91E63),
                              size: 14,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              item['id'],
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: (item['color'] as Color).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        item['status'],
                        style: TextStyle(
                          color: item['color'] as Color,
                          fontWeight: FontWeight.w600,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Info rows with enhanced styling
                _buildEnhancedInfoRow(
                  Icons.calendar_today_outlined,
                  'Date',
                  item['date'],
                ),
                const SizedBox(height: 8),
                _buildEnhancedInfoRow(
                  Icons.business_outlined,
                  'Supplier',
                  item['supplier'],
                ),
                const SizedBox(height: 8),
                _buildEnhancedInfoRow(
                  Icons.payments_outlined,
                  'Amount',
                  item['amount'],
                ),

                const SizedBox(height: 12),

                // Enhanced Details button
                Container(
                  height: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => _showItemDetails(item),
                      child: const Center(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.visibility_outlined,
                              size: 16,
                              color: Color(0xFF64748B),
                            ),
                            SizedBox(width: 6),
                            Text(
                              'View Details',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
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
        Icon(icon, size: 14, color: const Color(0xFF64748B)),
        const SizedBox(width: 8),
        SizedBox(
          width: 70,
          child: Text(
            label,
            style: const TextStyle(
              color: Color(0xFF64748B),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1E293B),
            ),
          ),
        ),
      ],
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
                  color: const Color(0xFFE91E63).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.task_alt_rounded,
                  color: Color(0xFFE91E63),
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
                  color: const Color(0xFFE91E63).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${tasks.length} tasks',
                  style: const TextStyle(
                    color: Color(0xFFE91E63),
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
              color: const Color(0xFFE91E63).withOpacity(0.3),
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
                    color: Color(0xFFE91E63),
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'View All Tasks',
                    style: TextStyle(
                      color: Color(0xFFE91E63),
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(
                    Icons.arrow_forward_ios,
                    color: Color(0xFFE91E63),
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
                value:
                    '${_directPurchases.where((dp) => dp.status.toLowerCase() == 'pending').length}',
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
                    value:
                        '${_directPurchases.where((dp) => dp.status.toLowerCase() == 'pending').length}',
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
      accentColor = const Color(0xFFE91E63);
    } else if (title.contains('Direct Purchase')) {
      cardIcon = Icons.local_mall_outlined;
      accentColor = const Color(0xFFE91E63);
    } else {
      cardIcon = Icons.swap_horiz_outlined;
      accentColor = const Color(0xFFE91E63);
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
                          color: Colors.black,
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
                              color: Colors.black,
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
                    color: const Color(0xFFE91E63).withOpacity(0.1),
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
                value:
                    '${_directPurchases.where((dp) => dp.status.toLowerCase() == 'pending').length}',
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

  // Helper methods for improved desktop table
  String _getTableHeaderTitle() {
    switch (_selectedDesktopTab) {
      case 'Direct Purchase':
        return 'DP Number';
      case 'Purchase Order':
        return 'PO Number';
      case 'Transfer Out':
        return 'TO Number';
      default:
        return 'Number';
    }
  }

  String _getSupplierHeaderTitle() {
    switch (_selectedDesktopTab) {
      case 'Transfer Out':
        return 'Destination';
      default:
        return 'Supplier';
    }
  }

  // Functional tab button with state management
  Widget _buildFunctionalTabButton(String title) {
    final isActive = _selectedDesktopTab == title;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedDesktopTab = title;
          _expandedRows.clear(); // Clear expanded rows when switching tabs
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFFE91E63) : const Color(0xFFF8F9FA),
          borderRadius: BorderRadius.circular(8),
          border: isActive ? null : Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 14,
            color: isActive ? Colors.white : const Color(0xFF6B7280),
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  // Build status chip with appropriate colors
  Widget _buildStatusChip(String status) {
    Color statusColor;
    Color statusBgColor;

    switch (status.toLowerCase()) {
      case 'approved':
        statusColor = const Color(0xFF16A34A);
        statusBgColor = const Color(0xFFF0FDF4);
        break;
      case 'rejected':
        statusColor = const Color(0xFFDC2626);
        statusBgColor = const Color(0xFFFEF2F2);
        break;
      case 'pending':
        statusColor = const Color(0xFFD97706);
        statusBgColor = const Color(0xFFFEF3C7);
        break;
      case 'in transit':
        statusColor = const Color(0xFF3B82F6);
        statusBgColor = const Color(0xFFEFF6FF);
        break;
      default:
        statusColor = const Color(0xFF6B7280);
        statusBgColor = const Color(0xFFF3F4F6);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: statusBgColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: 12,
          color: statusColor,
          fontWeight: FontWeight.w600,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  // Build expanded details section
  Widget _buildExpandedDetails(Map<String, dynamic> item) {
    final bool isMobile = MediaQuery.of(context).size.width < 768;

    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
      ),
      margin: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Section
          Container(
            padding: EdgeInsets.all(isMobile ? 16 : 20),
            decoration: BoxDecoration(
              color: const Color(0xFFE91E63).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE91E63),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    _getItemIcon(item['type']),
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
                        '${item['type']} Details',
                        style: TextStyle(
                          fontSize: isMobile ? 16 : 18,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF1E293B),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'ID: ${item['id'] ?? 'N/A'}',
                        style: TextStyle(
                          fontSize: isMobile ? 12 : 14,
                          color: const Color(0xFF64748B),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                _buildStatusBadge(item['status'] ?? 'Unknown'),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Information Section
          Container(
            padding: EdgeInsets.all(isMobile ? 16 : 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE91E63).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.info_outline,
                        color: Color(0xFFE91E63),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Information',
                      style: TextStyle(
                        fontSize: isMobile ? 16 : 18,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF1E293B),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (isMobile)
                  Column(
                    children: [
                      _buildEnhancedDetailRow('Date', item['date'] ?? 'N/A'),
                      _buildEnhancedDetailRow(
                        'Amount',
                        item['amount'] ?? 'N/A',
                      ),
                      _buildEnhancedDetailRow('Type', item['type'] ?? 'N/A'),
                      if (item['expenseType'] != null)
                        _buildEnhancedDetailRow(
                          'Expense Type',
                          item['expenseType'],
                        ),
                      if (item['supplier'] != null)
                        _buildEnhancedDetailRow(
                          _getSupplierHeaderTitle(),
                          item['supplier'],
                        ),
                      if (item['notes'] != null &&
                          item['notes'].toString().isNotEmpty)
                        _buildEnhancedDetailRow('Notes', item['notes']),
                    ],
                  )
                else
                  Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _buildEnhancedDetailRow(
                              'Date',
                              item['date'] ?? 'N/A',
                            ),
                          ),
                          const SizedBox(width: 24),
                          Expanded(
                            child: _buildEnhancedDetailRow(
                              'Amount',
                              item['amount'] ?? 'N/A',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _buildEnhancedDetailRow(
                              'Type',
                              item['type'] ?? 'N/A',
                            ),
                          ),
                          const SizedBox(width: 24),
                          Expanded(
                            child: _buildEnhancedDetailRow(
                              'Expense Type',
                              item['expenseType'] ?? 'N/A',
                            ),
                          ),
                        ],
                      ),
                      if (item['supplier'] != null) ...[
                        const SizedBox(height: 16),
                        _buildEnhancedDetailRow(
                          _getSupplierHeaderTitle(),
                          item['supplier'],
                        ),
                      ],
                      if (item['notes'] != null &&
                          item['notes'].toString().isNotEmpty) ...[
                        const SizedBox(height: 16),
                        _buildEnhancedDetailRow('Notes', item['notes']),
                      ],
                    ],
                  ),
              ],
            ),
          ),

          // Items Section
          if ((item['items'] as List?)?.isNotEmpty == true) ...[
            const SizedBox(height: 20),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: EdgeInsets.all(isMobile ? 16 : 20),
                    decoration: const BoxDecoration(
                      color: Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(12),
                        topRight: Radius.circular(12),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE91E63).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.inventory_2_outlined,
                            color: Color(0xFFE91E63),
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Items (${(item['items'] as List).length})',
                          style: TextStyle(
                            fontSize: isMobile ? 16 : 18,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF1E293B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  ...(item['items'] as List)
                      .take(3)
                      .toList()
                      .asMap()
                      .entries
                      .map((entry) {
                        int index = entry.key;
                        var itemDetail = entry.value;
                        return _buildEnhancedItemCardForDetail(
                          itemDetail,
                          index,
                          isMobile,
                        );
                      }),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child: Text(
            '$label:',
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF6B7280),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 13, color: Color(0xFF374151)),
          ),
        ),
      ],
    );
  }

  // Enhanced detail row widget
  Widget _buildEnhancedDetailRow(
    String label,
    String value, {
    bool isStatus = false,
    String? status,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Color(0xFF64748B),
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          if (isStatus && status != null)
            _buildStatusBadge(status)
          else
            Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1E293B),
              ),
            ),
        ],
      ),
    );
  }

  // Get icon based on item type
  IconData _getItemIcon(String? type) {
    switch (type?.toLowerCase()) {
      case 'direct purchase':
        return Icons.receipt_long;
      case 'grpo':
        return Icons.inventory;
      case 'material request':
        return Icons.shopping_cart;
      case 'stock opname':
        return Icons.assessment;
      case 'transfer':
        return Icons.swap_horiz;
      case 'waste':
        return Icons.delete_outline;
      default:
        return Icons.description;
    }
  }

  // Build status badge
  Widget _buildStatusBadge(String status) {
    Color backgroundColor;
    Color textColor;
    IconData icon;

    switch (status.toLowerCase()) {
      case 'pending':
      case 'draft':
        backgroundColor = const Color(0xFFFEF3C7);
        textColor = const Color(0xFFD97706);
        icon = Icons.schedule_outlined;
        break;
      case 'approved':
        backgroundColor = const Color(0xFFF0FDF4);
        textColor = const Color(0xFF16A34A);
        icon = Icons.check_circle_outline;
        break;
      case 'rejected':
        backgroundColor = const Color(0xFFFEF2F2);
        textColor = const Color(0xFFDC2626);
        icon = Icons.cancel_outlined;
        break;
      default:
        backgroundColor = const Color(0xFFF1F5F9);
        textColor = const Color(0xFF64748B);
        icon = Icons.help_outline;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: textColor, size: 16),
          const SizedBox(width: 6),
          Text(
            status[0].toUpperCase() + status.substring(1),
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  // Build enhanced item card for detail view
  Widget _buildEnhancedItemCardForDetail(
    Map<String, dynamic> itemDetail,
    int index,
    bool isMobile,
  ) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color:
                index ==
                    2 // Only show border if not last item (we show max 3 items)
                ? Colors.transparent
                : const Color(0xFFE2E8F0),
            width: 1,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  itemDetail['name'] ?? 'Item',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE91E63),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  itemDetail['unit'] ?? '-',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          if (itemDetail['description'] != null &&
              itemDetail['description'].toString().isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              itemDetail['description'],
              style: const TextStyle(color: Color(0xFF64748B), fontSize: 14),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Qty: ${itemDetail['quantity'] ?? 1}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF10B981),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF3B82F6).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  itemDetail['price'] ?? 'N/A',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF3B82F6),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Show item details dialog
  void _showItemDetails(Map<String, dynamic> item) {
    final bool isMobile = MediaQuery.of(context).size.width < 768;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.all(isMobile ? 16 : 40),
          child: Container(
            width: isMobile ? double.infinity : 800,
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.9,
              maxWidth: isMobile ? double.infinity : 800,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(isMobile ? 16 : 20),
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
                _buildDetailHeader(context, item, isMobile),
                Flexible(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(isMobile ? 20 : 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Information Section
                        _buildDetailInfoSection(item, isMobile),
                        const SizedBox(height: 24),

                        // Items Section (if available)
                        if ((item['items'] as List?)?.isNotEmpty == true) ...[
                          _buildDetailItemsSection(item, isMobile),
                        ],
                      ],
                    ),
                  ),
                ),
                _buildDetailActionButtons(context, isMobile),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDetailHeader(
    BuildContext context,
    Map<String, dynamic> item,
    bool isMobile,
  ) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 20 : 32),
      decoration: BoxDecoration(
        color: const Color(0xFFE91E63),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(isMobile ? 16 : 20),
          topRight: Radius.circular(isMobile ? 16 : 20),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _getItemIcon(item['type']),
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${item['type']} Details',
                  style: TextStyle(
                    fontSize: isMobile ? 18 : 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'ID: ${item['id'] ?? 'N/A'}',
                  style: TextStyle(
                    fontSize: isMobile ? 14 : 16,
                    color: Colors.white.withOpacity(0.9),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(
              Icons.close_rounded,
              color: Colors.white,
              size: 24,
            ),
            style: IconButton.styleFrom(
              backgroundColor: Colors.white.withOpacity(0.2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailInfoSection(Map<String, dynamic> item, bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFE91E63).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.info_outline,
                  color: Color(0xFFE91E63),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Information',
                style: TextStyle(
                  fontSize: isMobile ? 16 : 18,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1E293B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (isMobile)
            Column(
              children: [
                _buildEnhancedDetailRow('Date', item['date'] ?? 'N/A'),
                _buildEnhancedDetailRow('Amount', item['amount'] ?? 'N/A'),
                _buildEnhancedDetailRow('Type', item['type'] ?? 'N/A'),
                if (item['expenseType'] != null)
                  _buildEnhancedDetailRow('Expense Type', item['expenseType']),
                if (item['supplier'] != null)
                  _buildEnhancedDetailRow(
                    _getSupplierHeaderTitle(),
                    item['supplier'],
                  ),
                _buildEnhancedDetailRow(
                  'Status',
                  '',
                  isStatus: true,
                  status: item['status'] ?? 'Unknown',
                ),
                if (item['notes'] != null &&
                    item['notes'].toString().isNotEmpty)
                  _buildEnhancedDetailRow('Notes', item['notes']),
              ],
            )
          else
            Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _buildEnhancedDetailRow(
                        'Date',
                        item['date'] ?? 'N/A',
                      ),
                    ),
                    const SizedBox(width: 24),
                    Expanded(
                      child: _buildEnhancedDetailRow(
                        'Amount',
                        item['amount'] ?? 'N/A',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildEnhancedDetailRow(
                        'Type',
                        item['type'] ?? 'N/A',
                      ),
                    ),
                    const SizedBox(width: 24),
                    Expanded(
                      child: _buildEnhancedDetailRow(
                        'Expense Type',
                        item['expenseType'] ?? 'N/A',
                      ),
                    ),
                  ],
                ),
                if (item['supplier'] != null) ...[
                  const SizedBox(height: 16),
                  _buildEnhancedDetailRow(
                    _getSupplierHeaderTitle(),
                    item['supplier'],
                  ),
                ],
                const SizedBox(height: 16),
                _buildEnhancedDetailRow(
                  'Status',
                  '',
                  isStatus: true,
                  status: item['status'] ?? 'Unknown',
                ),
                if (item['notes'] != null &&
                    item['notes'].toString().isNotEmpty) ...[
                  const SizedBox(height: 16),
                  _buildEnhancedDetailRow('Notes', item['notes']),
                ],
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildDetailItemsSection(Map<String, dynamic> item, bool isMobile) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(isMobile ? 16 : 20),
            decoration: const BoxDecoration(
              color: Color(0xFFF8FAFC),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE91E63).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.inventory_2_outlined,
                    color: Color(0xFFE91E63),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Items (${(item['items'] as List).length})',
                  style: TextStyle(
                    fontSize: isMobile ? 16 : 18,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1E293B),
                  ),
                ),
              ],
            ),
          ),
          ...(item['items'] as List).take(3).toList().asMap().entries.map((
            entry,
          ) {
            int index = entry.key;
            var itemDetail = entry.value;
            return _buildEnhancedItemCardForDetail(itemDetail, index, isMobile);
          }),
        ],
      ),
    );
  }

  Widget _buildDetailActionButtons(BuildContext context, bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 20 : 32),
      decoration: const BoxDecoration(
        color: Color(0xFFF8FAFC),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
        border: Border(top: BorderSide(color: Color(0xFFE2E8F0), width: 1)),
      ),
      child: SizedBox(
        width: double.infinity,
        child: OutlinedButton(
          onPressed: () => Navigator.of(context).pop(),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF64748B),
            side: const BorderSide(color: Color(0xFFE2E8F0), width: 1),
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: const Text(
            'Tutup',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }

  // Legacy tab button (keeping for compatibility)
  Widget _buildTabButton(String title, bool isActive) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: isActive ? const Color(0xFFE91E63) : const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(8),
        border: isActive ? null : Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          color: isActive ? Colors.white : const Color(0xFF6B7280),
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
