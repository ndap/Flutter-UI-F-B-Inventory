import 'package:flutter/material.dart';
import '../../../utils/responsive.dart';
import '../../../widgets/dashboard/top_nav_bar.dart';
import '../../../widgets//dashboard/sidebar.dart';
import 'add_direct_purchase_dialog.dart';
import 'direct_purchase_utils.dart';

class DirectPurchaseScreen extends StatefulWidget {
  const DirectPurchaseScreen({super.key});

  @override
  State<DirectPurchaseScreen> createState() => _DirectPurchaseScreenState();
}

class _DirectPurchaseScreenState extends State<DirectPurchaseScreen> with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _searchController = TextEditingController();
  late TabController _tabController;

  // Sample data for the requests
  final List<Map<String, dynamic>> _pendingRequests = [
    {
      'no': 'DP-2023-001',
      'supplier': 'ABC Store',
      'total': 'Rp 500.000',
      'status': 'Pending Approval',
    },
    {
      'no': 'DP-2023-002',
      'supplier': 'XYZ Mart',
      'total': 'Rp 750.000',
      'status': 'Pending Approval',
    },
  ];

  final List<Map<String, dynamic>> _approvedRequests = [
    {
      'no': 'DP-2023-003',
      'supplier': 'Super Market',
      'total': 'Rp 1.200.000',
      'status': 'Approved Accounting',
    },
    {
      'no': 'DP-2023-004',
      'supplier': 'Mega Store',
      'total': 'Rp 980.000',
      'status': 'Approved Accounting',
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      drawer: const Sidebar(),
      body: Responsive(
        mobile: _buildMobileLayout(),
        tablet: _buildTabletLayout(),
        desktop: _buildDesktopLayout(),
      ),
    );
  }

  Widget _buildMobileLayout() {
    return Column(
      children: [
        TopNavBar(
          isMobile: true,
          scaffoldKey: _scaffoldKey,
          showMenuButton: true,
        ),
        Expanded(child: _buildMaterialRequestContent(true, false)),
      ],
    );
  }

  Widget _buildTabletLayout() {
    return Column(
      children: [
        TopNavBar(
          isMobile: false,
          scaffoldKey: _scaffoldKey,
          showMenuButton: true,
        ),
        Expanded(child: _buildMaterialRequestContent(false, true)),
      ],
    );
  }

  Widget _buildDesktopLayout() {
    return Row(
      children: [
        const Sidebar(),
        Expanded(
          child: Column(
            children: [
              TopNavBar(
                isMobile: false,
                scaffoldKey: _scaffoldKey,
                showMenuButton: false,
              ),
              Expanded(child: _buildMaterialRequestContent(false, false)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMaterialRequestContent(bool isMobile, bool isTablet) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 12 : 24),
      margin: isMobile ? const EdgeInsets.symmetric(horizontal: 4) : null,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Add Material Request Title
          Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: Text(
              "Direct Purchase",
              style: TextStyle(
                fontSize: isMobile ? 24 : 28,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF111827),
              ),
            ),
          ),

          // Header with Search and Actions
          Container(
            padding: EdgeInsets.all(isMobile ? 12 : 24),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Color(0xFFF1F5F9), width: 1),
              ),
            ),
            child: Column(
              children: [
                if (isMobile) ...[
                  // Mobile: Stack vertically
                  Container(
                    height: 48,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8F9FA),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                    ),
                    child: TextField(
                      controller: _searchController,
                      decoration: const InputDecoration(
                        hintText: 'Search',
                        hintStyle: TextStyle(color: Color(0xFF9CA3AF)),
                        prefixIcon: Icon(
                          Icons.search,
                          color: Color(0xFF9CA3AF),
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 15),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: DirectPurchaseUtils.buildFilterButton()),
                      const SizedBox(width: 16),
                      Expanded(flex: 2, child: _buildAddButton(isMobile)),
                    ],
                  ),
                ] else ...[
                  // Desktop & Tablet: Single row
                  Row(
                    children: [
                      // Search Field
                      Expanded(
                        child: Container(
                          height: 48,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8F9FA),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFE5E7EB)),
                          ),
                          child: TextField(
                            controller: _searchController,
                            decoration: const InputDecoration(
                              hintText: 'Search',
                              hintStyle: TextStyle(color: Color(0xFF9CA3AF)),
                              prefixIcon: Icon(
                                Icons.search,
                                color: Color(0xFF9CA3AF),
                              ),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(
                                vertical: 15,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),

                      // Filter Button
                      DirectPurchaseUtils.buildFilterButton(),
                      const SizedBox(width: 16),

                      // Add New Material Request Button
                      _buildAddButton(isMobile),
                    ],
                  ),
                ],
              ],
            ),
          ),

          // Tabs
          Container(
            padding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 24),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Color(0xFFF1F5F9), width: 1),
              ),
            ),
            child: TabBar(
              controller: _tabController,
              labelColor: const Color(0xFFE91E63),
              unselectedLabelColor: const Color(0xFF6B7280),
              indicatorColor: const Color(0xFFE91E63),
              indicatorWeight: 3,
              tabs: const [
                Tab(text: 'Outstanding'),
                Tab(text: 'Approved'),
              ],
            ),
          ),

          // Tab Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // Pending Requests Tab
                _pendingRequests.isEmpty
                    ? const Center(child: Text('No pending requests'))
                    : DirectPurchaseUtils.buildRequestTable(_pendingRequests, isMobile, isTablet),

                // Approved Requests Tab
                _approvedRequests.isEmpty
                    ? const Center(child: Text('No approved requests'))
                    : DirectPurchaseUtils.buildRequestTable(_approvedRequests, isMobile, isTablet),
              ],
            ),
          ),

          // Pagination
          Container(
            padding: EdgeInsets.all(isMobile ? 12 : 24),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: Color(0xFFF1F5F9), width: 1),
              ),
            ),
            child: isMobile
                ? Column(
                    children: [
                      const Text(
                        '1 - 10 of 13 Pages',
                        style: TextStyle(
                          color: Color(0xFF6B7280),
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          DirectPurchaseUtils.buildPaginationButton(Icons.chevron_left),
                          const SizedBox(width: 16),
                          DirectPurchaseUtils.buildPaginationButton(Icons.chevron_right),
                        ],
                      ),
                    ],
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        '1 - 10 of 13 Pages',
                        style: TextStyle(
                          color: Color(0xFF6B7280),
                          fontSize: 14,
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          DirectPurchaseUtils.buildPaginationButton(Icons.chevron_left),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE91E63),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              '1',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                                                        decoration: BoxDecoration(
                              border: Border.all(color: const Color(0xFFE5E7EB)),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              '2',
                              style: TextStyle(color: Color(0xFF6B7280)),
                            ),
                          ),
                          const SizedBox(width: 8),
                          DirectPurchaseUtils.buildPaginationButton(Icons.chevron_right),
                        ],
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddButton(bool isMobile) {
    return ElevatedButton.icon(
      onPressed: () => _showAddDirectPurchaseDialog(context),
      icon: const Icon(Icons.add, size: 20),
      label: Text(isMobile ? 'Add New' : 'Add New Direct Purchase'),
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFFE91E63),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        elevation: 0,
      ),
    );
  }

  void _showAddDirectPurchaseDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return const AddDirectPurchaseDialog();
      },
    );
  }
}