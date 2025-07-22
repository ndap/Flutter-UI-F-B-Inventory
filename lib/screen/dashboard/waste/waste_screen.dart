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
      drawer: isMobile || isTablet ? const MobileDrawer() : null,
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
          Expanded(child: _buildWasteContent(true, false)),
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

  void _showAddWasteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) => const AddWasteDialog(),
      barrierDismissible: false,
    );
  }
}