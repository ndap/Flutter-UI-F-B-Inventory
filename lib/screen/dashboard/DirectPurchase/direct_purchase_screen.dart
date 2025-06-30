import 'package:flutter/material.dart';
import '../../../utils/responsive.dart';
import '../../../widgets/dashboard/top_nav_bar.dart';
import '../../../widgets//dashboard/sidebar.dart';
import 'add_direct_purchase_dialog.dart';
import '../../../services/direct_purchase_service.dart';
import '../../../models/direct_purchase.dart';
import 'package:intl/intl.dart';
import '../../../utils/number_utils.dart';
import '../DirectPurchase/direct_purchase_detail.dart';

class DirectPurchaseScreen extends StatefulWidget {
  const DirectPurchaseScreen({Key? key}) : super(key: key);

  @override
  State<DirectPurchaseScreen> createState() => _DirectPurchaseScreenState();
}

class _DirectPurchaseScreenState extends State<DirectPurchaseScreen> with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _searchController = TextEditingController();
  late TabController _tabController;
  
  List<DirectPurchase> _allPurchases = [];
  List<DirectPurchase> _filteredPurchases = [];
  List<DirectPurchase> _pendingPurchases = [];
  List<DirectPurchase> _approvedPurchases = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      setState(() {});
    });
    _loadDirectPurchases();
  }

  Future<void> _loadDirectPurchases() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final purchases = await DirectPurchaseService.getDirectPurchases();
      
      setState(() {
        _allPurchases = purchases;
        _filteredPurchases = purchases;
        _pendingPurchases = purchases.where((p) => p.status.toLowerCase() == 'pending').toList();
        _approvedPurchases = purchases.where((p) => p.status.toLowerCase() == 'approved').toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isMobile = Responsive.isMobile(context);
    final bool isTablet = Responsive.isTablet(context);
    final bool isDesktop = Responsive.isDesktop(context);

    return Scaffold(
      key: _scaffoldKey,
      drawer: isMobile ? const Sidebar() : null,
      appBar: isMobile
          ? AppBar(
              title: const Text('Direct Purchase'),
              leading: IconButton(
                icon: const Icon(Icons.menu),
                onPressed: () {
                  _scaffoldKey.currentState?.openDrawer();
                },
              ),
            )
          : null,
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isMobile) const Sidebar(),
          Expanded(
            child: Column(
              children: [
                if (!isMobile) 
            const Padding(
              padding: EdgeInsets.only(bottom: 16),
              child: Text(
                'Direct Purchase',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
                Expanded(
                  child: isMobile
                      ? _buildMobileLayout()
                      : isTablet
                          ? _buildTabletLayout()
                          : _buildDesktopLayout(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileLayout() {
    return _buildDirectPurchaseContent(true, false);
  }

  Widget _buildTabletLayout() {
    return _buildDirectPurchaseContent(false, true);
  }

  Widget _buildDesktopLayout() {
    return _buildDirectPurchaseContent(false, false);
  }

  Widget _buildDirectPurchaseContent(bool isMobile, bool isTablet) {
    return Padding(
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search direct purchases...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Color(0xFFE91E63)),
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 16),
                    fillColor: Colors.white,
                    filled: true,
                  ),
                  onChanged: _searchPurchases,
                ),
              ),
              const SizedBox(width: 16),
              Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.tune, color: Color(0xFF6B7280), size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Filter',
                      style: TextStyle(
                        color: Color(0xFF6B7280),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              _buildAddButton(isMobile),
            ],
          ),
          const SizedBox(height: 24),
          TabBar(
            controller: _tabController,
            labelColor: const Color(0xFFE91E63),
            unselectedLabelColor: const Color(0xFF6B7280),
            indicatorColor: const Color(0xFFE91E63),
            tabs: const [
              Tab(text: 'All'),
              Tab(text: 'Pending'),
              Tab(text: 'Approved'),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Error: $_error',
                              style: const TextStyle(color: Colors.red),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _loadDirectPurchases,
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _refreshData,
                        child: TabBarView(
                          controller: _tabController,
                          children: [
                            _buildPurchaseList(_filteredPurchases, isMobile, isTablet),
                            _buildPurchaseList(_pendingPurchases, isMobile, isTablet),
                            _buildPurchaseList(_approvedPurchases, isMobile, isTablet),
                          ],
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildPurchaseList(List<DirectPurchase> purchases, bool isMobile, bool isTablet) {
    if (purchases.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.inventory_2_outlined,
              size: 80,
              color: Color(0xFFE5E7EB),
            ),
            const SizedBox(height: 16),
            const Text(
              'No direct purchases found',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF374151),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Create a new direct purchase to get started',
              style: TextStyle(
                color: Color(0xFF6B7280),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => _showAddDirectPurchaseDialog(context),
              icon: const Icon(Icons.add),
              label: const Text('Add Direct Purchase'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE91E63),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: purchases.length,
      itemBuilder: (context, index) {
        final purchase = purchases[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: Color(0xFFE5E7EB)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            purchase.supplier,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF111827),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Purchase Date: ${DateFormat('dd MMM yyyy').format(DateTime.parse(purchase.purchaseDate))}',
                            style: const TextStyle(
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        ],
                      ),
                    ),
                    _buildStatusBadge(purchase.status),
                  ],
                ),
                const SizedBox(height: 16),
                const Divider(color: Color(0xFFE5E7EB)),
                const SizedBox(height: 16),
                Text(
                  'Items (${purchase.items.length})',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF374151),
                  ),
                ),
                const SizedBox(height: 8),
                ...purchase.items.map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: Text(
                          item.itemName,
                          style: const TextStyle(color: Color(0xFF374151)),
                        ),
                      ),
                      Expanded(
                        flex: 1,
                        child: Text(
                          '${item.quantity}x',
                          style: const TextStyle(color: Color(0xFF6B7280)),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          NumberUtils.formatCurrency(item.total),
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF111827),
                          ),
                          textAlign: TextAlign.end,
                        ),
                      ),
                    ],
                  ),
                )).toList(),
                const SizedBox(height: 16),
                const Divider(color: Color(0xFFE5E7EB)),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total Amount',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF374151),
                      ),
                    ),
                    Text(
                      NumberUtils.formatCurrency(purchase.totalAmount),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF111827),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton(
                      onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) => DirectPurchaseDetailDialog(purchaseId: purchase.id!),
                      );
                    },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF6B7280),
                        side: const BorderSide(color: Color(0xFFE5E7EB)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text('View Details'),
                    ),
                    const SizedBox(width: 12),
                    if (purchase.status.toLowerCase() == 'pending')
                      ElevatedButton(
                        onPressed: () {
                          // Edit action
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE91E63),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text('Edit'),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatusBadge(String status) {
    Color backgroundColor;
    Color textColor;
    IconData icon;

    switch (status.toLowerCase()) {
      case 'pending':
        backgroundColor = const Color(0xFFFEF3C7);
        textColor = const Color(0xFFD97706);
        icon = Icons.pending;
        break;
      case 'approved':
        backgroundColor = const Color(0xFFD1FAE5);
        textColor = const Color(0xFF059669);
        icon = Icons.check_circle;
        break;
      case 'rejected':
        backgroundColor = const Color(0xFFFEE2E2);
        textColor = const Color(0xFFDC2626);
        icon = Icons.cancel;
        break;
      default:
        backgroundColor = const Color(0xFFF3F4F6);
        textColor = const Color(0xFF6B7280);
        icon = Icons.info;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: textColor),
          const SizedBox(width: 4),
          Text(
            status.toUpperCase(),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddButton(bool isMobile) {
    return ElevatedButton.icon(
      onPressed: () => _showAddDirectPurchaseDialog(context),
      icon: const Icon(Icons.add),
      label: Text(isMobile ? '' : 'Add Direct Purchase'),
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFFE91E63),
        foregroundColor: Colors.white,
        padding: EdgeInsets.symmetric(
          horizontal: isMobile ? 12 : 24,
          vertical: 12,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  void _showAddDirectPurchaseDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const AddDirectPurchaseDialog(),
    ).then((_) => _refreshData());
  }
  
  void _searchPurchases(String query) {
    if (query.isEmpty) {
      setState(() {
        _filteredPurchases = _allPurchases;
        _pendingPurchases = _allPurchases.where((p) => p.status.toLowerCase() == 'pending').toList();
        _approvedPurchases = _allPurchases.where((p) => p.status.toLowerCase() == 'approved').toList();
      });
      return;
    }
    
    final lowercaseQuery = query.toLowerCase();
    
    setState(() {
      _filteredPurchases = _allPurchases.where((purchase) {
        return purchase.supplier.toLowerCase().contains(lowercaseQuery) ||
               purchase.purchaseDate.toLowerCase().contains(lowercaseQuery) ||
               purchase.expenseType.toLowerCase().contains(lowercaseQuery) ||
               purchase.notes?.toLowerCase().contains(lowercaseQuery) == true ||
               purchase.items.any((item) => 
                 item.itemName.toLowerCase().contains(lowercaseQuery) ||
                 item.description.toLowerCase().contains(lowercaseQuery)
               );
      }).toList();
      
      _pendingPurchases = _filteredPurchases.where((p) => p.status.toLowerCase() == 'pending').toList();
      _approvedPurchases = _filteredPurchases.where((p) => p.status.toLowerCase() == 'approved').toList();
    });
  }
  
  Future<void> _refreshData() async {
    _searchController.clear();
    await _loadDirectPurchases();
  }
}