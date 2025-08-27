import 'package:flutter/material.dart';
import '../../../widgets/sidebar.dart';
import '../../../widgets/top_nav_bar.dart';
import 'add_stock_opname_dialog.dart';
import 'stock_opname_utils.dart';
import 'stock_opname_detail.dart';
import 'widgets/index.dart' as widgets;

class StockOpnameScreen extends StatefulWidget {
  const StockOpnameScreen({super.key});

  @override
  State<StockOpnameScreen> createState() => _StockOpnameScreenState();
}

class _StockOpnameScreenState extends State<StockOpnameScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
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
        'docNum': 'SO-2024-001',
        'date': '15/01/2024',
        'outlet': 'HAUS Senopati',
        'qty': 25,
        'status': 'Pending',
      },
      {
        'docNum': 'SO-2024-003',
        'date': '17/01/2024',
        'outlet': 'HAUS Tangerang',
        'qty': 20,
        'status': 'Draft',
      },
    ];

    // Sample data for approved requests
    _approvedRequests = [
      {
        'docNum': 'SO-2024-002',
        'date': '16/01/2024',
        'outlet': 'HAUS Kemang',
        'qty': 30,
        'status': 'Completed',
      },
      {
        'docNum': 'SO-2024-004',
        'date': '18/01/2024',
        'outlet': 'HAUS Senopati',
        'qty': 15,
        'status': 'Rejected',
      },
    ];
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
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Row(
          children: [
            const Sidebar(),
            Expanded(
              child: Column(
                children: [
                  TopNavBar(
                    scaffoldKey: _scaffoldKey,
                    showMenuButton: false,
                  ),
                  Expanded(child: _buildStockOpnameContent()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStockOpnameContent() {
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
          const widgets.StockOpnameTitle(),

          // Header with Search and Actions
          widgets.StockOpnameHeader(
            searchController: _searchController,
            onAddPressed: () => _showAddDialog(),
            onFilterPressed: () {
              // TODO: Implement filter functionality
            },
          ),

          // Tabs
          widgets.StockOpnameTabs(
            tabController: _tabController,
            isMobile: false,
            pendingCount: _pendingRequests.length,
            completedCount: _approvedRequests.length,
          ),

          // Tab Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // Pending Requests Tab
                _pendingRequests.isEmpty
                    ? const widgets.StockOpnameGenericEmptyState(
                        message: 'No pending requests',
                      )
                    : widgets.StockOpnameTable(
                        stockOpnames: _pendingRequests,
                        isMobile: false,
                        isTablet: false,
                        onDetailPressed: _showDetailDialog,
                      ),

                // Approved Requests Tab
                _approvedRequests.isEmpty
                    ? const widgets.StockOpnameGenericEmptyState(
                        message: 'No completed requests',
                      )
                    : widgets.StockOpnameTable(
                        stockOpnames: _approvedRequests,
                        isMobile: false,
                        isTablet: false,
                        onDetailPressed: _showDetailDialog,
                      ),
              ],
            ),
          ),

          // Pagination
          const widgets.StockOpnamePagination(),
        ],
      ),
    );
  }

  void _showDetailDialog(int opnameId) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StockOpnameDetailDialog(opnameId: opnameId);
      },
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
