import 'package:flutter/material.dart';
import '../../../widgets/dashboard/sidebar.dart';
import '../../../widgets/dashboard/mobile_drawer.dart';
import '../../../widgets/dashboard/top_nav_bar.dart';
import '../../../utils/responsive.dart';
import 'waste_utils.dart';
import 'add_waste_dialog.dart';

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
        'no': 'WST-001',
        'date': '01/05/2023',
        'outlet': 'HAUS Jakarta',
        'qty': '10',
        'status': 'Pending',
      },
      {
        'no': 'WST-002',
        'date': '02/05/2023',
        'outlet': 'HAUS Bandung',
        'qty': '15',
        'status': 'Pending',
      },
      {
        'no': 'WST-003',
        'date': '03/05/2023',
        'outlet': 'HAUS Surabaya',
        'qty': '8',
        'status': 'Pending',
      },
    ];

    // Sample data for approved requests
    _approvedRequests = [
      {
        'no': 'WST-004',
        'date': '28/04/2023',
        'outlet': 'HAUS Jakarta',
        'qty': '12',
        'status': 'Approved',
      },
      {
        'no': 'WST-005',
        'date': '29/04/2023',
        'outlet': 'HAUS Bandung',
        'qty': '7',
        'status': 'Approved',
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
                        _pendingRequests, isMobile, isTablet),

                // Approved Requests Tab
                _approvedRequests.isEmpty
                    ? const Center(child: Text('No approved requests'))
                    : WasteUtils.buildRequestTable(
                        _approvedRequests, isMobile, isTablet),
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
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFD23F8D),
                    Color(0xFFE91E63),
                    Color(0xFFF06292),
                  ],
                ),
              ),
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
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFD23F8D),
            Color(0xFFE91E63),
            Color(0xFFF06292),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFE91E63).withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: FloatingActionButton(
        onPressed: () => _showAddWasteDialog(context),
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: const Icon(
          Icons.add,
          color: Colors.white,
          size: 28,
        ),
      ),
    );
  }

  Widget _buildEmptyState(String type) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.delete_outline,
              size: 80,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 24),
            Text(
              'No ${type} waste requests',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Start by adding a new waste request',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[500],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFD23F8D),
                    Color(0xFFE91E63),
                    Color(0xFFF06292),
                  ],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: ElevatedButton.icon(
                onPressed: () => _showAddWasteDialog(context),
                icon: const Icon(Icons.add, color: Colors.white),
                label: const Text(
                  'Add Waste Request',
                  style: TextStyle(color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWasteList(List<Map<String, dynamic>> requests) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: requests.length,
      itemBuilder: (context, index) => _buildWasteCard(requests[index]),
    );
  }

  Widget _buildWasteCard(Map<String, dynamic> request) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: () {
          // Handle card tap
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          request['no'],
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            color: Color(0xFF111827),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          request['outlet'],
                          style: const TextStyle(
                            fontSize: 15,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildStatusBadge(request['status']),
                ],
              ),
              const SizedBox(height: 16),
              // Info Section with Background
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFFF9FAFB),
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(
                  vertical: 16,
                  horizontal: 12,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Date
                    Column(
                      children: [
                        const Icon(
                          Icons.calendar_today,
                          size: 18,
                          color: Color(0xFF6B7280),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Date',
                          style: TextStyle(
                            fontSize: 13,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          request['date'],
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: Color(0xFF111827),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 60),
                    // Quantity
                    Column(
                      children: [
                        const Icon(
                          Icons.delete_outline,
                          size: 18,
                          color: Color(0xFF6B7280),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Qty',
                          style: TextStyle(
                            fontSize: 13,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          request['qty'],
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: Color(0xFF111827),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Tap to view details',
                style: TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color backgroundColor;
    Color textColor;
    IconData icon;

    switch (status.toLowerCase()) {
      case 'pending':
        backgroundColor = const Color(0xFFFEF3C7);
        textColor = const Color(0xFFD97706);
        icon = Icons.pending;
        break;
      case 'approved':
        backgroundColor = const Color(0xFFD1FAE5);
        textColor = const Color(0xFF059669);
        icon = Icons.check_circle;
        break;
      default:
        backgroundColor = const Color(0xFFF3F4F6);
        textColor = const Color(0xFF6B7280);
        icon = Icons.help;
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
          Icon(
            icon,
            size: 14,
            color: textColor,
          ),
          const SizedBox(width: 6),
          Text(
            status,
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

  void _showAddWasteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) => const AddWasteDialog(),
      barrierDismissible: false,
    );
  }
}