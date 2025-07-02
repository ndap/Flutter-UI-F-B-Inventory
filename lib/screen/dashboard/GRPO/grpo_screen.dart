import 'package:flutter/material.dart';
import '../../../widgets/dashboard/sidebar.dart';
import '../../../widgets/dashboard/mobile_drawer.dart';
import '../../../widgets/dashboard/top_nav_bar.dart';
import '../../../utils/responsive.dart';
import 'add_grpo_dialog.dart';
import 'grpo_utils.dart';

class GRPOScreen extends StatefulWidget {
  const GRPOScreen({super.key});

  @override
  State<GRPOScreen> createState() => _GRPOScreenState();
}

class _GRPOScreenState extends State<GRPOScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _topSearchController = TextEditingController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  late List<Map<String, dynamic>> _pendingRequests;
  late List<Map<String, dynamic>> _approvedRequests;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    _pendingRequests = [
      {
        'no': 'PO-2024-0125',
        'supplier': 'PT Karuna Alam',
        'date': '15/03/2024',
        'status': 'Pending',
      },
      {
        'no': 'PO-2024-0126',
        'supplier': 'PT Boba Supply',
        'date': '16/03/2024',
        'status': 'Pending',
      },
      {
        'no': 'PO-2024-0127',
        'supplier': 'PT Kemasan Prima',
        'date': '17/03/2024',
        'status': 'Pending',
      },
    ];

    _approvedRequests = [
      {
        'no': 'PO-2024-0123',
        'supplier': 'PT Karuna Alam',
        'date': '12/03/2024',
        'status': 'Received',
      },
      {
        'no': 'PO-2024-0124',
        'supplier': 'PT Boba Supply',
        'date': '13/03/2024',
        'status': 'Received',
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
    return Column(
      children: [
        TopNavBar(
          isMobile: true,
          scaffoldKey: _scaffoldKey,
          showMenuButton: true,
        ),
        Expanded(child: _buildGRPOContent(true, false)),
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
        Expanded(child: _buildGRPOContent(false, true)),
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
              Expanded(child: _buildGRPOContent(false, false)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildGRPOContent(bool isMobile, bool isTablet) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 12 : 24),
      margin: isMobile ? const EdgeInsets.symmetric(horizontal: 4) : null,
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
          Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: Text(
              "GRPO",
              style: TextStyle(
                fontSize: isMobile ? 24 : 28,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF111827),
              ),
            ),
          ),
          GRPOUtils.buildHeader(
            context,
            isMobile: isMobile,
            searchController: _searchController,
            onAdd: () => _showAddGRPODialog(context),
          ),
          GRPOUtils.buildTabs(_tabController, isMobile: isMobile),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                GRPOUtils.buildRequestTable(_pendingRequests, isMobile, isTablet),
                GRPOUtils.buildRequestTable(_approvedRequests, isMobile, isTablet),
              ],
            ),
          ),
          GRPOUtils.buildPagination(isMobile: isMobile),
        ],
      ),
    );
  }

  void _showAddGRPODialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return const AddGRPODialog();
      },
    );
  }
}