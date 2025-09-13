import 'package:flutter/material.dart';
import '../../../widgets/components/sidebar.dart';
import '../../../widgets/components/top_navbar.dart';
import '../../../config/theme_config.dart';
import 'material_request_utils.dart';
import 'material_request_form_dialog.dart';
import 'material_request_detail_dialog.dart';
import 'material_request_summary_screen.dart';
import 'user_position_utils.dart';
import 'error_utils.dart';
import 'widgets/index.dart' as widgets;
import '../../../services/generalService/material_request_service.dart';
import '../../../models/material_request.dart';
import '../../../services/user/auth_service.dart';
import '../../../utils/table_utils.dart';

class MaterialRequestScreen extends StatefulWidget {
  const MaterialRequestScreen({super.key});

  @override
  State<MaterialRequestScreen> createState() => _MaterialRequestScreenState();
}

class _MaterialRequestScreenState extends State<MaterialRequestScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _topSearchController = TextEditingController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  String? _selectedStatus;
  DateTime? _startDate;
  DateTime? _endDate;
  String _sortBy = 'created_at';
  String _sortOrder = 'desc';

  List<MaterialRequest> _pendingRequests = [];
  List<MaterialRequest> _approvedRequests = [];
  bool _isLoading = true;
  bool _isRefreshing = false;
  String? _errorMessage;
  List<MaterialRequest> _rejectedRequests = [];

  String _currentUserPosition = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _fetchUserPosition();
    _loadMaterialRequests();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    _topSearchController.dispose();
    super.dispose();
  }

  Future<void> _fetchUserPosition() async {
    final result = await UserPositionUtils.fetchUserPosition();
    if (mounted) {
      setState(() {
        _currentUserPosition = result['positionName'].toLowerCase();
      });
    }
  }

  Future<void> _loadMaterialRequests({bool isRefresh = false}) async {
    setState(() {
      if (isRefresh) {
        _isRefreshing = true;
      } else {
        _isLoading = true;
      }
      _errorMessage = null;
    });

    try {
      final token = await AuthService.getValidToken();
      if (token == null) {
        throw Exception('Token tidak ditemukan atau tidak valid');
      }

      final service = MaterialRequestService(token);
      final resp = await service.getList(
        search: _searchController.text.trim().isNotEmpty
            ? _searchController.text.trim()
            : null,
        startDate: _startDate?.toIso8601String().split('T')[0],
        endDate: _endDate?.toIso8601String().split('T')[0],
        status: null,
        sortBy: _sortBy,
        sortOrder: _sortOrder,
        perPage: 100,
      );
      final requests = resp.data;

      if (mounted) {
        setState(() {
          _pendingRequests = requests
              .where((r) => r.status.toLowerCase() == 'pending')
              .toList();
          _approvedRequests = requests
              .where((r) => r.status.toLowerCase() == 'approved area manager')
              .toList();
          _rejectedRequests = requests
              .where((r) => r.status.toLowerCase() == 'rejected')
              .toList();
          _isLoading = false;
          _isRefreshing = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isRefreshing = false;
          _errorMessage = isRefresh
              ? 'Failed to refresh material requests: ${e.toString()}'
              : 'Failed to load material requests: ${e.toString()}';
        });
      }
    }
  }

  Future<void> _refreshData() async {
    await _loadMaterialRequests(isRefresh: true);
  }

  Map<String, dynamic> _convertToMap(MaterialRequest request) {
    return {
      'id': request.materialRequestId,
      'docNum': request.materialRequestId,
      'date': TableUtils.formatDate(request.requestedDate?.toIso8601String()),
      'dueDate': TableUtils.formatDate(request.dueDate?.toIso8601String()),
      'outlet':
          request.createdBy?.storeLocation?['store_name'] ??
          request.createdBy?.area?['area_name'] ??
          request.createdBy?.fullName ??
          'Unknown Outlet',
      'qty': request.details.length.toString(),
      'status': request.status,
      'itemsCount': request.details.length,
      'items': request.details
          .map(
            (detail) => {
              'itemCode': detail.item.itemId,
              'itemName': detail.item.itemName,
              'qty': detail.quantity.toString(),
              'uom': detail.item.uomName ?? '',
            },
          )
          .toList(),
      'createdBy': request.createdBy?.fullName,
      'createdByUser': request.createdBy != null
          ? {
              'fullName': request.createdBy!.fullName,
              'full_name': request.createdBy!.fullName,
              'employee_id': request.createdBy!.employeeId,
              'email': request.createdBy!.email,
              'storeLocation': request.createdBy!.storeLocation,
              'area': request.createdBy!.area,
              'position': request.createdBy!.position,
            }
          : null,
      'storeLocation': request.createdBy?.storeLocation,
      'area': request.createdBy?.area,
      'createdAt': TableUtils.formatDate(request.createdAt?.toIso8601String()),
      'approvedBy': request.approvedAreaManagerBy?.fullName,
      'approvedAt': TableUtils.formatDate(
        request.approvedAmAt?.toIso8601String(),
      ),
    };
  }

  void _showAddDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const MaterialRequestFormDialog(),
    ).then((_) => _loadMaterialRequests());
  }

  void _showDetailDialog(String requestId) {
    final allRequests = [
      ..._pendingRequests,
      ..._approvedRequests,
      ..._rejectedRequests,
    ];
    final request = allRequests.firstWhere(
      (r) => r.materialRequestId == requestId,
      orElse: () => throw Exception('Request not found'),
    );

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) =>
          MaterialRequestDetailDialog(request: _convertToMap(request)),
    ).then((_) => _loadMaterialRequests());
  }

  void _retryLoad() {
    _loadMaterialRequests();
  }

  void _showFilterDialog() async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => widgets.MaterialRequestFilterDialog(
        selectedStatus: _selectedStatus,
        startDate: _startDate,
        endDate: _endDate,
        sortBy: _sortBy,
        sortOrder: _sortOrder,
      ),
    );

    if (result != null) {
      setState(() {
        _selectedStatus = result['status'];
        _startDate = result['startDate'];
        _endDate = result['endDate'];
        _sortBy = result['sortBy'];
        _sortOrder = result['sortOrder'];
      });
      _loadMaterialRequests();
    }
  }

  void _showSummarizeDialog() {
    final allRequests = [
      ..._pendingRequests,
      ..._approvedRequests,
      ..._rejectedRequests,
    ];

    final totalRequests = allRequests.length;
    final pendingCount = _pendingRequests.length;
    final approvedCount = _approvedRequests.length;
    final rejectedCount = _rejectedRequests.length;
    final totalItems = allRequests.fold<int>(
      0,
      (sum, request) => sum + request.details.length,
    );
    final outlets = allRequests
        .map(
          (request) =>
              request.createdBy?.storeLocation?['store_name'] ??
              request.createdBy?.area?['area_name'] ??
              request.createdBy?.fullName ??
              'Unknown',
        )
        .toSet()
        .length;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          width: 600,
          margin: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(32),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                  border: Border(
                    bottom: BorderSide(color: Color(0xFFE2E8F0), width: 1),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.analytics_outlined,
                        color: AppTheme.primaryColor,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Material Request Summary',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Ringkasan permintaan material',
                            style: TextStyle(
                              fontSize: 16,
                              color: Color(0xFF64748B),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(
                        Icons.close_rounded,
                        color: Color(0xFF64748B),
                        size: 24,
                      ),
                      style: IconButton.styleFrom(
                        backgroundColor: const Color(0xFFF1F5F9),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            'Total Requests',
                            totalRequests.toString(),
                            Icons.inventory_2_outlined,
                            const Color(0xFF3B82F6),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildStatCard(
                            'Total Items',
                            totalItems.toString(),
                            Icons.shopping_cart_outlined,
                            const Color(0xFF10B981),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            'Pending',
                            pendingCount.toString(),
                            Icons.pending_outlined,
                            const Color(0xFFF59E0B),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildStatCard(
                            'Approved',
                            approvedCount.toString(),
                            Icons.check_circle_outline,
                            const Color(0xFF10B981),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            'Rejected',
                            rejectedCount.toString(),
                            Icons.cancel_outlined,
                            const Color(0xFFEF4444),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildStatCard(
                            'Unique Outlets',
                            outlets.toString(),
                            Icons.store_outlined,
                            const Color(0xFF8B5CF6),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.of(context).pop(),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              side: const BorderSide(color: Color(0xFFE2E8F0)),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'Tutup',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.of(context).pop();
                              _navigateToSummaryScreen();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primaryColor,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 0,
                            ),
                            child: const Text(
                              'Lihat Summary',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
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
    );
  }

  void _navigateToSummaryScreen() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const MaterialRequestSummaryScreen(),
      ),
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const Spacer(),
              Text(
                value,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFFF8FAFC),
      body: Row(
        children: [
          const Sidebar(),

          Expanded(
            child: Column(
              children: [
                TopNavBar(scaffoldKey: _scaffoldKey, showMenuButton: false),
                Expanded(child: _buildMaterialRequestContent()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMaterialRequestContent() {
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
          MaterialRequestUtils.buildTitle(),

          MaterialRequestUtils.buildHeader(
            _searchController,
            _showAddDialog,
            _showFilterDialog,
            _refreshData,
            _showSummarizeDialog,
            _isRefreshing,
          ),

          MaterialRequestUtils.buildTabs(
            _tabController,
            pendingCount: _pendingRequests.length,
            approvedCount: _approvedRequests.length,
            rejectedCount: _rejectedRequests.length,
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
                          ? _buildEmptyState('pending')
                          : MaterialRequestUtils.buildRequestTable(
                              _pendingRequests,
                              onDetailPressed: _showDetailDialog,
                            ),

                      _approvedRequests.isEmpty
                          ? _buildEmptyState('approved')
                          : MaterialRequestUtils.buildRequestTable(
                              _approvedRequests,
                              onDetailPressed: _showDetailDialog,
                            ),

                      _rejectedRequests.isEmpty
                          ? _buildEmptyState('rejected')
                          : MaterialRequestUtils.buildRequestTable(
                              _rejectedRequests,
                              onDetailPressed: _showDetailDialog,
                            ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String type) {
    return ErrorUtils.buildEmptyState(
      message: 'No $type material requests',
      subtitle: 'Create a new material request to get started',
      icon: Icons.inventory_2_outlined,
      onActionPressed: _showAddDialog,
      actionText: 'Add Request',
    );
  }

  Widget _buildErrorState() {
    return ErrorUtils.buildErrorState(
      message: _errorMessage!,
      onRetry: _retryLoad,
    );
  }
}
