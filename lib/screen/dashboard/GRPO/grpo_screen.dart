import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../widgets/sidebar.dart';
import '../../../widgets/mobile_drawer.dart';
import '../../../widgets/top_nav_bar.dart';
import '../../../utils/responsive.dart';
import 'add_grpo_dialog.dart';
import 'grpo_utils.dart';
import 'widgets/index.dart' as widgets;
import '../../../models/grpo.dart';
import '../../../services/grpo_service.dart';
import 'grpo_detail.dart';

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

  // Hapus data dummy
  // late List<Map<String, dynamic>> _pendingRequests;
  // late List<Map<String, dynamic>> _approvedRequests;

  // Tambahkan Future untuk data asli
  late Future<List<PurchaseOrder>> _pendingPOFuture;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    // Hapus data dummy
    // _pendingRequests = [...];
    // _approvedRequests = [...];

    // Ambil data asli dari backend
    _pendingPOFuture = PurchaseOrderService.fetchPendingPO();
  }

  // Fungsi untuk refresh data
  Future<void> _refreshData() async {
    setState(() {
      _pendingPOFuture = PurchaseOrderService.fetchPendingPO();
    });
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
          Expanded(
            child: RefreshIndicator(
              onRefresh: _refreshData,
              color: const Color(0xFFE91E63),
              child: _buildGRPOContent(false, true),
            ),
          ),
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
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _refreshData,
                    color: const Color(0xFFE91E63),
                    child: _buildGRPOContent(false, false),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGRPOContent(bool isMobile, bool isTablet) {
    return RefreshIndicator(
      onRefresh: _refreshData,
      color: const Color(0xFFE91E63),
      child: Container(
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
            FutureBuilder<List<PurchaseOrder>>(
              future: _pendingPOFuture,
              builder: (context, snapshot) {
                int pendingCount = 0;
                int receivedCount = 0;
                if (snapshot.hasData) {
                  pendingCount = snapshot.data!
                      .where(
                        (po) =>
                            po.status == 'shipping' || po.status == 'pending',
                      )
                      .length;
                  receivedCount = snapshot.data!
                      .where((po) => po.status == 'received')
                      .length;
                }
                return GRPOUtils.buildTabs(
                  _tabController,
                  isMobile: isMobile,
                  pendingCount: pendingCount,
                  receivedCount: receivedCount,
                );
              },
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  // Tab Pending
                  FutureBuilder<List<PurchaseOrder>>(
                    future: _pendingPOFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (snapshot.hasError) {
                        return Center(child: Text('Error: ${snapshot.error}'));
                      }

                      // Debug information
                      print(
                        'GRPO Screen - Data loaded: ${snapshot.data?.length ?? 0} items',
                      );

                      final poList = (snapshot.data ?? [])
                          .where(
                            (po) =>
                                po.status == 'shipping' ||
                                po.status == 'pending',
                          )
                          .toList();

                      print(
                        'GRPO Screen - Filtered pending/shipping: ${poList.length} items',
                      );

                      if (poList.isEmpty) {
                        return widgets.GRPOEmptyState(
                          message: 'Tidak ada PO Pending.',
                          onActionPressed: () => _showAddGRPODialog(context),
                        );
                      }

                      // Desktop table view
                      if (!isMobile && !isTablet) {
                        return _buildDesktopTable(poList);
                      }

                      // Mobile/Tablet card view
                      return ListView.builder(
                        padding: const EdgeInsets.all(20),
                        itemCount: poList.length,
                        itemBuilder: (context, index) =>
                            _buildEnhancedPurchaseOrderCard(poList[index]),
                      );
                    },
                  ),
                  // Tab Received
                  FutureBuilder<List<PurchaseOrder>>(
                    future: _pendingPOFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (snapshot.hasError) {
                        return Center(child: Text('Error: ${snapshot.error}'));
                      }

                      // Debug information
                      print(
                        'GRPO Screen - Received tab - Data loaded: ${snapshot.data?.length ?? 0} items',
                      );

                      final poList = (snapshot.data ?? [])
                          .where((po) => po.status == 'received')
                          .toList();

                      if (poList.isEmpty) {
                        return widgets.GRPOEmptyState(
                          message: 'Tidak ada PO Received.',
                          onActionPressed: () => _showAddGRPODialog(context),
                        );
                      }

                      // Desktop table view
                      if (!isMobile && !isTablet) {
                        return _buildDesktopTable(poList);
                      }

                      // Mobile/Tablet card view
                      return ListView.builder(
                        padding: const EdgeInsets.all(20),
                        itemCount: poList.length,
                        itemBuilder: (context, index) =>
                            _buildEnhancedPurchaseOrderCard(poList[index]),
                      );
                    },
                  ),
                ],
              ),
            ),
            GRPOUtils.buildPagination(isMobile: isMobile),
          ],
        ),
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
    return widgets.FloatingActionButton(
      onPressed: () => _showAddGRPODialog(context),
    );
  }

  Widget _buildMobileContentWithHeader() {
    return RefreshIndicator(
      onRefresh: _refreshData,
      color: const Color(0xFFE91E63),
      child: FutureBuilder<List<PurchaseOrder>>(
        future: _pendingPOFuture,
        builder: (context, snapshot) {
          int pendingCount = 0;
          int receivedCount = 0;
          List<PurchaseOrder> pendingPO = [];
          List<PurchaseOrder> receivedPO = [];
          if (snapshot.hasData) {
            pendingPO = snapshot.data!
                .where(
                  (po) => po.status == 'shipping' || po.status == 'pending',
                )
                .toList();
            receivedPO = snapshot.data!
                .where((po) => po.status == 'received')
                .toList();
            pendingCount = pendingPO.length;
            receivedCount = receivedPO.length;
          }
          return NestedScrollView(
            headerSliverBuilder: (context, _) {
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
                                        pendingCount.toString(),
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
                                        receivedCount.toString(),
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
                // Pending Tab
                pendingPO.isEmpty
                    ? widgets.GRPOEmptyState(
                        message: 'Tidak ada PO Pending.',
                        onActionPressed: () => _showAddGRPODialog(context),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(20),
                        itemCount: pendingPO.length,
                        itemBuilder: (context, index) =>
                            _buildEnhancedPurchaseOrderCard(pendingPO[index]),
                      ),
                // Received Tab
                receivedPO.isEmpty
                    ? widgets.GRPOEmptyState(
                        message: 'Tidak ada PO Received.',
                        onActionPressed: () => _showAddGRPODialog(context),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(20),
                        itemCount: receivedPO.length,
                        itemBuilder: (context, index) =>
                            _buildEnhancedPurchaseOrderCard(receivedPO[index]),
                      ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildEnhancedPurchaseOrderCard(PurchaseOrder po) {
    return widgets.GRPOCard(
      purchaseOrder: po,
      onTap: () {
        showDialog(
          context: context,
          builder: (context) => GRPODetailDialog(purchaseOrder: po),
        );
      },
    );
  }

  Widget _buildDesktopTable(List<PurchaseOrder> poList) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        children: [
          // Table Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            decoration: const BoxDecoration(
              color: Color(0xFFF8F9FA),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
              border: Border(bottom: BorderSide(color: Color(0xFFE5E7EB))),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: _buildTableHeaderCell('Purchase Order'),
                ),
                Expanded(flex: 3, child: _buildTableHeaderCell('Supplier')),
                Expanded(flex: 2, child: _buildTableHeaderCell('Date')),
                Expanded(flex: 1, child: _buildTableHeaderCell('Items')),
                Expanded(flex: 2, child: _buildTableHeaderCell('Status')),
                Expanded(flex: 1, child: _buildTableHeaderCell('Action')),
              ],
            ),
          ),

          // Table Rows
          Expanded(
            child: ListView.builder(
              itemCount: poList.length,
              itemBuilder: (context, index) {
                final po = poList[index];
                final isLastItem = index == poList.length - 1;

                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: isLastItem
                            ? Colors.transparent
                            : const Color(0xFFE5E7EB),
                        width: 1,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(flex: 2, child: _buildDataCell(po.noPo)),
                      Expanded(flex: 3, child: _buildDataCell(po.supplier)),
                      Expanded(
                        flex: 2,
                        child: _buildDataCell(
                          DateFormat(
                            'dd MMM yyyy',
                          ).format(DateTime.parse(po.date)),
                        ),
                      ),
                      Expanded(
                        flex: 1,
                        child: _buildDataCell('${po.items.length}'),
                      ),
                      Expanded(flex: 2, child: _buildStatusCell(po.status)),
                      Expanded(
                        flex: 1,
                        child: _buildActionCell(() {
                          showDialog(
                            context: context,
                            builder: (context) =>
                                GRPODetailDialog(purchaseOrder: po),
                          );
                        }),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          // Pagination
          _buildPaginationFooter(poList.length),
        ],
      ),
    );
  }

  // Table helper functions
  static Widget _buildTableHeaderCell(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontWeight: FontWeight.w600,
        fontSize: 14,
        color: Color(0xFF374151),
      ),
    );
  }

  Widget _buildDataCell(String text) {
    return Text(
      text,
      style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
    );
  }

  Widget _buildStatusCell(String status) {
    return widgets.StatusCell(status: status);
  }

  Widget _buildActionCell(VoidCallback? onPressed) {
    return widgets.ActionCell(onPressed: onPressed ?? () {}, label: 'Detail');
  }

  Widget _buildPaginationFooter(int totalItems) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0xFFE5E7EB))),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(12),
          bottomRight: Radius.circular(12),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '1 - $totalItems of $totalItems Pages',
            style: const TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
          ),
          Row(
            children: [
              const Text(
                'The page on',
                style: TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  '1',
                  style: TextStyle(fontSize: 14, color: Color(0xFF374151)),
                ),
              ),
              const SizedBox(width: 8),
              _buildPaginationButton(Icons.chevron_left),
              const SizedBox(width: 8),
              _buildPaginationButton(Icons.chevron_right),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPaginationButton(IconData icon) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE5E7EB)),
        borderRadius: BorderRadius.circular(4),
      ),
      child: IconButton(
        icon: Icon(icon, size: 16),
        onPressed: () {},
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(),
        color: const Color(0xFF6B7280),
      ),
    );
  }
}
