import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../widgets/dashboard/sidebar.dart';
import '../../../widgets/dashboard/mobile_drawer.dart';
import '../../../widgets/dashboard/top_nav_bar.dart';
import '../../../utils/responsive.dart';
import 'add_grpo_dialog.dart';
import 'grpo_utils.dart';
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
          Expanded(child: _buildGRPOContent(false, true)),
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
                Expanded(child: _buildGRPOContent(false, false)),
              ],
            ),
          ),
        ],
      ),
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
          FutureBuilder<List<PurchaseOrder>>(
            future: _pendingPOFuture,
            builder: (context, snapshot) {
              int pendingCount = 0;
              int receivedCount = 0;
              if (snapshot.hasData) {
                pendingCount = snapshot.data!
                    .where(
                      (po) => po.status == 'shipping' || po.status == 'pending',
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
                              po.status == 'shipping' || po.status == 'pending',
                        )
                        .toList();

                    print(
                      'GRPO Screen - Filtered pending/shipping: ${poList.length} items',
                    );

                    if (poList.isEmpty) {
                      return const Center(child: Text('Tidak ada PO Pending.'));
                    }
                    return ListView.builder(
                      itemCount: poList.length,
                      itemBuilder: (context, index) {
                        final po = poList[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 2,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () {
                              showDialog(
                                context: context,
                                builder: (context) =>
                                    GRPODetailDialog(purchaseOrder: po),
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Header PO
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              po.noPo,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 18,
                                                color: Color(0xFF111827),
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              po.supplier,
                                              style: const TextStyle(
                                                fontSize: 15,
                                                color: Color(0xFF6B7280),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: () {
                                            switch (po.status.toLowerCase()) {
                                              case 'pending':
                                                return Colors.orange.shade100;
                                              case 'shipping':
                                                return const Color(
                                                  0xFFFEF3C7,
                                                ); // kuning muda
                                              case 'received':
                                                return Colors.green.shade100;
                                              default:
                                                return Colors.grey.shade200;
                                            }
                                          }(),
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(
                                              () {
                                                switch (po.status
                                                    .toLowerCase()) {
                                                  case 'pending':
                                                    return Icons.more_horiz;
                                                  case 'shipping':
                                                    return Icons
                                                        .pending_rounded;
                                                  case 'received':
                                                    return Icons
                                                        .check_circle_outline;
                                                  default:
                                                    return Icons.help_outline;
                                                }
                                              }(),
                                              color: () {
                                                switch (po.status
                                                    .toLowerCase()) {
                                                  case 'pending':
                                                    return const Color(
                                                      0xFFE09100,
                                                    );
                                                  case 'shipping':
                                                    return const Color(
                                                      0xFFD97706,
                                                    ); // kuning tua
                                                  case 'received':
                                                    return Colors
                                                        .green
                                                        .shade800;
                                                  default:
                                                    return Colors.grey;
                                                }
                                              }(),
                                              size: 18,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              po.status.toUpperCase(),
                                              style: TextStyle(
                                                color: () {
                                                  switch (po.status
                                                      .toLowerCase()) {
                                                    case 'pending':
                                                      return Colors
                                                          .orange
                                                          .shade800;
                                                    case 'shipping':
                                                      return const Color(
                                                        0xFFD97706,
                                                      ); // kuning tua
                                                    case 'received':
                                                      return Colors
                                                          .green
                                                          .shade800;
                                                    default:
                                                      return Colors.grey;
                                                  }
                                                }(),
                                                fontWeight: FontWeight.bold,
                                                fontSize: 13,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  // Info Section
                                  Container(
                                    width: double
                                        .infinity, // Pastikan lebar penuh!
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF9FAFB),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 16,
                                      horizontal: 12,
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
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
                                            Text(
                                              'Date',
                                              style: const TextStyle(
                                                fontSize: 13,
                                                color: Color(0xFF6B7280),
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              DateFormat(
                                                'dd MMM',
                                              ).format(DateTime.parse(po.date)),
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 15,
                                                color: Color(0xFF111827),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(
                                          width: 60,
                                        ), // Lebar jarak
                                        // Items
                                        Column(
                                          children: [
                                            const Icon(
                                              Icons.inventory_2,
                                              size: 18,
                                              color: Color(0xFF6B7280),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              'Items',
                                              style: const TextStyle(
                                                fontSize: 13,
                                                color: Color(0xFF6B7280),
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              '${po.items.length}',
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
                                  // Tap to view details
                                  Text(
                                    'Tap to view details',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Color(0xFF6B7280),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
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

                    print(
                      'GRPO Screen - Received tab - Filtered received: ${poList.length} items',
                    );

                    if (poList.isEmpty) {
                      return const Center(
                        child: Text('Tidak ada PO Received.'),
                      );
                    }
                    return ListView.builder(
                      itemCount: poList.length,
                      itemBuilder: (context, index) {
                        final po = poList[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 2,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () {
                              showDialog(
                                context: context,
                                builder: (context) =>
                                    GRPODetailDialog(purchaseOrder: po),
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Header PO
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              po.noPo,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 18,
                                                color: Color(0xFF111827),
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              po.supplier,
                                              style: const TextStyle(
                                                fontSize: 15,
                                                color: Color(0xFF6B7280),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: () {
                                            switch (po.status.toLowerCase()) {
                                              case 'pending':
                                                return Colors.orange.shade100;
                                              case 'shipping':
                                                return const Color(
                                                  0xFFFEF3C7,
                                                ); // kuning muda
                                              case 'received':
                                                return Colors.green.shade100;
                                              default:
                                                return Colors.grey.shade200;
                                            }
                                          }(),
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(
                                              () {
                                                switch (po.status
                                                    .toLowerCase()) {
                                                  case 'pending':
                                                    return Icons.more_horiz;
                                                  case 'shipping':
                                                    return Icons
                                                        .pending_rounded;
                                                  case 'received':
                                                    return Icons
                                                        .check_circle_outline;
                                                  default:
                                                    return Icons.help_outline;
                                                }
                                              }(),
                                              color: () {
                                                switch (po.status
                                                    .toLowerCase()) {
                                                  case 'pending':
                                                    return const Color(
                                                      0xFFE09100,
                                                    );
                                                  case 'shipping':
                                                    return const Color(
                                                      0xFFD97706,
                                                    ); // kuning tua
                                                  case 'received':
                                                    return Colors
                                                        .green
                                                        .shade800;
                                                  default:
                                                    return Colors.grey;
                                                }
                                              }(),
                                              size: 18,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              po.status.toUpperCase(),
                                              style: TextStyle(
                                                color: () {
                                                  switch (po.status
                                                      .toLowerCase()) {
                                                    case 'pending':
                                                      return Colors
                                                          .orange
                                                          .shade800;
                                                    case 'shipping':
                                                      return const Color(
                                                        0xFFD97706,
                                                      ); // kuning tua
                                                    case 'received':
                                                      return Colors
                                                          .green
                                                          .shade800;
                                                    default:
                                                      return Colors.grey;
                                                  }
                                                }(),
                                                fontWeight: FontWeight.bold,
                                                fontSize: 13,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  // Info Section
                                  Container(
                                    width: double
                                        .infinity, // Pastikan lebar penuh!
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF9FAFB),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 16,
                                      horizontal: 12,
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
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
                                            Text(
                                              'Date',
                                              style: const TextStyle(
                                                fontSize: 13,
                                                color: Color(0xFF6B7280),
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              DateFormat(
                                                'dd MMM',
                                              ).format(DateTime.parse(po.date)),
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 15,
                                                color: Color(0xFF111827),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(
                                          width: 60,
                                        ), // Lebar jarak
                                        // Items
                                        Column(
                                          children: [
                                            const Icon(
                                              Icons.inventory_2,
                                              size: 18,
                                              color: Color(0xFF6B7280),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              'Items',
                                              style: const TextStyle(
                                                fontSize: 13,
                                                color: Color(0xFF6B7280),
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              '${po.items.length}',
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
                                  const SizedBox(height: 40),
                                  // Tap to view details
                                  Text(
                                    'Tap to view details',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Color(0xFF6B7280),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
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
        color: const Color(0xFFE91E63),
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
    return FutureBuilder<List<PurchaseOrder>>(
      future: _pendingPOFuture,
      builder: (context, snapshot) {
        int pendingCount = 0;
        int receivedCount = 0;
        List<PurchaseOrder> pendingPO = [];
        List<PurchaseOrder> receivedPO = [];
        if (snapshot.hasData) {
          pendingPO = snapshot.data!
              .where((po) => po.status == 'shipping' || po.status == 'pending')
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
                  ? const Center(child: Text('Tidak ada PO Pending.'))
                  : ListView.builder(
                      itemCount: pendingPO.length,
                      itemBuilder: (context, index) {
                        final po = pendingPO[index];
                        return Card(
                          color: Colors.white,
                          margin: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 2,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () {
                              showDialog(
                                context: context,
                                builder: (context) =>
                                    GRPODetailDialog(purchaseOrder: po),
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Header PO
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              po.noPo,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 18,
                                                color: Color(0xFF111827),
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              po.supplier,
                                              style: const TextStyle(
                                                fontSize: 15,
                                                color: Color(0xFF6B7280),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: () {
                                            switch (po.status.toLowerCase()) {
                                              case 'pending':
                                                return Colors.orange.shade100;
                                              case 'shipping':
                                                return const Color(
                                                  0xFFFEF3C7,
                                                ); // kuning muda
                                              case 'received':
                                                return Colors.green.shade100;
                                              default:
                                                return Colors.grey.shade200;
                                            }
                                          }(),
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(
                                              () {
                                                switch (po.status
                                                    .toLowerCase()) {
                                                  case 'pending':
                                                    return Icons.more_horiz;
                                                  case 'shipping':
                                                    return Icons
                                                        .pending_rounded;
                                                  case 'received':
                                                    return Icons
                                                        .check_circle_outline;
                                                  default:
                                                    return Icons.help_outline;
                                                }
                                              }(),
                                              color: () {
                                                switch (po.status
                                                    .toLowerCase()) {
                                                  case 'pending':
                                                    return const Color(
                                                      0xFFE09100,
                                                    );
                                                  case 'shipping':
                                                    return const Color(
                                                      0xFFD97706,
                                                    ); // kuning tua
                                                  case 'received':
                                                    return Colors
                                                        .green
                                                        .shade800;
                                                  default:
                                                    return Colors.grey;
                                                }
                                              }(),
                                              size: 18,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              po.status.toUpperCase(),
                                              style: TextStyle(
                                                color: () {
                                                  switch (po.status
                                                      .toLowerCase()) {
                                                    case 'pending':
                                                      return Colors
                                                          .orange
                                                          .shade800;
                                                    case 'shipping':
                                                      return const Color(
                                                        0xFFD97706,
                                                      ); // kuning tua
                                                    case 'received':
                                                      return Colors
                                                          .green
                                                          .shade800;
                                                    default:
                                                      return Colors.grey;
                                                  }
                                                }(),
                                                fontWeight: FontWeight.bold,
                                                fontSize: 13,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  // Info Section
                                  Container(
                                    width: double
                                        .infinity, // Pastikan lebar penuh!
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF9FAFB),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 16,
                                      horizontal: 12,
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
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
                                            Text(
                                              'Date',
                                              style: const TextStyle(
                                                fontSize: 13,
                                                color: Color(0xFF6B7280),
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              DateFormat(
                                                'dd MMM',
                                              ).format(DateTime.parse(po.date)),
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 15,
                                                color: Color(0xFF111827),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(
                                          width: 60,
                                        ), // Lebar jarak
                                        // Items
                                        Column(
                                          children: [
                                            const Icon(
                                              Icons.inventory_2,
                                              size: 18,
                                              color: Color(0xFF6B7280),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              'Items',
                                              style: const TextStyle(
                                                fontSize: 13,
                                                color: Color(0xFF6B7280),
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              '${po.items.length}',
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
                                  // Tap to view details
                                  Text(
                                    'Tap to view details',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Color(0xFF6B7280),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
              // Received Tab
              receivedPO.isEmpty
                  ? const Center(child: Text('Tidak ada PO Received.'))
                  : ListView.builder(
                      itemCount: receivedPO.length,
                      itemBuilder: (context, index) {
                        final po = receivedPO[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          child: ExpansionTile(
                            title: Text(po.noPo),
                            subtitle: Text('${po.supplier} • ${po.date}'),
                            trailing: Text(
                              po.status,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Nomor PO: ${po.noPo}'),
                                    Text('Tanggal PO: ${po.date}'),
                                    Text('Supplier: ${po.supplier}'),
                                    Text('Status: ${po.status}'),
                                    const SizedBox(height: 8),
                                    const Text(
                                      'Daftar Item:',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    ...po.items.map(
                                      (item) => ListTile(
                                        title: Text(item.itemName),
                                        subtitle: Text(
                                          'Kode: ${item.itemCode}',
                                        ),
                                        trailing: Text(
                                          '${item.qty} ${item.unit}',
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: ElevatedButton.icon(
                                        icon: const Icon(Icons.info_outline),
                                        label: const Text('Detail'),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: const Color(
                                            0xFFE91E63,
                                          ),
                                          foregroundColor: Colors.white,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                        ),
                                        onPressed: () {
                                          showDialog(
                                            context: context,
                                            builder: (context) =>
                                                GRPODetailDialog(
                                                  purchaseOrder: po,
                                                ),
                                          );
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ],
          ),
        );
      },
    );
  }
}
