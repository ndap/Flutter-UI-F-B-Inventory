import 'package:flutter/material.dart';
import '../../../widgets/dashboard/sidebar.dart';
import '../../../widgets/dashboard/mobile_drawer.dart';
import '../../../widgets/dashboard/top_nav_bar.dart';
import '../../../utils/responsive.dart';
import 'add_material_request_dialog.dart';
import 'material_request_utils.dart';

class MaterialRequestScreen extends StatefulWidget {
  const MaterialRequestScreen({super.key});

  @override
  State<MaterialRequestScreen> createState() => _MaterialRequestScreenState();
}

class _MaterialRequestScreenState extends State<MaterialRequestScreen>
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
        'no': 'MR-001',
        'tanggal': '01/05/2023',
        'outlet': 'HAUS Jakarta',
        'qty': '10',
        'dueDate': '05/05/2023',
        'status': 'Pending',
      },
      {
        'no': 'MR-002',
        'tanggal': '02/05/2023',
        'outlet': 'HAUS Bandung',
        'qty': '15',
        'dueDate': '06/05/2023',
        'status': 'Pending',
      },
      {
        'no': 'MR-003',
        'tanggal': '03/05/2023',
        'outlet': 'HAUS Surabaya',
        'qty': '8',
        'dueDate': '07/05/2023',
        'status': 'Pending',
      },
    ];

    // Sample data for approved requests
    _approvedRequests = [
      {
        'no': 'MR-004',
        'tanggal': '28/04/2023',
        'outlet': 'HAUS Jakarta',
        'qty': '12',
        'dueDate': '02/05/2023',
        'status': 'Approved Accounting',
      },
      {
        'no': 'MR-005',
        'tanggal': '29/04/2023',
        'outlet': 'HAUS Bandung',
        'qty': '7',
        'dueDate': '03/05/2023',
        'status': 'Approved Accounting',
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
          Expanded(child: _buildMaterialRequestContent(true, false)),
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
          Expanded(child: _buildMaterialRequestContent(false, true)),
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
                Expanded(child: _buildMaterialRequestContent(false, false)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMaterialRequestContent(bool isMobile, bool isTablet) {
    return Container(
      width: double.infinity,
      margin: isMobile ? const EdgeInsets.symmetric(horizontal: 4) : null,
      padding: EdgeInsets.all(isMobile ? 12 : 24),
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
          // Add Material Request Title
          Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: Text(
              "Material Request",
              style: TextStyle(
                fontSize: isMobile ? 24 : 28,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF111827),
              ),
            ),
          ),

          // Header with Search and Actions
          MaterialRequestUtils.buildHeader(
            context,
            isMobile,
            _searchController,
            () => showDialog(
              context: context,
              builder: (context) => const AddMaterialRequestDialog(),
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
                Tab(text: 'Pending'),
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
                    : MaterialRequestUtils.buildRequestTable(
                        _pendingRequests, isMobile, isTablet),

                // Approved Requests Tab
                _approvedRequests.isEmpty
                    ? const Center(child: Text('No approved requests'))
                    : MaterialRequestUtils.buildRequestTable(
                        _approvedRequests, isMobile, isTablet),
              ],
            ),
          ),

          // Pagination
          MaterialRequestUtils.buildPagination(isMobile),
        ],
      ),
    );
  }
}