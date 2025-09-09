import 'package:flutter/material.dart';
import '../../../widgets/sidebar.dart';
import '../../../widgets/top_nav_bar.dart';
import '../../../config/theme_config.dart';
import 'material_request_utils.dart';
import 'material_request_form_dialog.dart';
import 'material_request_detail_dialog.dart';
import 'widgets/index.dart' as widgets;
import '../../../services/material_request_service.dart';
import '../../../models/material_request.dart';
import '../../../services/authService/auth_service.dart';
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

  // Advanced filtering
  String? _selectedStatus;
  DateTime? _startDate;
  DateTime? _endDate;
  String _sortBy = 'created_at';
  String _sortOrder = 'desc';

  // Material request data
  List<MaterialRequest> _pendingRequests = [];
  List<MaterialRequest> _approvedRequests = [];
  bool _isLoading = true;
  String? _errorMessage;
  List<MaterialRequest> _rejectedRequests = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadMaterialRequests();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    _topSearchController.dispose();
    super.dispose();
  }

  Future<void> _loadMaterialRequests() async {
    setState(() {
      _isLoading = true;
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
        status: _selectedStatus,
        sortBy: _sortBy,
        sortOrder: _sortOrder,
        perPage: 100,
      );
      final requests = resp.data;

      if (mounted) {
        setState(() {
          // Filter requests berdasarkan status
          _pendingRequests = requests.where((r) {
            final status = r.status.toLowerCase();
            return status == 'pending' ||
                status == 'draft' ||
                status == 'in progress';
          }).toList();

          _approvedRequests = requests.where((r) {
            final status = r.status.toLowerCase();
            return status == 'approved' ||
                status == 'completed' ||
                status == 'approved area manager';
          }).toList();

          _rejectedRequests = requests.where((r) {
            final status = r.status.toLowerCase();
            return status == 'rejected';
          }).toList();

          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Failed to load material requests: ${e.toString()}';
        });
      }
    }
  }

  Map<String, dynamic> _convertToMap(MaterialRequest request) {
    // Convert MaterialRequest to Map<String, dynamic> for widget compatibility
    return {
      'id': request.materialRequestId,
      'docNum': request.materialRequestId,
      'date': TableUtils.formatDate(request.requestedDate?.toIso8601String()),
      'dueDate': TableUtils.formatDate(request.dueDate?.toIso8601String()),
      'outlet': request.createdBy?.fullName ?? 'Unknown Outlet',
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
    // Find the request by ID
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

  void _showEditDialog(String requestId) {
    // Find the request by ID
    final allRequests = [
      ..._pendingRequests,
      ..._approvedRequests,
      ..._rejectedRequests,
    ];
    final request = allRequests.firstWhere(
      (r) => r.materialRequestId == requestId,
      orElse: () => throw Exception('Request not found'),
    );

    // Only allow edit if status is pending
    if (request.status.toLowerCase() != 'pending') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Hanya material request dengan status pending yang dapat diedit',
          ),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) =>
          MaterialRequestFormDialog(materialRequest: _convertToMap(request)),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFFF8FAFC),
      body: Row(
        children: [
          // Sidebar
          const Sidebar(),

          // Main content
          Expanded(
            child: Column(
              children: [
                // Top navigation bar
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
          // Title
          MaterialRequestUtils.buildTitle(),

          // Header with Search and Actions
          MaterialRequestUtils.buildHeader(
            _searchController,
            _showAddDialog,
            _showFilterDialog,
          ),

          // Tabs
          MaterialRequestUtils.buildTabs(
            _tabController,
            pendingCount: _pendingRequests.length,
            approvedCount: _approvedRequests.length,
            rejectedCount: _rejectedRequests.length,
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
                          ? _buildEmptyState('pending')
                          : MaterialRequestUtils.buildRequestTable(
                              _pendingRequests,
                              onDetailPressed: _showDetailDialog,
                              onEditPressed: _showEditDialog,
                            ),

                      // Approved Requests Tab
                      _approvedRequests.isEmpty
                          ? _buildEmptyState('approved')
                          : MaterialRequestUtils.buildRequestTable(
                              _approvedRequests,
                              onDetailPressed: _showDetailDialog,
                            ),

                      // Rejected Requests Tab
                      _rejectedRequests.isEmpty
                          ? _buildEmptyState('rejected')
                          : MaterialRequestUtils.buildRequestTable(
                              _rejectedRequests,
                              onDetailPressed: _showDetailDialog,
                            ),
                    ],
                  ),
          ),

          // Pagination removed
        ],
      ),
    );
  }

  Widget _buildEmptyState(String type) {
    return widgets.MaterialRequestEmptyState(
      message: 'No $type material requests',
      onActionPressed: _showAddDialog,
      isMobile: false,
    );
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
