import 'package:flutter/material.dart';
import '../../../utils/responsive.dart';
import '../../../widgets/sidebar.dart';
import '../../../widgets/top_nav_bar.dart';
import '../../../widgets/pagination_widget.dart';
import '../../../config/theme_config.dart';
import 'widgets/direct_purchase_form_dialog.dart';
import '../../../models/direct_purchase.dart';
import '../../../utils/number_utils.dart';
import 'direct_purchase_detail.dart';
import 'widgets/index.dart' as widgets;
import 'direct_purchase_utils.dart';
import '../../../services/direct_purchase_service.dart';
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
  List<DirectPurchase> _pendingPurchases = [];
  List<DirectPurchase> _approvedPurchases = [];
  List<DirectPurchase> _rejectedPurchases = [];

  // UI state
  bool _isLoading = true;
  bool _isRefreshing = false;
  String? _error;
  String _currentStatus = 'pending';

  // Pagination state
  int _currentPage = 1;
  final int _perPage = 20;
  bool _hasMoreData = true;
  bool _isLoadingMore = false;

  // Search debounce
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _searchController.addListener(_onSearchChanged);
    _initializeData();
  }

  void _initializeData() {
    _loadDirectPurchases(isInitialLoad: true);
  }

  void _onSearchChanged() {
    _debounceSearch();
  }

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
      final response = await DirectPurchaseService.getDirectPurchases(
        page: _currentPage,
        perPage: _perPage,
        status: _currentStatus,
        search: _searchController.text.isNotEmpty
            ? _searchController.text
            : null,
      );

      if (response.success) {
        final newPurchases = response.data;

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
      } else {
        throw Exception(response.message ?? 'Unknown error');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Error loading data: ${e.toString()}';
          _isLoading = false;
          _isRefreshing = false;
          _isLoadingMore = false;
        });
      }
    }
  }

  void _updateTabLists(List<DirectPurchase> purchases) {
    _pendingPurchases = purchases.where((p) => p.isPending).toList();
    _approvedPurchases = purchases.where((p) => p.isApproved).toList();
    _rejectedPurchases = purchases.where((p) => p.isRejected).toList();
  }

  void _filterPurchases() {
    final query = _searchController.text.toLowerCase().trim();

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
    final statuses = ['pending', 'approved', 'reject'];
    final newStatus = statuses[index];

    if (_currentStatus != newStatus) {
      setState(() {
        _currentStatus = newStatus;
        _currentPage = 1;
        _hasMoreData = true;
      });
      _loadDirectPurchases(isInitialLoad: true);
    }
  }

  Future<void> _refreshData() async {
    await _loadDirectPurchases(isRefresh: true);
  }

  void _loadPreviousPage() {
    if (_currentPage > 1) {
      setState(() {
        _currentPage--;
        _hasMoreData = true;
      });
      _loadDirectPurchases(isLoadMore: true);
    }
  }

  void _loadNextPage() {
    if (_hasMoreData) {
      _loadDirectPurchases(isLoadMore: true);
    }
  }

  void _showAddDirectPurchaseDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const DirectPurchaseFormDialog(),
    ).then((result) {
      if (result == true) {
        _refreshData();
      }
    });
  }

  void _showDetailDialog(int purchaseId) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return DirectPurchaseDetailDialog(purchaseId: purchaseId);
      },
    ).then((result) {
      if (result == true) {
        _refreshData();
      }
    });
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
    return Row(
      children: [
        const Sidebar(),
        Expanded(
          child: Column(
            children: [
              TopNavBar(scaffoldKey: _scaffoldKey, showMenuButton: false),
              Expanded(child: _buildDirectPurchaseContent(false)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDirectPurchaseContent(bool isTablet) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isTablet ? 16 : 24),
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
          _buildTitle(isTablet),
          _buildHeader(isTablet),
          _buildTabs(),
          _buildTabContent(isTablet),
          _buildPagination(isTablet),
        ],
      ),
    );
  }

  Widget _buildTitle(bool isTablet) {
    return Padding(
      padding: EdgeInsets.only(bottom: isTablet ? 16 : 24),
      child: Text(
        "Direct Purchase",
        style: TextStyle(
          fontSize: isTablet ? 24 : 28,
          fontWeight: FontWeight.bold,
          color: const Color(0xFF111827),
        ),
      ),
    );
  }

  Widget _buildHeader(bool isTablet) {
    return Container(
      padding: EdgeInsets.all(isTablet ? 16 : 24),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF1F5F9), width: 1)),
      ),
      child: Row(
        children: [
          Expanded(child: _buildSearchBar()),
          const SizedBox(width: 16),
          _buildFilterButton(),
          const SizedBox(width: 16),
          _buildAddButton(),
        ],
      ),
    );
  }

  Widget _buildTabs() {
    return widgets.DirectPurchaseTabs(
      tabController: _tabController,
      pendingCount: _pendingPurchases.length,
      approvedCount: _approvedPurchases.length,
      rejectedCount: _rejectedPurchases.length,
    );
  }

  Widget _buildTabContent(bool isTablet) {
    return Expanded(
      child: TabBarView(
        controller: _tabController,
        children: [
          DirectPurchaseUtils.buildPurchaseTable(
            _pendingPurchases,
            false,
            isTablet,
            onDetailPressed: _showDetailDialog,
          ),
          DirectPurchaseUtils.buildPurchaseTable(
            _approvedPurchases,
            false,
            isTablet,
            onDetailPressed: _showDetailDialog,
          ),
          DirectPurchaseUtils.buildPurchaseTable(
            _rejectedPurchases,
            false,
            isTablet,
            onDetailPressed: _showDetailDialog,
          ),
        ],
      ),
    );
  }

  Widget _buildPagination(bool isTablet) {
    if (isTablet) {
      return CompactPaginationWidget(
        currentPage: _currentPage,
        totalItems: _allPurchases.length,
        perPage: _perPage,
        hasMoreData: _hasMoreData,
        isLoading: _isLoadingMore,
        onPreviousPage: _currentPage > 1 ? () => _loadPreviousPage() : null,
        onNextPage: _hasMoreData ? () => _loadNextPage() : null,
      );
    }

    return PaginationWidget(
      currentPage: _currentPage,
      totalItems: _allPurchases.length,
      perPage: _perPage,
      hasMoreData: _hasMoreData,
      isLoading: _isLoadingMore,
      onPreviousPage: _currentPage > 1 ? () => _loadPreviousPage() : null,
      onNextPage: _hasMoreData ? () => _loadNextPage() : null,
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
          borderSide: BorderSide(color: AppTheme.primaryColor),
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
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    );
  }
}
