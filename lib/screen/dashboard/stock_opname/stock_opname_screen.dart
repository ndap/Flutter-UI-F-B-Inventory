import 'package:flutter/material.dart';
import '../../../widgets/sidebar.dart';
import '../../../widgets/mobile_drawer.dart';
import '../../../widgets/top_nav_bar.dart';
import '../../../utils/responsive.dart';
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
          widgets.StockOpnameTitle(isMobile: isMobile),

          // Header with Search and Actions
          widgets.StockOpnameHeader(
            isMobile: isMobile,
            searchController: _searchController,
            onAddPressed: () => _showAddDialog(),
            onFilterPressed: () {
              // TODO: Implement filter functionality
            },
          ),

          // Tabs
          widgets.StockOpnameTabs(
            tabController: _tabController,
            isMobile: isMobile,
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
                    ? widgets.StockOpnameGenericEmptyState(
                        message: 'No pending requests',
                        isMobile: isMobile,
                      )
                    : widgets.StockOpnameTable(
                        stockOpnames: _pendingRequests,
                        isMobile: isMobile,
                        isTablet: isTablet,
                        onDetailPressed: _showDetailDialog,
                      ),

                // Approved Requests Tab
                _approvedRequests.isEmpty
                    ? widgets.StockOpnameGenericEmptyState(
                        message: 'No completed requests',
                        isMobile: isMobile,
                      )
                    : widgets.StockOpnameTable(
                        stockOpnames: _approvedRequests,
                        isMobile: isMobile,
                        isTablet: isTablet,
                        onDetailPressed: _showDetailDialog,
                      ),
              ],
            ),
          ),

          // Pagination
          widgets.StockOpnamePagination(isMobile: isMobile),
        ],
      ),
    );
  }

  Widget _buildMobileContentWithHeader() {
    return NestedScrollView(
      headerSliverBuilder: (context, innerBoxIsScrolled) {
        return [
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFE91E63),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFE91E63).withOpacity(0.2),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: widgets.StockOpnameMobileHeader(
                tabController: _tabController,
                pendingCount: _pendingRequests.length,
                completedCount: _approvedRequests.length,
                onSearchPressed: () {
                  // TODO: Implement search functionality
                },
              ),
            ),
          ),
        ];
      },
      body: TabBarView(
        controller: _tabController,
        children: [
          // Ongoing Requests Tab
          _pendingRequests.isEmpty
              ? _buildEmptyState('No ongoing stock opname')
              : _buildStockOpnameList(_pendingRequests),

          // Completed Requests Tab
          _approvedRequests.isEmpty
              ? _buildEmptyState('No completed stock opname')
              : _buildStockOpnameList(_approvedRequests),
        ],
      ),
    );
  }

  Widget _buildFloatingActionButton() {
    return widgets.StockOpnameFloatingActionButton(
      onPressed: () => _showAddDialog(),
    );
  }

  Widget _buildEmptyState(String message) {
    return widgets.StockOpnameEmptyState(
      message: message,
      onActionPressed: () => _showAddDialog(),
      isMobile: true,
    );
  }

  Widget _buildStockOpnameList(List<Map<String, dynamic>> requests) {
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: requests.length,
      itemBuilder: (context, index) => widgets.StockOpnameCard(
        stockOpname: requests[index],
        onTap: () {
          // Extract ID from docNum and map to service data
          final docNum = requests[index]['docNum'];
          int id;

          // Map docNum to actual ID in service
          switch (docNum) {
            case 'SO-2024-001':
              id = 1; // pending
              break;
            case 'SO-2024-002':
              id = 2; // approved
              break;
            case 'SO-2024-003':
              id = 3; // draft
              break;
            case 'SO-2024-004':
              id = 4; // rejected
              break;
            default:
              // Fallback: try to extract from docNum
              final idMatch = RegExp(r'SO-\d{4}-(\d+)').firstMatch(docNum);
              id = int.tryParse(idMatch?.group(1) ?? '1') ?? 1;
          }

          showDialog(
            context: context,
            builder: (context) => StockOpnameDetailDialog(opnameId: id),
          );
        },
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
