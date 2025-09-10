import 'package:flutter/material.dart';
import '../../../utils/responsive.dart';
import '../../../widgets/sidebar.dart';
import '../../../widgets/top_nav_bar.dart';
import '../../../widgets/pagination_widget.dart';
import '../../../config/theme_config.dart';
import 'direct_purchase_form_dialog.dart';
import '../../../models/direct_purchase.dart';
import '../../../utils/number_utils.dart';
import 'direct_purchase_detail.dart';
import 'widgets/index.dart' as widgets;
import 'direct_purchase_utils.dart';
import '../../../services/direct_purchase_service.dart';
import 'dart:async';
import '../../../middleware/position_middleware.dart';
import '../../../services/authService/auth_service.dart';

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
  // Raw lists per status untuk penggabungan tab Pending
  List<DirectPurchase> _pendingOnly = [];
  List<DirectPurchase> _approvedAmPurchases = [];
  List<DirectPurchase> _approvedScmPurchases = [];

  // UI state
  bool _isLoading = true;
  bool _isRefreshing = false;
  String? _error;
  String _currentStatus = 'pending';

  // User permissions
  String _currentUserPosition = '';

  // Pagination state
  int _currentPage = 1;
  final int _perPage = 20;
  bool _hasMoreData = true;
  bool _isLoadingMore = false;
  final Map<String, int> _pageByStatus = {
    'pending': 1,
    'approved_am': 1,
    'approved_scm': 1,
    'approved': 1,
    'reject': 1,
  };
  final Map<String, bool> _hasMoreByStatus = {
    'pending': true,
    'approved_am': true,
    'approved_scm': true,
    'approved': true,
    'reject': true,
  };
  final Map<String, bool> _isLoadingMoreByStatus = {
    'pending': false,
    'approved_am': false,
    'approved_scm': false,
    'approved': false,
    'reject': false,
  };

  // Search debounce
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        _onTabChanged(_tabController.index);
      }
    });
    _searchController.addListener(_onSearchChanged);
    _initializeData();
    _fetchUserPosition();
  }

  void _initializeData() {
    _loadAllStatusesInitial();
  }

  Future<void> _fetchUserPosition() async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) {
        print('DEBUG: No valid token found');
        return;
      }

      final userData = await AuthService.getTokenAndUserData();
      print('DEBUG: User data from AuthService: $userData');

      if (userData['success'] == true && userData['user'] != null) {
        final user = userData['user']['user'];
        print('DEBUG: User object: $user');

        // Try multiple ways to get position data
        String positionName = '';

        // Method 1: user['position']['position_name']
        final position = user?['position'] as Map<String, dynamic>?;
        print('DEBUG: Position data (method 1): $position');
        if (position != null) {
          positionName = position['position_name']?.toString() ?? '';
        }

        // Method 2: user['position_name'] (direct)
        if (positionName.isEmpty) {
          positionName = user?['position_name']?.toString() ?? '';
          print('DEBUG: Position name (method 2): "$positionName"');
        }

        // Method 3: user['position'] as string
        if (positionName.isEmpty) {
          positionName = user?['position']?.toString() ?? '';
          print('DEBUG: Position name (method 3): "$positionName"');
        }

        print('DEBUG: Final position name: "$positionName"');

        if (mounted) {
          setState(() {
            _currentUserPosition = positionName.toLowerCase();
          });
          print('DEBUG: Set _currentUserPosition to: "$_currentUserPosition"');
        }
      }
    } catch (e) {
      print('DEBUG: Error fetching user position: $e');
      // If error, default to no permission
      if (mounted) {
        setState(() {
          _currentUserPosition = '';
        });
      }
    }
  }

  void _onSearchChanged() {
    _debounceSearch();
  }

  void _debounceSearch() {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 500), () {
      _loadAllStatusesInitial();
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
      // Untuk kompatibilitas, arahkan initial/refresh ke load seluruh status.
      if (isInitialLoad || isRefresh) {
        await _loadAllStatusesInitial();
        return;
      }

      // Load more hanya untuk status aktif
      if (isLoadMore) {
        await _loadMoreForStatus(_currentStatus);
        return;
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

  Future<void> _loadAllStatusesInitial() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final searchQuery = _searchController.text.isNotEmpty
          ? _searchController.text
          : null;

      final List<ApiResult<List<DirectPurchase>>> results = await Future.wait([
        DirectPurchaseService.getDirectPurchases(
          page: 1,
          perPage: _perPage,
          status: 'pending',
          search: searchQuery,
        ),
        DirectPurchaseService.getDirectPurchases(
          page: 1,
          perPage: _perPage,
          status: 'approved_am',
          search: searchQuery,
        ),
        DirectPurchaseService.getDirectPurchases(
          page: 1,
          perPage: _perPage,
          status: 'approved_scm',
          search: searchQuery,
        ),
        DirectPurchaseService.getDirectPurchases(
          page: 1,
          perPage: _perPage,
          status: 'approved',
          search: searchQuery,
        ),
        DirectPurchaseService.getDirectPurchases(
          page: 1,
          perPage: _perPage,
          status: 'reject',
          search: searchQuery,
        ),
      ]);

      final ApiResult<List<DirectPurchase>> pendingRes = results[0];
      final ApiResult<List<DirectPurchase>> approvedAmRes = results[1];
      final ApiResult<List<DirectPurchase>> approvedScmRes = results[2];
      final ApiResult<List<DirectPurchase>> approvedRes = results[3];
      final ApiResult<List<DirectPurchase>> rejectedRes = results[4];

      if (!pendingRes.success &&
          !approvedAmRes.success &&
          !approvedScmRes.success &&
          !approvedRes.success &&
          !rejectedRes.success) {
        throw Exception(
          pendingRes.message ??
              approvedAmRes.message ??
              approvedScmRes.message ??
              approvedRes.message ??
              rejectedRes.message ??
              'Gagal memuat data',
        );
      }

      final pendingList = pendingRes.success
          ? pendingRes.data
          : <DirectPurchase>[];
      final approvedAmList = approvedAmRes.success
          ? approvedAmRes.data
          : <DirectPurchase>[];
      final approvedScmList = approvedScmRes.success
          ? approvedScmRes.data
          : <DirectPurchase>[];
      final approvedList = approvedRes.success
          ? approvedRes.data
          : <DirectPurchase>[];
      final rejectedList = rejectedRes.success
          ? rejectedRes.data
          : <DirectPurchase>[];

      setState(() {
        _pendingOnly = pendingList;
        _approvedAmPurchases = approvedAmList;
        _approvedScmPurchases = approvedScmList;
        _pendingPurchases = [
          ..._pendingOnly,
          ..._approvedAmPurchases,
          ..._approvedScmPurchases,
        ];
        _approvedPurchases = approvedList;
        _rejectedPurchases = rejectedList;

        _pageByStatus['pending'] = 1;
        _pageByStatus['approved_am'] = 1;
        _pageByStatus['approved_scm'] = 1;
        _pageByStatus['approved'] = 1;
        _pageByStatus['reject'] = 1;

        _hasMoreByStatus['pending'] = pendingList.length >= _perPage;
        _hasMoreByStatus['approved_am'] = approvedAmList.length >= _perPage;
        _hasMoreByStatus['approved_scm'] = approvedScmList.length >= _perPage;
        _hasMoreByStatus['approved'] = approvedList.length >= _perPage;
        _hasMoreByStatus['reject'] = rejectedList.length >= _perPage;

        _allPurchases = [
          ..._pendingPurchases,
          ..._approvedPurchases,
          ..._rejectedPurchases,
        ];
        _filteredPurchases = _allPurchases;
        _isLoading = false;
        _isRefreshing = false;
        _hasMoreData =
            _hasMoreByStatus[_mapTabToStatusKey(_currentStatus)] ?? true;
        _currentPage = _pageByStatus[_mapTabToStatusKey(_currentStatus)] ?? 1;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Error loading data: ${e.toString()}';
        _isLoading = false;
        _isRefreshing = false;
      });
    }
  }

  Future<void> _loadMoreForStatus(String status) async {
    if (!mounted) return;
    if (!(_hasMoreByStatus[status] ?? true)) return;

    setState(() {
      _isLoadingMoreByStatus[status] = true;
    });

    try {
      final nextPage = (_pageByStatus[status] ?? 1) + 1;
      final response = await DirectPurchaseService.getDirectPurchases(
        page: nextPage,
        perPage: _perPage,
        status: status,
        search: _searchController.text.isNotEmpty
            ? _searchController.text
            : null,
      );

      if (!response.success) {
        throw Exception(response.message ?? 'Unknown error');
      }

      final newPurchases = response.data;

      setState(() {
        if (status == 'pending') {
          _pendingOnly.addAll(newPurchases);
        } else if (status == 'approved_am') {
          _approvedAmPurchases.addAll(newPurchases);
        } else if (status == 'approved_scm') {
          _approvedScmPurchases.addAll(newPurchases);
        } else if (status == 'approved') {
          _approvedPurchases.addAll(newPurchases);
        } else if (status == 'reject') {
          _rejectedPurchases.addAll(newPurchases);
        }

        _pendingPurchases = [
          ..._pendingOnly,
          ..._approvedAmPurchases,
          ..._approvedScmPurchases,
        ];

        _pageByStatus[status] = nextPage;
        _hasMoreByStatus[status] = newPurchases.length >= _perPage;

        _allPurchases = [
          ..._pendingPurchases,
          ..._approvedPurchases,
          ..._rejectedPurchases,
        ];
        _filteredPurchases = _allPurchases;

        _isLoadingMoreByStatus[status] = false;
        if (_mapTabToStatusKey(_currentStatus) == status) {
          _isLoadingMore = false;
          _hasMoreData = _hasMoreByStatus[status] ?? true;
          _currentPage = _pageByStatus[status] ?? 1;
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Error loading data: ${e.toString()}';
        _isLoadingMoreByStatus[status] = false;
        if (status == _currentStatus) {
          _isLoadingMore = false;
        }
      });
    }
  }

  void _updateTabLists(List<DirectPurchase> purchases) {
    _pendingPurchases = purchases.where((p) => p.isPending).toList();
    _approvedPurchases = purchases.where((p) => p.isApproved).toList();
    _rejectedPurchases = purchases.where((p) => p.isRejected).toList();
  }

  void _filterPurchases() {
    // Client-side filter tidak digunakan lagi, reset ke full data
    setState(() {
      _filteredPurchases = _allPurchases;
      _updateTabLists(_allPurchases);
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
    final statuses = ['pending', 'approved', 'rejected'];
    final newStatus = statuses[index];

    if (_currentStatus != newStatus) {
      setState(() {
        _currentStatus = newStatus;
        final statusKey = _mapTabToStatusKey(newStatus);
        _currentPage = _pageByStatus[statusKey] ?? 1;
        _hasMoreData = _hasMoreByStatus[statusKey] ?? true;
        _isLoadingMore = _isLoadingMoreByStatus[statusKey] ?? false;
      });
    }
  }

  Future<void> _refreshData() async {
    await _loadAllStatusesInitial();
  }

  void _loadPreviousPage() {
    // Opsional: biasanya pagination mundur tidak perlu request baru jika kita tidak menyimpan halaman terpisah.
    // Untuk kesederhanaan, abaikan previous page dan fokus pada load more.
  }

  void _loadNextPage() {
    // Pending tab: load pending -> approved_am -> approved_scm
    if (_currentStatus == 'pending') {
      if (_hasMoreByStatus['pending'] == true) {
        _isLoadingMore = true;
        _loadMoreForStatus('pending');
        return;
      }
      if (_hasMoreByStatus['approved_am'] == true) {
        _isLoadingMore = true;
        _loadMoreForStatus('approved_am');
        return;
      }
      if (_hasMoreByStatus['approved_scm'] == true) {
        _isLoadingMore = true;
        _loadMoreForStatus('approved_scm');
        return;
      }
      return;
    }

    if (_currentStatus == 'approved' && _hasMoreByStatus['approved'] == true) {
      _isLoadingMore = true;
      _loadMoreForStatus('approved');
      return;
    }

    if (_currentStatus == 'rejected' && _hasMoreByStatus['reject'] == true) {
      _isLoadingMore = true;
      _loadMoreForStatus('reject');
      return;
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

  void _showDetailDialog(String purchaseId) {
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
          _buildRefreshButton(),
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
        currentPage:
            _pageByStatus[_mapTabToStatusKey(_currentStatus)] ?? _currentPage,
        totalItems: _currentStatus == 'approved'
            ? _approvedPurchases.length
            : _currentStatus == 'rejected'
            ? _rejectedPurchases.length
            : _pendingPurchases.length,
        perPage: _perPage,
        hasMoreData:
            _hasMoreByStatus[_mapTabToStatusKey(_currentStatus)] ??
            _hasMoreData,
        isLoading:
            _isLoadingMoreByStatus[_mapTabToStatusKey(_currentStatus)] ??
            _isLoadingMore,
        onPreviousPage: _currentPage > 1 ? () => _loadPreviousPage() : null,
        onNextPage: _hasMoreData ? () => _loadNextPage() : null,
      );
    }

    return PaginationWidget(
      currentPage:
          _pageByStatus[_mapTabToStatusKey(_currentStatus)] ?? _currentPage,
      totalItems: _currentStatus == 'approved'
          ? _approvedPurchases.length
          : _currentStatus == 'rejected'
          ? _rejectedPurchases.length
          : _pendingPurchases.length,
      perPage: _perPage,
      hasMoreData:
          _hasMoreByStatus[_mapTabToStatusKey(_currentStatus)] ?? _hasMoreData,
      isLoading:
          _isLoadingMoreByStatus[_mapTabToStatusKey(_currentStatus)] ??
          _isLoadingMore,
      onPreviousPage: _currentPage > 1 ? () => _loadPreviousPage() : null,
      onNextPage: _hasMoreData ? () => _loadNextPage() : null,
    );
  }

  String _mapTabToStatusKey(String tab) {
    if (tab == 'approved') return 'approved';
    if (tab == 'rejected') return 'reject';
    return 'pending';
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
      label: const Text('Add new Direct Purchase'),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    );
  }

  Widget _buildRefreshButton() {
    final bool isBusy = _isLoading || _isRefreshing || _isLoadingMore;
    return OutlinedButton.icon(
      onPressed: isBusy ? null : () => _refreshData(),
      icon: isBusy
          ? SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(
                  AppTheme.primaryColor,
                ),
              ),
            )
          : const Icon(Icons.refresh),
      label: const Text('Refresh Data'),
      style: OutlinedButton.styleFrom(
        foregroundColor: const Color(0xFF6B7280),
        side: const BorderSide(color: Color(0xFFE5E7EB)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    );
  }
}
