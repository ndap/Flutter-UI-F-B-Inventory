import 'package:flutter/material.dart';
import '../../../widgets/dashboard/sidebar.dart';
import '../../../widgets/dashboard/mobile_drawer.dart';
import '../../../widgets/dashboard/top_nav_bar.dart';
import '../../../utils/responsive.dart';
import 'add_stock_opname_dialog.dart';
import 'stock_opname_utils.dart';

class StockOpnameScreen extends StatefulWidget {
  const StockOpnameScreen({super.key});

  @override
  State<StockOpnameScreen> createState() => _StockOpnameScreenState();
}

class _StockOpnameScreenState extends State<StockOpnameScreen>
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
        'docNum': 'SO-2024-0125',
        'date': '15/03/2024',
        'outlet': 'HAUS Senopati',
        'qty': 75,
        'status': 'Pending',
      },
      {
        'docNum': 'SO-2024-0126',
        'date': '16/03/2024',
        'outlet': 'HAUS Kemang',
        'qty': 50,
        'status': 'Pending',
      },
      {
        'docNum': 'SO-2024-0127',
        'date': '17/03/2024',
        'outlet': 'HAUS Tangerang',
        'qty': 120,
        'status': 'Pending',
      },
    ];

    // Sample data for approved requests
    _approvedRequests = [
      {
        'docNum': 'SO-2024-0123',
        'date': '12/03/2024',
        'outlet': 'HAUS Senopati',
        'qty': 85,
        'status': 'Completed',
      },
      {
        'docNum': 'SO-2024-0124',
        'date': '13/03/2024',
        'outlet': 'HAUS Kemang',
        'qty': 65,
        'status': 'Completed',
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
          Expanded(child: _buildStockOpnameContent(true, false)),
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
          Expanded(child: _buildStockOpnameContent(false, true)),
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
                Expanded(child: _buildStockOpnameContent(false, false)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStockOpnameContent(bool isMobile, bool isTablet) {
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
          StockOpnameUtils.buildTitle(isMobile),

          // Header with Search and Actions
          StockOpnameUtils.buildHeader(
            isMobile,
            _searchController,
            () => _showAddDialog(),
          ),

          // Tabs
          StockOpnameUtils.buildTabs(_tabController, isMobile),

          // Tab Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // Pending Requests Tab
                _pendingRequests.isEmpty
                    ? const Center(child: Text('No pending requests'))
                    : StockOpnameUtils.buildRequestTable(
                        _pendingRequests,
                        isMobile,
                        isTablet,
                      ),

                // Approved Requests Tab
                _approvedRequests.isEmpty
                    ? const Center(child: Text('No completed requests'))
                    : StockOpnameUtils.buildRequestTable(
                        _approvedRequests,
                        isMobile,
                        isTablet,
                      ),
              ],
            ),
          ),

          // Pagination
          StockOpnameUtils.buildPagination(isMobile),
        ],
      ),
    );
  }

  void _showAddDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return const AddStockOpnameDialog();
      },
    );
  }
}
