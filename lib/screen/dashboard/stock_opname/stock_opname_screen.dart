import 'package:flutter/material.dart';
import '../../../widgets/sidebar.dart';
import '../../../widgets/top_nav_bar.dart';
import '../../../config/theme_config.dart';
import 'add_stock_opname_dialog.dart';
import 'stock_opname_utils.dart';
import 'stock_opname_detail.dart';
import 'widgets/index.dart' as widgets;
import '../../../services/stock_opname_service.dart';
import '../../../models/stock_opname.dart';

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

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadStockOpnames();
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

  Map<String, dynamic> _convertToMap(StockOpname stockOpname) {
    // Convert StockOpname to Map<String, dynamic> for widget compatibility
    return {
      'docNum': stockOpname.opnameNumber,
      'date': stockOpname.opnameDate,
      'outlet': stockOpname.outletName,
      'qty': stockOpname.totalItems,
      'status': stockOpname.status,
      'totalVariance': stockOpname.totalVariance,
      'totalVarianceAmount': stockOpname.totalVarianceAmount,
      'notes': stockOpname.notes,
      'createdBy': stockOpname.createdBy,
      'approvedBy': stockOpname.approvedBy,
      'items': stockOpname.items
          .map(
            (item) => {
              'itemCode': item.itemCode,
              'itemName': item.itemName,
              'systemQty': item.systemQty,
              'actualQty': item.actualQty,
              'varianceQty': item.varianceQty,
              'unitPrice': item.unitPrice,
              'varianceAmount': item.varianceAmount,
              'unit': item.unit,
              'notes': item.notes,
            },
          )
          .toList(),
    };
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
                              stockOpnames: _pendingRequests
                                  .map((so) => _convertToMap(so))
                                  .toList(),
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
                              stockOpnames: _completedRequests
                                  .map((so) => _convertToMap(so))
                                  .toList(),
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
      builder: (context) => const AddStockOpnameDialog(),
    ).then((_) => _loadStockOpnames());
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
