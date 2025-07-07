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

class _GRPOScreenState extends State<GRPOScreen>
    with SingleTickerProviderStateMixin {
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
    return Column(
      children: [
        TopNavBar(
          isMobile: true,
          scaffoldKey: _scaffoldKey,
          showMenuButton: true,
        ),
        Expanded(child: _buildMobileContentWithHeader()),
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
          GRPOUtils.buildTabs(
            _tabController,
            isMobile: isMobile,
            pendingCount: _pendingRequests.length,
            receivedCount: _approvedRequests.length,
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                GRPOUtils.buildRequestTable(
                  context,
                  _pendingRequests,
                  isMobile,
                  isTablet,
                ),
                GRPOUtils.buildRequestTable(
                  context,
                  _approvedRequests,
                  isMobile,
                  isTablet,
                ),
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

  Widget _buildFloatingActionButton() {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFD23F8D), Color(0xFFE91E63)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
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
        onPressed: () => _showAddGRPODialog(context),
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
    );
  }

  Widget _buildMobileContentWithHeader() {
    return NestedScrollView(
      headerSliverBuilder: (context, _) {
        return [
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFFD23F8D),
                    Color(0xFFE91E63),
                    Color(0xFFF06292),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFE91E63).withOpacity(0.2),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          "GRPO",
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: IconButton(
                          onPressed: () {},
                          icon: const Icon(
                            Icons.search_rounded,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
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
                      tabs: [
                        Tab(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text('Pending'),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  _pendingRequests.length.toString(),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFFE91E63),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Tab(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text('Received'),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  _approvedRequests.length.toString(),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFFE91E63),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ];
      },
      body: TabBarView(
        controller: _tabController,
        children: [
          GRPOUtils.buildRequestTable(context, _pendingRequests, true, false),
          GRPOUtils.buildRequestTable(context, _approvedRequests, true, false),
        ],
      ),
    );
  }
}

