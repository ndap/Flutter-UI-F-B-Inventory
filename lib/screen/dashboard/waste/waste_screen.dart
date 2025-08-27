import 'package:flutter/material.dart';
import '../../../widgets/sidebar.dart';
import '../../../widgets/top_nav_bar.dart';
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
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.white,
      body: _buildDesktopLayout(),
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
                  isTablet: false,
                  scaffoldKey: _scaffoldKey,
                  showMenuButton: false,
                ),
                Expanded(child: _buildWasteContent()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWasteContent() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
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
          WasteUtils.buildTitle(),

          // Header with Search and Actions
          WasteUtils.buildHeader(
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
                        onDetailPressed: _showDetailDialog,
                      ),

                // Approved Requests Tab
                _approvedRequests.isEmpty
                    ? const Center(child: Text('No approved requests'))
                    : WasteUtils.buildRequestTable(
                        _approvedRequests,
                        onDetailPressed: _showDetailDialog,
                      ),
              ],
            ),
          ),

          // Pagination
          WasteUtils.buildPagination(),
        ],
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
