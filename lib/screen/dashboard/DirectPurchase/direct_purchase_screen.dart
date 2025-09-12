import 'package:flutter/material.dart';
import '../../../widgets/sidebar.dart';
import '../../../widgets/top_nav_bar.dart';
import '../../../widgets/snackbar_helper.dart';
import '../../../config/theme_config.dart';
import 'direct_purchase_form_dialog.dart';
import 'direct_purchase_filter_dialog.dart';
import '../../../models/direct_purchase.dart';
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

  // Search debounce
  Timer? _searchDebounce;

  // Filter state
  Map<String, dynamic> _activeFilters = {};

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
    _loadAllStatusesInitial();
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

  Future<void> _loadAllStatusesInitial() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final searchQuery = _searchController.text.trim().isEmpty
          ? null
          : _searchController.text.trim();

      const statuses = [
        'pending',
        'approved_am',
        'approved_scm',
        'approved',
        'reject',
      ];

      final results = await Future.wait(
        statuses.map(
          (status) => DirectPurchaseService.getDirectPurchases(
            status: status,
            search: searchQuery,
            filters: _activeFilters,
          ),
        ),
      );

      // Check if all requests failed
      if (results.every((result) => !result.success)) {
        throw Exception(results.first.message ?? 'Gagal memuat data');
      }

      // Extract data from results
      final dataLists = results
          .map((result) => result.success ? result.data : <DirectPurchase>[])
          .toList();

      if (mounted) {
        setState(() {
          _pendingOnly = dataLists[0];
          _approvedAmPurchases = dataLists[1];
          _approvedScmPurchases = dataLists[2];
          _approvedPurchases = dataLists[3];
          _rejectedPurchases = dataLists[4];

          _pendingPurchases = [
            ..._pendingOnly,
            ..._approvedAmPurchases,
            ..._approvedScmPurchases,
          ];

          _allPurchases = [
            ..._pendingPurchases,
            ..._approvedPurchases,
            ..._rejectedPurchases,
          ];

          _isLoading = false;
          _isRefreshing = false;
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = 'Error loading data: ${e.toString()}';
        _isLoading = false;
        _isRefreshing = false;
      });

      context.showErrorSnackBar('Error loading data: ${e.toString()}');
    }
  }

  void _onTabChanged(int index) {
    final statuses = ['pending', 'approved', 'rejected'];
    final newStatus = statuses[index];

    if (_currentStatus != newStatus) {
      setState(() {
        _currentStatus = newStatus;
      });
    }
  }

  Future<void> _refreshData() async {
    await _loadAllStatusesInitial();
    if (mounted) {
      context.showInfoSnackBar('Data refreshed successfully!');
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

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => DirectPurchaseFilterDialog(
        currentFilters: _activeFilters,
        onApplyFilters: (filters) {
          setState(() {
            _activeFilters = filters;
          });
          _loadAllStatusesInitial();
        },
      ),
    );
  }

  void _clearFilters() {
    setState(() {
      _activeFilters = {};
    });
    _loadAllStatusesInitial();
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
          if (_activeFilters.isNotEmpty) _buildActiveFilters(),
          _buildTabs(),
          _buildTabContent(isTablet),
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
                  _loadAllStatusesInitial();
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

  Widget _buildFilterButton() {
    final bool hasActiveFilters = _activeFilters.isNotEmpty;
    return OutlinedButton.icon(
      onPressed: _showFilterDialog,
      icon: Icon(
        hasActiveFilters ? Icons.filter_alt : Icons.filter_list,
        color: hasActiveFilters
            ? AppTheme.primaryColor
            : const Color(0xFF6B7280),
      ),
      label: Text(
        hasActiveFilters ? 'Filter (${_activeFilters.length})' : 'Filter',
        style: TextStyle(
          color: hasActiveFilters
              ? AppTheme.primaryColor
              : const Color(0xFF6B7280),
        ),
      ),
      style: OutlinedButton.styleFrom(
        foregroundColor: hasActiveFilters
            ? AppTheme.primaryColor
            : const Color(0xFF6B7280),
        side: BorderSide(
          color: hasActiveFilters
              ? AppTheme.primaryColor
              : const Color(0xFFE5E7EB),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    );
  }

  Widget _buildActiveFilters() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.filter_alt, size: 16, color: AppTheme.primaryColor),
              const SizedBox(width: 8),
              Text(
                'Filter Aktif (${_activeFilters.length})',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primaryColor,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: _clearFilters,
                child: const Text('Clear All'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _activeFilters.entries.map((entry) {
              return _buildFilterChip(entry.key, entry.value);
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String key, dynamic value) {
    String displayText = _getFilterDisplayText(key, value);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.primaryColor.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            displayText,
            style: TextStyle(
              fontSize: 12,
              color: AppTheme.primaryColor,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: () {
              setState(() {
                _activeFilters.remove(key);
              });
              _loadAllStatusesInitial();
            },
            child: Icon(Icons.close, size: 14, color: AppTheme.primaryColor),
          ),
        ],
      ),
    );
  }

  String _getFilterDisplayText(String key, dynamic value) {
    switch (key) {
      case 'status':
        final statusMap = {
          'pending': 'Pending',
          'approved_am': 'Approved AM',
          'approved_scm': 'Approved SCM',
          'approved': 'Approved',
          'rejected': 'Rejected',
        };
        return 'Status: ${statusMap[value] ?? value}';
      case 'start_date':
        return 'Dari: $value';
      case 'end_date':
        return 'Sampai: $value';
      case 'store_id':
        return 'Store: $value';
      case 'expense_id':
        return 'Expense: $value';
      case 'created_by_id':
        return 'User: $value';
      case 'min_total':
        return 'Min: Rp ${_formatNumber(value)}';
      case 'max_total':
        return 'Max: Rp ${_formatNumber(value)}';
      default:
        return '$key: $value';
    }
  }

  String _formatNumber(String value) {
    try {
      final number = int.parse(value);
      return number.toString().replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (Match m) => '${m[1]}.',
      );
    } catch (e) {
      return value;
    }
  }

  Widget _buildRefreshButton() {
    final bool isBusy = _isLoading || _isRefreshing;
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
