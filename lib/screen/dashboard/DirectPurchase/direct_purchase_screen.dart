import 'package:flutter/material.dart';
import '../../../utils/responsive.dart';
import '../../../widgets/sidebar.dart';
import '../../../widgets/mobile_drawer.dart';
import '../../../widgets/top_nav_bar.dart';
import 'add_direct_purchase_dialog.dart';
import '../../../services/direct_purchase_service.dart';
import '../../../models/direct_purchase.dart';
import 'package:intl/intl.dart';
import '../../../utils/number_utils.dart';
import '../DirectPurchase/direct_purchase_detail.dart';

class DirectPurchaseScreen extends StatefulWidget {
  const DirectPurchaseScreen({super.key});

  @override
  State<DirectPurchaseScreen> createState() => _DirectPurchaseScreenState();
}

class _DirectPurchaseScreenState extends State<DirectPurchaseScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _topSearchController = TextEditingController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  List<DirectPurchase> _allPurchases = [];
  List<DirectPurchase> _filteredPurchases = [];
  List<DirectPurchase> _pendingPurchases = [];
  List<DirectPurchase> _approvedPurchases = [];
  List<DirectPurchase> _draftPurchases = [];
  List<DirectPurchase> _rejectedPurchases = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this); // 4 tab

    // Add listener untuk search controller agar UI update real-time
    _searchController.addListener(() {
      setState(() {}); // Rebuild UI ketika search text berubah
    });

    _loadDirectPurchases();
  }

  Future<void> _loadDirectPurchases() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final purchases = await DirectPurchaseService.getDirectPurchases();

      // Sort dari yang terbaru
      purchases.sort(
        (a, b) => DateTime.parse(
          b.purchaseDate,
        ).compareTo(DateTime.parse(a.purchaseDate)),
      );

      if (mounted) {
        setState(() {
          _allPurchases = purchases;
          _filteredPurchases = purchases;
          _pendingPurchases = purchases
              .where((p) => p.status.toLowerCase() == 'pending')
              .toList();
          _approvedPurchases = purchases
              .where((p) => p.status.toLowerCase() == 'approved')
              .toList();
          _draftPurchases = purchases
              .where((p) => p.status.toLowerCase() == 'draft')
              .toList();
          _rejectedPurchases = purchases
              .where((p) => p.status.toLowerCase() == 'rejected')
              .toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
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
        onPressed: () => _showAddDirectPurchaseDialog(context),
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: const Icon(Icons.add, color: Colors.white, size: 28),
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
              onRefresh: _loadDirectPurchases,
              color: const Color(0xFFE91E63),
              child: _buildDirectPurchaseContent(false, true),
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
                    onRefresh: _loadDirectPurchases,
                    color: const Color(0xFFE91E63),
                    child: _buildDirectPurchaseContent(false, false),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileContentWithHeader() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFFE91E63)),
      );
    }

    if (_error != null) {
      return _buildErrorState();
    }

    return RefreshIndicator(
      onRefresh: _loadDirectPurchases,
      color: const Color(0xFFE91E63),
      child: NestedScrollView(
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
                child: Column(
                  children: [
                    // Title row dengan search button
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            "Direct Purchase",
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
                            onPressed: () {
                              showSearch(
                                context: context,
                                delegate: DirectPurchaseSearchDelegate(
                                  _allPurchases,
                                ),
                              );
                            },
                            icon: const Icon(
                              Icons.search_rounded,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    // Tabs
                    Container(
                      margin: EdgeInsets.zero,
                      padding: EdgeInsets.zero,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: TabBar(
                          isScrollable: true,
                          controller: _tabController,
                          labelColor: Colors.white,
                          unselectedLabelColor: Colors.white70,
                          indicatorColor: Colors.white,
                          indicatorWeight: 3,
                          indicatorPadding: EdgeInsets.zero,
                          labelPadding: EdgeInsets.symmetric(
                            horizontal: 12,
                          ), // tab lebih rapat
                          labelStyle: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                          tabs: [
                            Tab(
                              child: Row(
                                children: [
                                  const Text('Draft'),
                                  const SizedBox(width: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      _draftPurchases.length.toString(),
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
                                children: [
                                  const Text('Pending'),
                                  const SizedBox(width: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      _pendingPurchases.length.toString(),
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
                                children: [
                                  const Text('Approved'),
                                  const SizedBox(width: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      _approvedPurchases.length.toString(),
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
                                children: [
                                  const Text('Rejected'),
                                  const SizedBox(width: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      _rejectedPurchases.length.toString(),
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
            _draftPurchases.isEmpty
                ? _buildEmptyState('No draft purchases')
                : _buildScrollablePurchasesList(_draftPurchases),
            _pendingPurchases.isEmpty
                ? _buildEmptyState('No pending purchases')
                : _buildScrollablePurchasesList(_pendingPurchases),
            _approvedPurchases.isEmpty
                ? _buildEmptyState('No approved purchases')
                : _buildScrollablePurchasesList(_approvedPurchases),
            _rejectedPurchases.isEmpty
                ? _buildEmptyState('No rejected purchases')
                : _buildScrollablePurchasesList(_rejectedPurchases),
          ],
        ),
      ),
    );
  }

  Widget _buildScrollablePurchasesList(List<DirectPurchase> purchases) {
    return RefreshIndicator(
      onRefresh: _loadDirectPurchases,
      color: const Color(0xFFE91E63),
      child: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: purchases.length,
        itemBuilder: (context, index) =>
            _buildEnhancedPurchaseCard(purchases[index]),
      ),
    );
  }

  Widget _buildMobileContent() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFFE91E63)),
      );
    }

    if (_error != null) {
      return _buildErrorState();
    }

    return TabBarView(
      controller: _tabController,
      children: [
        _pendingPurchases.isEmpty
            ? _buildEmptyState('No pending purchases')
            : _buildMobilePurchasesList(_pendingPurchases),
        _approvedPurchases.isEmpty
            ? _buildEmptyState('No approved purchases')
            : _buildMobilePurchasesList(_approvedPurchases),
      ],
    );
  }

  Widget _buildErrorState() {
    return Container(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF2F2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.error_outline_rounded,
              size: 64,
              color: Color(0xFFEF4444),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Oops! Something went wrong',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            _error ?? 'Unknown error occurred',
            style: const TextStyle(fontSize: 16, color: Color(0xFF6B7280)),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFE91E63),
              borderRadius: BorderRadius.circular(12),
            ),
            child: ElevatedButton.icon(
              onPressed: _loadDirectPurchases,
              icon: const Icon(Icons.refresh_rounded, color: Colors.white),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    final bool isSearchActive = _searchController.text.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              isSearchActive ? Icons.search_off : Icons.receipt_long_outlined,
              size: 64,
              color: const Color(0xFF9CA3AF),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            isSearchActive ? 'No results found' : message,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            isSearchActive
                ? 'Try adjusting your search terms or clear the search to see all purchases.'
                : 'Create a new direct purchase request to get started',
            style: const TextStyle(fontSize: 16, color: Color(0xFF6B7280)),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          if (isSearchActive) ...[
            // Clear search button for search results
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFE91E63)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: ElevatedButton.icon(
                onPressed: () {
                  _searchController.clear();
                  _searchPurchases('');
                },
                icon: const Icon(Icons.clear, color: Color(0xFFE91E63)),
                label: const Text('Clear Search'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFFE91E63),
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ] else ...[
            // Add new purchase button for empty state
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFE91E63),
                borderRadius: BorderRadius.circular(12),
              ),
              child: ElevatedButton.icon(
                onPressed: () => _showAddDirectPurchaseDialog(context),
                icon: const Icon(Icons.add_rounded, color: Colors.white),
                label: const Text('Add New Purchase'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMobilePurchasesList(List<DirectPurchase> purchases) {
    return RefreshIndicator(
      onRefresh: _loadDirectPurchases,
      color: const Color(0xFFE91E63),
      child: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: purchases.length,
        itemBuilder: (context, index) =>
            _buildEnhancedPurchaseCard(purchases[index]),
      ),
    );
  }

  Widget _buildEnhancedPurchaseCard(DirectPurchase purchase) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            showDialog(
              context: context,
              builder: (context) =>
                  DirectPurchaseDetailDialog(purchaseId: purchase.id!),
            );
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'DP-${DateTime.now().year}-${purchase.id?.toString().padLeft(4, '0') ?? '0000'}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Color(0xFF1F2937),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            purchase.supplier,
                            style: const TextStyle(
                              color: Color(0xFF6B7280),
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            purchase.expenseType,
                            style: const TextStyle(
                              color: Color(0xFF9CA3AF),
                              fontSize: 13,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _buildModernStatusBadge(purchase.status),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          _buildInfoColumn(
                            'Date',
                            DateFormat(
                              'dd MMM',
                            ).format(DateTime.parse(purchase.purchaseDate)),
                            Icons.calendar_today_rounded,
                          ),
                          const SizedBox(width: 20),
                          _buildInfoColumn(
                            'Items',
                            '${purchase.items.length}',
                            Icons.inventory_2_rounded,
                          ),
                          const Spacer(),
                          _buildInfoColumn(
                            'Total',
                            NumberUtils.formatCurrency(purchase.totalAmount),
                            Icons.payments_rounded,
                            isAmount: true,
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Tap to view details',
                            style: TextStyle(
                              color: Colors.grey[500],
                              fontSize: 12,
                            ),
                          ),
                          Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 16,
                            color: Colors.grey[400],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoColumn(
    String label,
    String value,
    IconData icon, {
    bool isAmount = false,
  }) {
    return Column(
      children: [
        Icon(icon, size: 20, color: const Color(0xFF6B7280)),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: isAmount ? 14 : 16,
            fontWeight: FontWeight.w600,
            color: isAmount ? const Color(0xFF059669) : const Color(0xFF1F2937),
          ),
        ),
      ],
    );
  }

  Widget _buildModernStatusBadge(String status) {
    Color backgroundColor;
    Color textColor;
    IconData icon;

    switch (status.toLowerCase()) {
      case 'pending':
      case 'pending area manager':
        backgroundColor = const Color(0xFFFEF3C7);
        textColor = const Color(0xFFD97706);
        icon = Icons.pending_rounded;
        break;
      case 'approved':
        backgroundColor = const Color(0xFFDCFCE7);
        textColor = const Color(0xFF059669);
        icon = Icons.check_circle_rounded;
        break;
      case 'rejected':
        backgroundColor = const Color(0xFFFFF1F2);
        textColor = const Color(0xFFB91C1C);
        icon = Icons.cancel_rounded;
        break;
      default:
        backgroundColor = const Color(0xFFF3F4F6);
        textColor = const Color(0xFF6B7280);
        icon = Icons.info_rounded;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: textColor),
          const SizedBox(width: 6),
          Text(
            status.toUpperCase(),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDirectPurchaseContent(bool isMobile, bool isTablet) {
    return RefreshIndicator(
      onRefresh: _loadDirectPurchases,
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
            // Title
            Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Text(
                "Direct Purchase",
                style: TextStyle(
                  fontSize: isMobile ? 24 : 28,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF111827),
                ),
              ),
            ),

            // Header with Search and Actions
            Container(
              padding: EdgeInsets.all(isMobile ? 12 : 24),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: Color(0xFFF1F5F9), width: 1),
                ),
              ),
              child: Column(
                children: [
                  if (isMobile) ...[
                    // Mobile: Stack vertically
                    Container(
                      height: 48,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8F9FA),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: _searchController.text.isNotEmpty
                              ? const Color(0xFFE91E63)
                              : const Color(0xFFE5E7EB),
                        ),
                      ),
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: 'Search purchases...',
                          hintStyle: const TextStyle(color: Color(0xFF9CA3AF)),
                          prefixIcon: Icon(
                            Icons.search,
                            color: _searchController.text.isNotEmpty
                                ? const Color(0xFFE91E63)
                                : const Color(0xFF9CA3AF),
                          ),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(
                                    Icons.clear,
                                    color: Color(0xFF9CA3AF),
                                  ),
                                  onPressed: () {
                                    _searchController.clear();
                                    _searchPurchases('');
                                  },
                                )
                              : null,
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 15,
                          ),
                        ),
                        onChanged: _searchPurchases,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(child: _buildFilterButton()),
                        const SizedBox(width: 16),
                        Expanded(flex: 2, child: _buildAddButton(isMobile)),
                      ],
                    ),
                  ] else ...[
                    // Desktop & Tablet: Single row
                    Row(
                      children: [
                        // Search Field
                        Expanded(
                          child: Container(
                            height: 48,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8F9FA),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: _searchController.text.isNotEmpty
                                    ? const Color(0xFFE91E63)
                                    : const Color(0xFFE5E7EB),
                              ),
                            ),
                            child: TextField(
                              controller: _searchController,
                              decoration: InputDecoration(
                                hintText:
                                    'Search by ID, supplier, items, status...',
                                hintStyle: const TextStyle(
                                  color: Color(0xFF9CA3AF),
                                ),
                                prefixIcon: Icon(
                                  Icons.search,
                                  color: _searchController.text.isNotEmpty
                                      ? const Color(0xFFE91E63)
                                      : const Color(0xFF9CA3AF),
                                ),
                                suffixIcon: _searchController.text.isNotEmpty
                                    ? IconButton(
                                        icon: const Icon(
                                          Icons.clear,
                                          color: Color(0xFF9CA3AF),
                                        ),
                                        onPressed: () {
                                          _searchController.clear();
                                          _searchPurchases('');
                                        },
                                      )
                                    : null,
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 15,
                                ),
                              ),
                              onChanged: _searchPurchases,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),

                        // Add New Direct Purchase Button
                        _buildAddButton(isMobile),
                      ],
                    ),
                  ],
                ],
              ),
            ),

            // Search Results Indicator
            if (_searchController.text.isNotEmpty)
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: isMobile ? 12 : 24,
                  vertical: 12,
                ),
                decoration: const BoxDecoration(
                  color: Color(0xFFF3F4F6),
                  border: Border(
                    bottom: BorderSide(color: Color(0xFFE5E7EB), width: 1),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.search,
                      size: 16,
                      color: Color(0xFF6B7280),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Search results for "${_searchController.text}"',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF6B7280),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE91E63),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${_filteredPurchases.length} found',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () {
                        _searchController.clear();
                        _searchPurchases('');
                      },
                      child: const Text(
                        'Clear',
                        style: TextStyle(
                          color: Color(0xFFE91E63),
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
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
                tabs: [
                  Tab(text: 'Draft (${_draftPurchases.length})'),
                  Tab(text: 'Pending (${_pendingPurchases.length})'),
                  Tab(text: 'Approved (${_approvedPurchases.length})'),
                  Tab(text: 'Rejected (${_rejectedPurchases.length})'),
                ],
              ),
            ),

            // Tab Content
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                  ? _buildErrorState()
                  : Column(
                      children: [
                        Expanded(
                          child: TabBarView(
                            controller: _tabController,
                            children: [
                              // Draft Tab
                              _draftPurchases.isEmpty
                                  ? _buildEmptyState('No draft purchases')
                                  : _buildRequestTable(
                                      _draftPurchases,
                                      isMobile,
                                      isTablet,
                                    ),
                              // Pending Tab
                              _pendingPurchases.isEmpty
                                  ? _buildEmptyState('No pending purchases')
                                  : _buildRequestTable(
                                      _pendingPurchases,
                                      isMobile,
                                      isTablet,
                                    ),
                              // Approved Tab
                              _approvedPurchases.isEmpty
                                  ? _buildEmptyState('No approved purchases')
                                  : _buildRequestTable(
                                      _approvedPurchases,
                                      isMobile,
                                      isTablet,
                                    ),
                              // Rejected Tab
                              _rejectedPurchases.isEmpty
                                  ? _buildEmptyState('No rejected purchases')
                                  : _buildRequestTable(
                                      _rejectedPurchases,
                                      isMobile,
                                      isTablet,
                                    ),
                            ],
                          ),
                        ),
                        // ...pagination jika perlu...
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterButton() {
    return Container(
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
    );
  }

  Widget _buildAddButton(bool isMobile) {
    return ElevatedButton.icon(
      onPressed: () {
        _showAddDirectPurchaseDialog(context);
      },
      icon: const Icon(Icons.add, size: 20),
      label: Text(isMobile ? 'Add New' : 'Add New Direct Purchase'),
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFFE91E63),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        elevation: 0,
      ),
    );
  }

  void _showAddDirectPurchaseDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return const AddDirectPurchaseDialog();
      },
    ).then((_) => _loadDirectPurchases());
  }

  Widget _buildRequestTable(
    List<DirectPurchase> purchases,
    bool isMobile,
    bool isTablet,
  ) {
    if (purchases.isEmpty) {
      return _buildEmptyState('No purchases found');
    }

    if (isMobile) {
      return ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        itemCount: purchases.length,
        itemBuilder: (context, index) =>
            _buildMobileRequestCard(purchases[index]),
      );
    } else {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: SingleChildScrollView(
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFE5E7EB)),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Table Header
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: const BoxDecoration(
                    color: Color(0xFFF8F9FA),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(8),
                      topRight: Radius.circular(8),
                    ),
                  ),
                  child: Row(
                    children: [
                      _buildHeaderCell('Purchase ID', flex: 2),
                      _buildHeaderCell('Date', flex: 2),
                      _buildHeaderCell('Supplier', flex: 2),
                      _buildHeaderCell('Items', flex: 1),
                      _buildHeaderCell('Total', flex: 2),
                      _buildHeaderCell('Status', flex: 2),
                      _buildHeaderCell('Action', flex: 1),
                    ],
                  ),
                ),
                // Table Rows - Constrained height to prevent overflow
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: isTablet ? 400 : 500),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: purchases.length,
                    itemBuilder: (context, index) {
                      DirectPurchase purchase = purchases[index];
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: index == purchases.length - 1
                                  ? Colors.transparent
                                  : const Color(0xFFE5E7EB),
                              width: 1,
                            ),
                          ),
                        ),
                        child: Row(
                          children: [
                            _buildDataCell(
                              'DP-${DateTime.now().year}-${purchase.id?.toString().padLeft(4, '0') ?? '0000'}',
                              flex: 2,
                            ),
                            _buildDataCell(
                              DateFormat(
                                'dd/MM/yyyy',
                              ).format(DateTime.parse(purchase.purchaseDate)),
                              flex: 2,
                            ),
                            _buildDataCell(purchase.supplier, flex: 2),
                            _buildDataCell(
                              purchase.items.length.toString(),
                              flex: 1,
                            ),
                            _buildDataCell(
                              NumberUtils.formatCurrency(purchase.totalAmount),
                              flex: 2,
                            ),
                            _buildStatusCell(purchase.status, flex: 2),
                            _buildActionCell(purchase, flex: 1),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
  }

  Widget _buildHeaderCell(String text, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 12,
          color: Color(0xFF374151),
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget _buildDataCell(String text, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget _buildStatusCell(String status, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: status.toLowerCase() == 'approved'
              ? const Color(0xFFF0FDF4)
              : const Color(0xFFFEF3C7),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          status.toLowerCase() == 'pending' ? 'Pending' : status,
          style: TextStyle(
            fontSize: 12,
            color: status.toLowerCase() == 'approved'
                ? const Color(0xFF16A34A)
                : const Color(0xFFD97706),
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  Widget _buildActionCell(DirectPurchase purchase, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: ElevatedButton(
        onPressed: () async {
          await showDialog(
            context: context,
            builder: (context) =>
                DirectPurchaseDetailDialog(purchaseId: purchase.id!),
          );
          _loadDirectPurchases(); // selalu refresh setelah dialog ditutup
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFE91E63),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          elevation: 0,
        ),
        child: const Text('Detail'),
      ),
    );
  }

  Widget _buildMobileRequestCard(DirectPurchase purchase) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with number and status
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 8,
              runSpacing: 8,
              children: [
                Text(
                  'DP-${DateTime.now().year}-${purchase.id?.toString().padLeft(4, '0') ?? '0000'}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Color(0xFF374151),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: purchase.status.toLowerCase() == 'approved'
                        ? const Color(0xFFF0FDF4)
                        : const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    purchase.status.toLowerCase() == 'pending'
                        ? 'Pending'
                        : purchase.status,
                    style: TextStyle(
                      fontSize: 12,
                      color: purchase.status.toLowerCase() == 'approved'
                          ? const Color(0xFF16A34A)
                          : const Color(0xFFD97706),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Details
            _buildInfoRow('Supplier', purchase.supplier),
            _buildInfoRow(
              'Date',
              DateFormat(
                'dd/MM/yyyy',
              ).format(DateTime.parse(purchase.purchaseDate)),
            ),
            _buildInfoRow('Quantity', '${purchase.items.length} items'),
            _buildInfoRow(
              'Total',
              NumberUtils.formatCurrency(purchase.totalAmount),
            ),

            const SizedBox(height: 16),

            // Action button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) =>
                        DirectPurchaseDetailDialog(purchaseId: purchase.id!),
                  ).then(
                    (_) => _loadDirectPurchases(),
                  ); // refresh setelah dialog ditutup
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE91E63),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 0,
                ),
                child: const Text('Detail'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF374151),
                fontWeight: FontWeight.w500,
              ),
            ),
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
        borderRadius: BorderRadius.circular(6),
      ),
      child: Center(
        child: Icon(icon, size: 16, color: const Color(0xFF6B7280)),
      ),
    );
  }

  void _searchPurchases(String query) {
    if (query.isEmpty) {
      setState(() {
        _filteredPurchases = _allPurchases;
        _draftPurchases = _allPurchases
            .where((p) => p.status.toLowerCase() == 'draft')
            .toList();
        _pendingPurchases = _allPurchases
            .where((p) => p.status.toLowerCase() == 'pending')
            .toList();
        _approvedPurchases = _allPurchases
            .where((p) => p.status.toLowerCase() == 'approved')
            .toList();
        _rejectedPurchases = _allPurchases
            .where((p) => p.status.toLowerCase() == 'rejected')
            .toList();
      });
      return;
    }

    final lowercaseQuery = query.toLowerCase();

    setState(() {
      _filteredPurchases = _allPurchases.where((purchase) {
        // Search dalam ID purchase
        final purchaseId =
            'DP-${DateTime.now().year}-${purchase.id?.toString().padLeft(4, '0') ?? '0000'}';

        return purchaseId.toLowerCase().contains(lowercaseQuery) ||
            purchase.supplier.toLowerCase().contains(lowercaseQuery) ||
            purchase.purchaseDate.toLowerCase().contains(lowercaseQuery) ||
            purchase.expenseType.toLowerCase().contains(lowercaseQuery) ||
            purchase.status.toLowerCase().contains(lowercaseQuery) ||
            purchase.notes?.toLowerCase().contains(lowercaseQuery) == true ||
            purchase.items.any(
              (item) =>
                  item.itemName.toLowerCase().contains(lowercaseQuery) ||
                  item.description.toLowerCase().contains(lowercaseQuery) ||
                  item.unit?.toLowerCase().contains(lowercaseQuery) == true,
            );
      }).toList();

      // Update semua tab berdasarkan hasil filter
      _draftPurchases = _filteredPurchases
          .where((p) => p.status.toLowerCase() == 'draft')
          .toList();
      _pendingPurchases = _filteredPurchases
          .where((p) => p.status.toLowerCase() == 'pending')
          .toList();
      _approvedPurchases = _filteredPurchases
          .where((p) => p.status.toLowerCase() == 'approved')
          .toList();
      _rejectedPurchases = _filteredPurchases
          .where((p) => p.status.toLowerCase() == 'rejected')
          .toList();
    });
  }
}

class DirectPurchaseSearchDelegate extends SearchDelegate<String> {
  final List<DirectPurchase> purchases;

  DirectPurchaseSearchDelegate(this.purchases);

  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = '';
        },
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, '');
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return buildSuggestions(context);
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    if (query.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(32),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search, size: 64, color: Color(0xFF9CA3AF)),
            SizedBox(height: 16),
            Text(
              'Search Direct Purchases',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Color(0xFF374151),
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Search by ID, supplier, items, status, or any details',
              style: TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    final lowercaseQuery = query.toLowerCase();
    final filteredPurchases = purchases.where((purchase) {
      // Search dalam ID purchase
      final purchaseId =
          'DP-${DateTime.now().year}-${purchase.id?.toString().padLeft(4, '0') ?? '0000'}';

      return purchaseId.toLowerCase().contains(lowercaseQuery) ||
          purchase.supplier.toLowerCase().contains(lowercaseQuery) ||
          purchase.purchaseDate.toLowerCase().contains(lowercaseQuery) ||
          purchase.expenseType.toLowerCase().contains(lowercaseQuery) ||
          purchase.status.toLowerCase().contains(lowercaseQuery) ||
          purchase.notes?.toLowerCase().contains(lowercaseQuery) == true ||
          purchase.items.any(
            (item) =>
                item.itemName.toLowerCase().contains(lowercaseQuery) ||
                item.description.toLowerCase().contains(lowercaseQuery) ||
                item.unit?.toLowerCase().contains(lowercaseQuery) == true,
          );
    }).toList();

    if (filteredPurchases.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.search_off, size: 64, color: Color(0xFF9CA3AF)),
            const SizedBox(height: 16),
            const Text(
              'No results found',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Color(0xFF374151),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'No purchases match "$query"',
              style: const TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: filteredPurchases.length,
      itemBuilder: (context, index) {
        final purchase = filteredPurchases[index];
        final purchaseId =
            'DP-${DateTime.now().year}-${purchase.id?.toString().padLeft(4, '0') ?? '0000'}';

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: const BorderSide(color: Color(0xFFE5E7EB)),
          ),
          child: ListTile(
            title: Text(
              purchaseId,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  purchase.supplier,
                  style: const TextStyle(
                    color: Color(0xFF6B7280),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: purchase.status.toLowerCase() == 'approved'
                            ? const Color(0xFFDCFCE7)
                            : purchase.status.toLowerCase() == 'pending'
                            ? const Color(0xFFFEF3C7)
                            : const Color(0xFFF3F4F6),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        purchase.status.toUpperCase(),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: purchase.status.toLowerCase() == 'approved'
                              ? const Color(0xFF059669)
                              : purchase.status.toLowerCase() == 'pending'
                              ? const Color(0xFFD97706)
                              : const Color(0xFF6B7280),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${purchase.items.length} items',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF9CA3AF),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            trailing: Text(
              NumberUtils.formatCurrency(purchase.totalAmount),
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Color(0xFF059669),
                fontSize: 14,
              ),
            ),
            onTap: () {
              close(context, '');
              showDialog(
                context: context,
                builder: (context) =>
                    DirectPurchaseDetailDialog(purchaseId: purchase.id!),
              );
            },
          ),
        );
      },
    );
  }
}
