import 'package:flutter/material.dart';
import '../../../widgets/sidebar.dart';
import '../../../widgets/mobile_drawer.dart';
import '../../../widgets/top_nav_bar.dart';
import '../../../utils/responsive.dart';
import 'waste_utils.dart';
import 'add_waste_dialog.dart';
import 'waste_detail.dart';
import 'widgets/index.dart' as widgets;

class WasteScreen extends StatefulWidget {
  const WasteScreen({super.key});

  @override
  State<WasteScreen> createState() => _WasteScreenState();
}

class _WasteScreenState extends State<WasteScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _topSearchController = TextEditingController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Sample data for pending requests
  late List<Map<String, dynamic>> _pendingRequests;

  // Sample data for approved requests
  late List<Map<String, dynamic>> _approvedRequests;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    // Sample data for pending requests
    _pendingRequests = [
      {
        'no': 'WS-2024-001',
        'date': '15/01/2024',
        'outlet': 'Outlet Jakarta',
        'qty': '3',
        'status': 'Pending',
        'id': 1,
      },
      {
        'no': 'WS-2024-003',
        'date': '17/01/2024',
        'outlet': 'Outlet Surabaya',
        'qty': '1',
        'status': 'Draft',
        'id': 3,
      },
    ];

    // Sample data for approved requests
    _approvedRequests = [
      {
        'no': 'WS-2024-002',
        'date': '16/01/2024',
        'outlet': 'Outlet Bandung',
        'qty': '2',
        'status': 'Approved',
        'id': 2,
      },
      {
        'no': 'WS-2024-004',
        'date': '18/01/2024',
        'outlet': 'Outlet Medan',
        'qty': '2',
        'status': 'Rejected',
        'id': 4,
      },
    ];
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    _topSearchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isMobile = Responsive.isMobile(context);
    final bool isTablet = Responsive.isTablet(context);

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: isMobile ? const Color(0xFFF8FAFC) : Colors.white,
      drawer: isMobile || isTablet ? const MobileDrawer() : null,
      floatingActionButton: isMobile ? _buildFloatingActionButton() : null,
      body: Responsive(
        mobile: _buildMobileLayout(),
        tablet: _buildTabletLayout(),
        desktop: _buildDesktopLayout(),
      ),
    );
  }

  Widget _buildMobileLayout() {
    return SafeArea(
      child: Column(
        children: [
          TopNavBar(
            isMobile: true,
            scaffoldKey: _scaffoldKey,
            showMenuButton: true,
          ),
          Expanded(child: _buildMobileContentWithHeader()),
        ],
      ),
    );
  }

  Widget _buildTabletLayout() {
    return SafeArea(
      child: Column(
        children: [
          TopNavBar(
            isMobile: false,
            scaffoldKey: _scaffoldKey,
            showMenuButton: true,
          ),
          Expanded(child: _buildWasteContent(false, true)),
        ],
      ),
    );
  }

  Widget _buildDesktopLayout() {
    return SafeArea(
      child: Row(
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
                Expanded(child: _buildWasteContent(false, false)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWasteContent(bool isMobile, bool isTablet) {
    return Container(
      width: double.infinity,
      margin: isMobile ? const EdgeInsets.symmetric(horizontal: 4) : null,
      padding: EdgeInsets.all(isMobile ? 8 : 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          WasteUtils.buildTitle(isMobile),

          // Header with Search and Actions
          WasteUtils.buildHeader(
            isMobile: isMobile,
            searchController: _searchController,
            onAddPressed: () => _showAddWasteDialog(context),
          ),

          // Tabs
          WasteUtils.buildTabs(_tabController),

          // Tab Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // Pending Requests Tab
                _pendingRequests.isEmpty
                    ? const Center(child: Text('No pending requests'))
                    : WasteUtils.buildRequestTable(
                        _pendingRequests,
                        isMobile,
                        isTablet,
                        onDetailPressed: _showDetailDialog,
                      ),

                // Approved Requests Tab
                _approvedRequests.isEmpty
                    ? const Center(child: Text('No approved requests'))
                    : WasteUtils.buildRequestTable(
                        _approvedRequests,
                        isMobile,
                        isTablet,
                        onDetailPressed: _showDetailDialog,
                      ),
              ],
            ),
          ),

          // Pagination
          WasteUtils.buildPagination(isMobile),
        ],
      ),
    );
  }

  Widget _buildMobileContentWithHeader() {
    return NestedScrollView(
      headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) {
        return [
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(color: Color(0xFFE91E63)),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: Column(
                    children: [
                      // Title and Search Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Waste',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: IconButton(
                              icon: const Icon(
                                Icons.search,
                                color: Colors.white,
                                size: 24,
                              ),
                              onPressed: () {
                                // Handle search
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      // TabBar
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: TabBar(
                          controller: _tabController,
                          labelColor: Colors.white,
                          unselectedLabelColor: Colors.white70,
                          indicatorColor: Colors.white,
                          indicatorWeight: 3,
                          indicatorPadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                          ),
                          labelStyle: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                          tabs: const [
                            Tab(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.pending_actions, size: 16),
                                  SizedBox(width: 8),
                                  Text('Pending'),
                                ],
                              ),
                            ),
                            Tab(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.check_circle, size: 16),
                                  SizedBox(width: 8),
                                  Text('Approved'),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ];
      },
      body: Container(
        decoration: const BoxDecoration(
          color: Color(0xFFF8FAFC),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: TabBarView(
          controller: _tabController,
          children: [
            // Pending Requests Tab
            _pendingRequests.isEmpty
                ? _buildEmptyState('pending')
                : _buildWasteList(_pendingRequests),
            // Approved Requests Tab
            _approvedRequests.isEmpty
                ? _buildEmptyState('approved')
                : _buildWasteList(_approvedRequests),
          ],
        ),
      ),
    );
  }

  Widget _buildFloatingActionButton() {
    return widgets.WasteFloatingActionButton(
      onPressed: () => _showAddWasteDialog(context),
    );
  }

  Widget _buildEmptyState(String type) {
    return widgets.WasteEmptyState(
      message: 'No $type waste requests',
      onActionPressed: () => _showAddWasteDialog(context),
      isMobile: true,
    );
  }

  Widget _buildWasteList(List<Map<String, dynamic>> requests) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: requests.length,
      itemBuilder: (context, index) => widgets.WasteCard(
        waste: requests[index],
        onTap: () {
          showDialog(
            context: context,
            builder: (context) =>
                WasteDetailDialog(wasteId: requests[index]['id']),
          );
        },
      ),
    );
  }

  void _showDetailDialog(int wasteId) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return WasteDetailDialog(wasteId: wasteId);
      },
    );
  }

  void _showAddWasteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) => const AddWasteDialog(),
      barrierDismissible: false,
    );
  }
}
