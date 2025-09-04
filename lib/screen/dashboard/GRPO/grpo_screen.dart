import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../widgets/sidebar.dart';
import '../../../widgets/top_nav_bar.dart';
import '../../../config/theme_config.dart';
import 'grpo_form_dialog.dart';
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
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  late Future<List<PurchaseOrder>> _pendingPOFuture;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _pendingPOFuture = PurchaseOrderService.fetchPendingPO();
  }

  Future<void> _refreshData() async {
    setState(() {
      _pendingPOFuture = PurchaseOrderService.fetchPendingPO();
    });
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
                TopNavBar(scaffoldKey: _scaffoldKey, showMenuButton: false),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _refreshData,
                    color: AppTheme.primaryColor,
                    child: _buildGRPOContent(false),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGRPOContent(bool isTablet) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isTablet ? 16 : 24),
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
          _buildTitle(isTablet),
          _buildHeader(),
          _buildTabs(),
          _buildTabContent(isTablet),
          _buildPagination(),
        ],
      ),
    );
  }

  Widget _buildTitle(bool isTablet) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Text(
        "GRPO",
        style: TextStyle(
          fontSize: isTablet ? 26 : 28,
          fontWeight: FontWeight.bold,
          color: const Color(0xFF111827),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return GRPOUtils.buildHeader(
      context,
      searchController: _searchController,
      onAdd: () => _showAddGRPODialog(context),
    );
  }

  Widget _buildTabs() {
    return FutureBuilder<List<PurchaseOrder>>(
      future: _pendingPOFuture,
      builder: (context, snapshot) {
        int pendingCount = 0;
        int receivedCount = 0;
        if (snapshot.hasData) {
          pendingCount = snapshot.data!
              .where((po) => po.status == 'shipping' || po.status == 'pending')
              .length;
          receivedCount = snapshot.data!
              .where((po) => po.status == 'received')
              .length;
        }
        return GRPOUtils.buildTabs(
          _tabController,
          pendingCount: pendingCount,
          receivedCount: receivedCount,
        );
      },
    );
  }

  Widget _buildTabContent(bool isTablet) {
    return Expanded(
      child: TabBarView(
        controller: _tabController,
        children: [_buildPendingTab(isTablet), _buildReceivedTab(isTablet)],
      ),
    );
  }

  Widget _buildPendingTab(bool isTablet) {
    return FutureBuilder<List<PurchaseOrder>>(
      future: _pendingPOFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        final poList = (snapshot.data ?? [])
            .where((po) => po.status == 'shipping' || po.status == 'pending')
            .toList();

        if (poList.isEmpty) {
          return widgets.GRPOEmptyState(
            message: 'Tidak ada PO Pending.',
            onActionPressed: () => _showAddGRPODialog(context),
          );
        }

        return isTablet ? _buildTabletView(poList) : _buildDesktopTable(poList);
      },
    );
  }

  Widget _buildReceivedTab(bool isTablet) {
    return FutureBuilder<List<PurchaseOrder>>(
      future: _pendingPOFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        final poList = (snapshot.data ?? [])
            .where((po) => po.status == 'received')
            .toList();

        if (poList.isEmpty) {
          return widgets.GRPOEmptyState(
            message: 'Tidak ada PO Received.',
            onActionPressed: () => _showAddGRPODialog(context),
          );
        }

        return isTablet ? _buildTabletView(poList) : _buildDesktopTable(poList);
      },
    );
  }

  Widget _buildTabletView(List<PurchaseOrder> poList) {
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: poList.length,
      itemBuilder: (context, index) =>
          _buildEnhancedPurchaseOrderCard(poList[index]),
    );
  }

  Widget _buildPagination() {
    return GRPOUtils.buildPagination();
  }

  void _showAddGRPODialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return const GRPOFormDialog();
      },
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
          _buildTableHeader(),
          _buildTableBody(poList),
          _buildTableFooter(poList.length),
        ],
      ),
    );
  }

  Widget _buildTableHeader() {
    return Container(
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
          Expanded(flex: 2, child: _buildTableHeaderCell('Purchase Order')),
          Expanded(flex: 3, child: _buildTableHeaderCell('Supplier')),
          Expanded(flex: 2, child: _buildTableHeaderCell('Date')),
          Expanded(flex: 1, child: _buildTableHeaderCell('Items')),
          Expanded(flex: 2, child: _buildTableHeaderCell('Status')),
          Expanded(flex: 1, child: _buildTableHeaderCell('Action')),
        ],
      ),
    );
  }

  Widget _buildTableBody(List<PurchaseOrder> poList) {
    return Expanded(
      child: ListView.builder(
        itemCount: poList.length,
        itemBuilder: (context, index) {
          final po = poList[index];
          final isLastItem = index == poList.length - 1;

          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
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
                    DateFormat('dd MMM yyyy').format(DateTime.parse(po.date)),
                  ),
                ),
                Expanded(flex: 1, child: _buildDataCell('${po.items.length}')),
                Expanded(flex: 2, child: _buildStatusCell(po.status)),
                Expanded(
                  flex: 1,
                  child: _buildActionCell(() {
                    showDialog(
                      context: context,
                      builder: (context) => GRPODetailDialog(purchaseOrder: po),
                    );
                  }),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTableFooter(int totalItems) {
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
          _buildPaginationControls(),
        ],
      ),
    );
  }

  Widget _buildPaginationControls() {
    return Row(
      children: [
        const Text(
          'The page on',
          style: TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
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
    );
  }

  Widget _buildTableHeaderCell(String text) {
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
