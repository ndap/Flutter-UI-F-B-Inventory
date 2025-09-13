import 'package:flutter/material.dart';
import '../../../widgets/components/sidebar.dart';
import '../../../widgets/components/top_navbar.dart';
import '../../../config/theme_config.dart';
import 'stock_opname_form_dialog.dart';
import 'stock_opname_detail.dart';
import 'widgets/index.dart' as widgets;
import '../../../services/generalService/stock_opname_service.dart';
import '../../../models/stock_opname.dart';
import '../../../services/user/auth_service.dart';

class StockOpnameScreen extends StatefulWidget {
  const StockOpnameScreen({super.key});

  @override
  State<StockOpnameScreen> createState() => _StockOpnameScreenState();
}

class _StockOpnameScreenState extends State<StockOpnameScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  List<StockOpname> _pendingRequests = [];
  List<StockOpname> _completedRequests = [];
  bool _isLoading = true;
  String? _errorMessage;

  String _currentUserPosition = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _fetchUserPosition();
    _loadStockOpnames();
  }

  Future<void> _fetchUserPosition() async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) {
        return;
      }

      final userData = await AuthService.getTokenAndUserData();

      if (userData['success'] == true && userData['user'] != null) {
        final user = userData['user']['user'];

        String positionName = '';

        final position = user?['position'] as Map<String, dynamic>?;
        if (position != null) {
          positionName = position['position_name']?.toString() ?? '';
        }

        if (positionName.isEmpty) {
          positionName = user?['position_name']?.toString() ?? '';
        }

        if (positionName.isEmpty) {
          positionName = user?['position']?.toString() ?? '';
        }

        if (mounted) {
          setState(() {
            _currentUserPosition = positionName.toLowerCase();
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _currentUserPosition = '';
        });
      }
    }
  }

  Future<void> _loadStockOpnames() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final stockOpnames = await StockOpnameService.getStockOpnames();

      if (mounted) {
        setState(() {
          _pendingRequests = stockOpnames.where((so) {
            final status = so.status.toLowerCase();
            return status == 'draft' ||
                status == 'pending' ||
                status == 'in_progress';
          }).toList();

          _completedRequests = stockOpnames.where((so) {
            final status = so.status.toLowerCase();
            return status == 'completed' || status == 'rejected';
          }).toList();

          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Failed to load stock opnames: ${e.toString()}';
        });
      }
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
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Row(
          children: [
            const Sidebar(),
            Expanded(
              child: Column(
                children: [
                  TopNavBar(scaffoldKey: _scaffoldKey, showMenuButton: false),
                  Expanded(child: _buildStockOpnameContent()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStockOpnameContent() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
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
          const widgets.StockOpnameTitle(),

          widgets.StockOpnameHeader(
            searchController: _searchController,
            onAddPressed: () => _showAddDialog(),
            onFilterPressed: () {},
          ),

          widgets.StockOpnameTabs(
            tabController: _tabController,
            isMobile: false,
            pendingCount: _pendingRequests.length,
            completedCount: _completedRequests.length,
          ),

          Expanded(
            child: _isLoading
                ? Center(
                    child: CircularProgressIndicator(
                      color: AppTheme.primaryColor,
                    ),
                  )
                : _errorMessage != null
                ? _buildErrorState()
                : TabBarView(
                    controller: _tabController,
                    children: [
                      _pendingRequests.isEmpty
                          ? const widgets.StockOpnameGenericEmptyState(
                              message: 'No pending requests',
                            )
                          : widgets.StockOpnameTable(
                              stockOpnames: _pendingRequests,
                              isMobile: false,
                              isTablet: false,
                              onDetailPressed: _showDetailDialog,
                            ),

                      _completedRequests.isEmpty
                          ? const widgets.StockOpnameGenericEmptyState(
                              message: 'No completed requests',
                            )
                          : widgets.StockOpnameTable(
                              stockOpnames: _completedRequests,
                              isMobile: false,
                              isTablet: false,
                              onDetailPressed: _showDetailDialog,
                            ),
                    ],
                  ),
          ),

          const widgets.StockOpnamePagination(),
        ],
      ),
    );
  }

  void _showDetailDialog(int opnameId) {
    final allStockOpnames = [..._pendingRequests, ..._completedRequests];
    final stockOpname = allStockOpnames.firstWhere(
      (so) => so.id == opnameId,
      orElse: () => throw Exception('Stock opname not found'),
    );

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StockOpnameDetailDialog(opnameId: opnameId),
    ).then((_) => _loadStockOpnames());
  }

  void _showAddDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const StockOpnameFormDialog(),
    ).then((saved) {
      if (saved == true) _loadStockOpnames();
    });
  }

  void _retryLoad() {
    _loadStockOpnames();
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          Text(
            _errorMessage!,
            style: const TextStyle(fontSize: 16, color: Colors.red),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _retryLoad,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
            ),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
