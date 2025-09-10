import 'package:flutter/material.dart';
import '../../../widgets/sidebar.dart';
import '../../../widgets/top_nav_bar.dart';
import '../../../config/theme_config.dart';
import 'stock_opname_form_dialog.dart';
import 'stock_opname_detail.dart';
import 'widgets/index.dart' as widgets;
import '../../../services/stock_opname_service.dart';
import '../../../models/stock_opname.dart';
import '../../../services/authService/auth_service.dart';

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

  // Stock opname data
  List<StockOpname> _pendingRequests = [];
  List<StockOpname> _completedRequests = [];
  bool _isLoading = true;
  String? _errorMessage;

  // User permissions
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

  Future<void> _loadStockOpnames() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final stockOpnames = await StockOpnameService.getStockOpnames();

      if (mounted) {
        setState(() {
          // Filter stock opnames berdasarkan status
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

  // catatan: util konversi ke Map tidak diperlukan lagi setelah tabel gunakan model langsung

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
          // Title
          const widgets.StockOpnameTitle(),

          // Header with Search and Actions
          widgets.StockOpnameHeader(
            searchController: _searchController,
            onAddPressed: () => _showAddDialog(),
            onFilterPressed: () {
              // TODO: Implement filter functionality
            },
          ),

          // Tabs
          widgets.StockOpnameTabs(
            tabController: _tabController,
            isMobile: false,
            pendingCount: _pendingRequests.length,
            completedCount: _completedRequests.length,
          ),

          // Tab Content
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
                      // Pending Requests Tab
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

                      // Completed Requests Tab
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

          // Pagination
          const widgets.StockOpnamePagination(),
        ],
      ),
    );
  }

  void _showDetailDialog(int opnameId) {
    // Find the stock opname by ID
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
