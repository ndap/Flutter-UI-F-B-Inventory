import 'package:flutter/material.dart';
import '../../../utils/responsive.dart';
import '../../../widgets/sidebar.dart';
import '../../../widgets/mobile_drawer.dart';
import '../../../widgets/top_nav_bar.dart';
import 'add_direct_purchase_dialog.dart';
// import '../../../services/direct_purchase_service.dart'; // Disconnected
import '../../../models/direct_purchase.dart';
import 'package:intl/intl.dart';
import '../../../utils/number_utils.dart';
import 'direct_purchase_detail.dart';
import 'widgets/index.dart' as widgets;
import 'direct_purchase_utils.dart';
import 'dart:async';

class DirectPurchaseScreen extends StatefulWidget {
  const DirectPurchaseScreen({super.key});

  @override
  State<DirectPurchaseScreen> createState() => _DirectPurchaseScreenState();
}

class _DirectPurchaseScreenState extends State<DirectPurchaseScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Data state
  List<DirectPurchase> _allPurchases = [];
  List<DirectPurchase> _filteredPurchases = [];
  List<DirectPurchase> _draftPurchases = [];
  List<DirectPurchase> _pendingPurchases = [];
  List<DirectPurchase> _approvedPurchases = [];
  List<DirectPurchase> _rejectedPurchases = [];

  // UI state
  bool _isLoading = true;
  bool _isRefreshing = false;
  String? _error;
  String _currentStatus = 'all';

  // Pagination state
  int _currentPage = 1;
  int _perPage = 20;
  bool _hasMoreData = true;
  bool _isLoadingMore = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _searchController.addListener(_onSearchChanged);
    _initializeData();
  }

  void _initializeData() {
    debugPrint('🔄 Initializing Direct Purchase data with dummy data...');
    _loadDirectPurchases(isInitialLoad: true);
  }

  void _onSearchChanged() {
    _debounceSearch();
  }

  Timer? _searchDebounce;
  void _debounceSearch() {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 500), () {
      _filterPurchases();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    _searchDebounce?.cancel();
    super.dispose();
  }

  // Generate dummy data
  List<DirectPurchase> _generateDummyData() {
    final List<DirectPurchase> dummyPurchases = [];

    // Generate draft purchases
    for (int i = 1; i <= 5; i++) {
      final itemPrice = (i * 50000).toDouble();
      final quantity = i * 10;
      final totalPrice = itemPrice * quantity;

      dummyPurchases.add(
        DirectPurchase(
          directPurchaseId: 'DP-2024-${i.toString().padLeft(4, '0')}',
          purchaseStoreName: 'Toko Dummy ${i}',
          purchaseDate: DateTime.now()
              .subtract(Duration(days: i))
              .toIso8601String(),
          status: 'draft',
          notes: 'Catatan draft untuk toko ${i}',
          totalDirPurch: totalPrice.toString(),
          isInterface: false,
          details: [
            DirectPurchaseDetail(
              item: Item(
                itemId: 'ITEM-${i.toString().padLeft(3, '0')}',
                itemName: 'Item Dummy ${i}',
                description: 'Deskripsi item dummy ${i}',
                unit: 'PCS',
              ),
              quantity: quantity,
              itemPrice: itemPrice,
              itemTotalPrice: totalPrice,
            ),
          ],
          expense: Expense(
            expenseId: 'EXP-OPR-001',
            expenseName: 'Operasional',
          ),
        ),
      );
    }

    // Generate pending purchases
    for (int i = 6; i <= 10; i++) {
      final itemPrice = (i * 75000).toDouble();
      final quantity = i * 5;
      final totalPrice = itemPrice * quantity;

      dummyPurchases.add(
        DirectPurchase(
          directPurchaseId: 'DP-2024-${i.toString().padLeft(4, '0')}',
          purchaseStoreName: 'Toko Pending ${i}',
          purchaseDate: DateTime.now()
              .subtract(Duration(days: i))
              .toIso8601String(),
          status: 'pending',
          notes: 'Catatan pending untuk toko ${i}',
          totalDirPurch: totalPrice.toString(),
          isInterface: false,
          details: [
            DirectPurchaseDetail(
              item: Item(
                itemId: 'ITEM-${i.toString().padLeft(3, '0')}',
                itemName: 'Item Pending ${i}',
                description: 'Deskripsi item pending ${i}',
                unit: 'BOX',
              ),
              quantity: quantity,
              itemPrice: itemPrice,
              itemTotalPrice: totalPrice,
            ),
          ],
          expense: Expense(expenseId: 'EXP-MKT-001', expenseName: 'Marketing'),
        ),
      );
    }

    // Generate approved purchases
    for (int i = 11; i <= 15; i++) {
      final itemPrice = (i * 100000).toDouble();
      final quantity = i * 2;
      final totalPrice = itemPrice * quantity;

      dummyPurchases.add(
        DirectPurchase(
          directPurchaseId: 'DP-2024-${i.toString().padLeft(4, '0')}',
          purchaseStoreName: 'Toko Approved ${i}',
          purchaseDate: DateTime.now()
              .subtract(Duration(days: i))
              .toIso8601String(),
          status: 'approved',
          notes: 'Catatan approved untuk toko ${i}',
          totalDirPurch: totalPrice.toString(),
          isInterface: false,
          details: [
            DirectPurchaseDetail(
              item: Item(
                itemId: 'ITEM-${i.toString().padLeft(3, '0')}',
                itemName: 'Item Approved ${i}',
                description: 'Deskripsi item approved ${i}',
                unit: 'KG',
              ),
              quantity: quantity,
              itemPrice: itemPrice,
              itemTotalPrice: totalPrice,
            ),
          ],
          expense: Expense(expenseId: 'EXP-PRD-001', expenseName: 'Produksi'),
        ),
      );
    }

    // Generate rejected purchases
    for (int i = 16; i <= 20; i++) {
      final itemPrice = (i * 25000).toDouble();
      final quantity = i * 3;
      final totalPrice = itemPrice * quantity;

      dummyPurchases.add(
        DirectPurchase(
          directPurchaseId: 'DP-2024-${i.toString().padLeft(4, '0')}',
          purchaseStoreName: 'Toko Rejected ${i}',
          purchaseDate: DateTime.now()
              .subtract(Duration(days: i))
              .toIso8601String(),
          status: 'reject',
          notes: 'Catatan rejected untuk toko ${i}',
          totalDirPurch: totalPrice.toString(),
          isInterface: false,
          details: [
            DirectPurchaseDetail(
              item: Item(
                itemId: 'ITEM-${i.toString().padLeft(3, '0')}',
                itemName: 'Item Rejected ${i}',
                description: 'Deskripsi item rejected ${i}',
                unit: 'LITER',
              ),
              quantity: quantity,
              itemPrice: itemPrice,
              itemTotalPrice: totalPrice,
            ),
          ],
          expense: Expense(
            expenseId: 'EXP-MNT-001',
            expenseName: 'Maintenance',
          ),
        ),
      );
    }

    return dummyPurchases;
  }

  Future<void> _loadDirectPurchases({
    bool isInitialLoad = false,
    bool isRefresh = false,
    bool isLoadMore = false,
  }) async {
    if (!mounted) return;

    if (isInitialLoad) {
      setState(() {
        _isLoading = true;
        _error = null;
        _currentPage = 1;
        _hasMoreData = true;
      });
    } else if (isRefresh) {
      setState(() {
        _isRefreshing = true;
        _currentPage = 1;
        _hasMoreData = true;
      });
    } else if (isLoadMore) {
      setState(() {
        _isLoadingMore = true;
      });
    }

    try {
      debugPrint(
        '📡 Loading dummy Direct Purchases - Page: $_currentPage, PerPage: $_perPage',
      );

      // Simulate API delay
      await Future.delayed(const Duration(milliseconds: 800));

      // Generate dummy data
      final newPurchases = _generateDummyData();
      debugPrint(
        '✅ Successfully loaded ${newPurchases.length} dummy purchases',
      );

      // Sort by purchase date (newest first)
      newPurchases.sort((a, b) {
        try {
          return DateTime.parse(
            b.purchaseDate,
          ).compareTo(DateTime.parse(a.purchaseDate));
        } catch (e) {
          debugPrint('⚠️ Error parsing date: $e');
          return 0;
        }
      });

      if (isInitialLoad || isRefresh) {
        setState(() {
          _allPurchases = newPurchases;
          _filteredPurchases = newPurchases;
          _updateTabLists(newPurchases);
          _isLoading = false;
          _isRefreshing = false;
          _hasMoreData = newPurchases.length >= _perPage;
        });
      } else if (isLoadMore) {
        setState(() {
          _allPurchases.addAll(newPurchases);
          _filteredPurchases.addAll(newPurchases);
          _updateTabLists(_allPurchases);
          _isLoadingMore = false;
          _hasMoreData = newPurchases.length >= _perPage;
          _currentPage++;
        });
      }

      debugPrint('📊 Total purchases: ${_allPurchases.length}');
      debugPrint(
        '📊 Draft: ${_draftPurchases.length}, Pending: ${_pendingPurchases.length}, Approved: ${_approvedPurchases.length}, Rejected: ${_rejectedPurchases.length}',
      );
    } catch (e, stackTrace) {
      debugPrint('💥 Exception occurred: $e');
      debugPrint('💥 Stack trace: $stackTrace');

      if (mounted) {
        setState(() {
          _error = 'Error loading dummy data: ${e.toString()}';
          _isLoading = false;
          _isRefreshing = false;
          _isLoadingMore = false;
        });
      }
    }
  }

  void _updateTabLists(List<DirectPurchase> purchases) {
    _draftPurchases = purchases.where((p) => p.isDraft).toList();
    _pendingPurchases = purchases.where((p) => p.isPending).toList();
    _approvedPurchases = purchases.where((p) => p.isApproved).toList();
    _rejectedPurchases = purchases.where((p) => p.isRejected).toList();

    debugPrint(
      '🔄 Updated tab lists - Draft: ${_draftPurchases.length}, Pending: ${_pendingPurchases.length}, Approved: ${_approvedPurchases.length}, Rejected: ${_rejectedPurchases.length}',
    );
  }

  void _filterPurchases() {
    final query = _searchController.text.toLowerCase().trim();
    debugPrint('🔍 Filtering purchases with query: "$query"');

    if (query.isEmpty) {
      setState(() {
        _filteredPurchases = _allPurchases;
        _updateTabLists(_allPurchases);
      });
      return;
    }

    final filtered = _allPurchases.where((purchase) {
      return _purchaseMatchesQuery(purchase, query);
    }).toList();

    debugPrint(
      '🔍 Filtered results: ${filtered.length} out of ${_allPurchases.length}',
    );

    setState(() {
      _filteredPurchases = filtered;
      _updateTabLists(filtered);
    });
  }

  bool _purchaseMatchesQuery(DirectPurchase purchase, String query) {
    return purchase.directPurchaseId?.toLowerCase().contains(query) == true ||
        purchase.purchaseStoreName.toLowerCase().contains(query) ||
        purchase.purchaseDate.toLowerCase().contains(query) ||
        purchase.expense?.expenseName.toLowerCase().contains(query) == true ||
        purchase.status.toLowerCase().contains(query) ||
        purchase.notes?.toLowerCase().contains(query) == true ||
        purchase.details.any(
          (item) =>
              item.getItemName().toLowerCase().contains(query) ||
              item.getItemDescription().toLowerCase().contains(query) ||
              item.getItemUnit().toLowerCase().contains(query),
        );
  }

  void _onTabChanged(int index) {
    final statuses = ['all', 'draft', 'pending', 'approved', 'reject'];
    final newStatus = statuses[index];

    if (_currentStatus != newStatus) {
      debugPrint('📱 Tab changed from $_currentStatus to $newStatus');
      setState(() {
        _currentStatus = newStatus;
        _currentPage = 1;
        _hasMoreData = true;
      });
      _loadDirectPurchases(isInitialLoad: true);
    }
  }

  Future<void> _refreshData() async {
    debugPrint('🔄 Refreshing data...');
    await _loadDirectPurchases(isRefresh: true);
  }

  void _showAddDirectPurchaseDialog(BuildContext context) {
    debugPrint('➕ Opening Add Direct Purchase dialog');
    showDialog(
      context: context,
      builder: (context) => const AddDirectPurchaseDialog(),
    ).then((result) {
      if (result == true) {
        debugPrint('✅ Direct Purchase added, refreshing data...');
        _refreshData();
      }
    });
  }

  void _navigateToDetail(DirectPurchase purchase) {
    debugPrint('🔍 Navigating to detail: ${purchase.directPurchaseId}');
    showDialog(
      context: context,
      builder: (context) => DirectPurchaseDetailDialog(
        purchaseId: int.tryParse(purchase.directPurchaseId ?? '0') ?? 0,
      ),
    ).then((result) {
      if (result == true) {
        debugPrint('✅ Returning from detail, refreshing data...');
        _refreshData();
      }
    });
  }

  void _showDetailDialog(int purchaseId) {
    debugPrint('🔍 Showing detail dialog for purchase: $purchaseId');
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return DirectPurchaseDetailDialog(purchaseId: purchaseId);
      },
    );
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
    return widgets.DirectPurchaseFloatingActionButton(
      onPressed: () => _showAddDirectPurchaseDialog(context),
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
          Expanded(child: _buildDirectPurchaseContent(false, true)),
        ],
      ),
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
              Expanded(child: _buildDirectPurchaseContent(false, false)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDirectPurchaseContent(bool isMobile, bool isTablet) {
    return Container(
      width: double.infinity,
      margin: isMobile ? const EdgeInsets.symmetric(horizontal: 4) : null,
      padding: EdgeInsets.all(isMobile ? 8 : 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: const Color.fromRGBO(0, 0, 0, 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          DirectPurchaseUtils.buildTitle(isMobile),

          // Header with Search and Actions
          DirectPurchaseUtils.buildHeader(
            isMobile: isMobile,
            searchController: _searchController,
            onAddPressed: () => _showAddDirectPurchaseDialog(context),
          ),

          // Tabs
          DirectPurchaseUtils.buildTabs(_tabController),

          // Tab Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                DirectPurchaseUtils.buildPurchaseTable(
                  _filteredPurchases,
                  isMobile,
                  isTablet,
                  onDetailPressed: _showDetailDialog,
                ),
                DirectPurchaseUtils.buildPurchaseTable(
                  _draftPurchases,
                  isMobile,
                  isTablet,
                  onDetailPressed: _showDetailDialog,
                ),
                DirectPurchaseUtils.buildPurchaseTable(
                  _pendingPurchases,
                  isMobile,
                  isTablet,
                  onDetailPressed: _showDetailDialog,
                ),
                DirectPurchaseUtils.buildPurchaseTable(
                  _approvedPurchases,
                  isMobile,
                  isTablet,
                  onDetailPressed: _showDetailDialog,
                ),
                DirectPurchaseUtils.buildPurchaseTable(
                  _rejectedPurchases,
                  isMobile,
                  isTablet,
                  onDetailPressed: _showDetailDialog,
                ),
              ],
            ),
          ),

          // Pagination
          DirectPurchaseUtils.buildPagination(isMobile),
        ],
      ),
    );
  }

  Widget _buildMobileContentWithHeader() {
    return NestedScrollView(
      headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) {
        return [
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(color: Color(0xFFE91E63)),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: Column(
                    children: [
                      // Title and Search Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Direct Purchase',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: IconButton(
                              icon: const Icon(
                                Icons.search,
                                color: Colors.white,
                                size: 24,
                              ),
                              onPressed: () {
                                // Handle search
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      // TabBar
                      widgets.DirectPurchaseMobileTabs(
                        tabController: _tabController,
                        allCount: _allPurchases.length,
                        draftCount: _draftPurchases.length,
                        pendingCount: _pendingPurchases.length,
                        approvedCount: _approvedPurchases.length,
                        rejectedCount: _rejectedPurchases.length,
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ];
      },
      body: _buildMobileContent(),
    );
  }

  Widget _buildMobileTab(String text, int count, IconData icon) {
    return Tab(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 16),
          const SizedBox(width: 8),
          Text(text),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              count.toString(),
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFFE91E63),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileContent() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return _buildErrorWidget();
    }

    return TabBarView(
      controller: _tabController,
      children: [
        DirectPurchaseUtils.buildPurchaseTable(
          _filteredPurchases,
          true,
          false,
          onDetailPressed: _showDetailDialog,
        ),
        DirectPurchaseUtils.buildPurchaseTable(
          _draftPurchases,
          true,
          false,
          onDetailPressed: _showDetailDialog,
        ),
        DirectPurchaseUtils.buildPurchaseTable(
          _pendingPurchases,
          true,
          false,
          onDetailPressed: _showDetailDialog,
        ),
        DirectPurchaseUtils.buildPurchaseTable(
          _approvedPurchases,
          true,
          false,
          onDetailPressed: _showDetailDialog,
        ),
        DirectPurchaseUtils.buildPurchaseTable(
          _rejectedPurchases,
          true,
          false,
          onDetailPressed: _showDetailDialog,
        ),
      ],
    );
  }

  Widget _buildTitle(bool isMobile) {
    return Padding(
      padding: EdgeInsets.only(bottom: isMobile ? 12 : 24),
      child: Text(
        "Direct Purchase",
        style: TextStyle(
          fontSize: isMobile ? 24 : 28,
          fontWeight: FontWeight.bold,
          color: const Color(0xFF111827),
        ),
      ),
    );
  }

  Widget _buildHeader(bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 8 : 24),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF1F5F9), width: 1)),
      ),
      child: Column(
        children: [
          if (isMobile) ...[
            // Mobile: Stack vertically
            _buildSearchBar(),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _buildFilterButton()),
                const SizedBox(width: 16),
                Expanded(flex: 2, child: _buildAddButton()),
              ],
            ),
          ] else ...[
            // Desktop & Tablet: Single row
            Row(
              children: [
                // Search Field
                Expanded(child: _buildSearchBar()),
                const SizedBox(width: 16),

                // Filter Button
                _buildFilterButton(),
                const SizedBox(width: 16),

                // Add New Button
                _buildAddButton(),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return TextField(
      controller: _searchController,
      decoration: InputDecoration(
        hintText: 'Cari direct purchase...',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _searchController.text.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  _searchController.clear();
                  _filterPurchases();
                },
              )
            : null,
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
        filled: true,
        fillColor: const Color(0xFFF9FAFB),
      ),
    );
  }

  Widget _buildFilterButton() {
    return OutlinedButton.icon(
      onPressed: () {
        // Handle filter
      },
      icon: const Icon(Icons.filter_list),
      label: const Text('Filter'),
      style: OutlinedButton.styleFrom(
        foregroundColor: const Color(0xFF6B7280),
        side: const BorderSide(color: Color(0xFFE5E7EB)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    );
  }

  Widget _buildAddButton() {
    return ElevatedButton.icon(
      onPressed: () => _showAddDirectPurchaseDialog(context),
      icon: const Icon(Icons.add),
      label: const Text('Tambah Baru'),
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFFE91E63),
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    );
  }

  Widget _buildTabs() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF1F5F9), width: 1)),
      ),
      child: TabBar(
        controller: _tabController,
        onTap: _onTabChanged,
        labelColor: const Color(0xFFE91E63),
        unselectedLabelColor: const Color(0xFF6B7280),
        indicatorColor: const Color(0xFFE91E63),
        indicatorWeight: 3,
        tabs: [
          Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Semua'),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${_allPurchases.length}',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Draft'),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF3CD),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${_draftPurchases.length}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF856404),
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
                const Text('Pending'),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF3CD),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${_pendingPurchases.length}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF856404),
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
                const Text('Approved'),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD4EDDA),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${_approvedPurchases.length}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF155724),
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
                const Text('Rejected'),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8D7DA),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${_rejectedPurchases.length}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF721C24),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPurchaseList(List<DirectPurchase> purchases) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return _buildErrorWidget();
    }

    if (purchases.isEmpty) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      onRefresh: _refreshData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: purchases.length + (_hasMoreData ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == purchases.length) {
            return _buildLoadMoreButton();
          }
          return _buildPurchaseCard(purchases[index]);
        },
      ),
    );
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
          const SizedBox(height: 16),
          Text(
            'Terjadi kesalahan',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.red[700],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _error ?? 'Unknown error',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: Colors.grey[600]),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _refreshData,
            icon: const Icon(Icons.refresh),
            label: const Text('Coba Lagi'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE91E63),
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox_outlined, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'Tidak ada data',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Belum ada direct purchase yang dibuat',
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => _showAddDirectPurchaseDialog(context),
            icon: const Icon(Icons.add),
            label: const Text('Buat Direct Purchase'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE91E63),
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadMoreButton() {
    if (_isLoadingMore) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: ElevatedButton(
          onPressed: _hasMoreData
              ? () => _loadDirectPurchases(isLoadMore: true)
              : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFE91E63),
            foregroundColor: Colors.white,
          ),
          child: const Text('Muat Lebih Banyak'),
        ),
      ),
    );
  }

  Widget _buildPurchaseCard(DirectPurchase purchase) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => _navigateToDetail(purchase),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          purchase.purchaseStoreName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'ID: ${purchase.directPurchaseId ?? 'N/A'}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildStatusChip(purchase.status),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildInfoRow(
                          Icons.calendar_today,
                          'Tanggal',
                          purchase.getFormattedPurchaseDate(),
                        ),
                        const SizedBox(height: 4),
                        _buildInfoRow(
                          Icons.category,
                          'Jenis',
                          purchase.getExpenseName(),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'Total',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          purchase.getFormattedTotalAmount(),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFFE91E63),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (purchase.notes?.isNotEmpty == true) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF9FAFB),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.note, size: 16, color: Colors.grey[600]),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          purchase.notes!,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[700],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.inventory, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 8),
                  Text(
                    '${purchase.details.length} item',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: Colors.grey[400],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color backgroundColor;
    Color textColor;
    String displayText;

    switch (status.toLowerCase()) {
      case 'draft':
        backgroundColor = const Color(0xFFFFF3CD);
        textColor = const Color(0xFF856404);
        displayText = 'Draft';
        break;
      case 'pending':
        backgroundColor = const Color(0xFFFFF3CD);
        textColor = const Color(0xFF856404);
        displayText = 'Pending';
        break;
      case 'approved':
        backgroundColor = const Color(0xFFD4EDDA);
        textColor = const Color(0xFF155724);
        displayText = 'Approved';
        break;
      case 'reject':
        backgroundColor = const Color(0xFFF8D7DA);
        textColor = const Color(0xFF721C24);
        displayText = 'Rejected';
        break;
      default:
        backgroundColor = const Color(0xFFF3F4F6);
        textColor = const Color(0xFF6B7280);
        displayText = status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        displayText,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: textColor,
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildPagination(bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0xFFF1F5F9), width: 1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Total: ${_allPurchases.length} items',
            style: const TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
          ),
          Row(
            children: [
              IconButton(
                onPressed: _currentPage > 1 ? () {} : null,
                icon: const Icon(Icons.chevron_left),
                color: _currentPage > 1 ? const Color(0xFFE91E63) : Colors.grey,
              ),
              Text(
                'Page $_currentPage',
                style: const TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
              ),
              IconButton(
                onPressed: _hasMoreData ? () {} : null,
                icon: const Icon(Icons.chevron_right),
                color: _hasMoreData ? const Color(0xFFE91E63) : Colors.grey,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
