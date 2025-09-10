import 'package:flutter/material.dart';
import '../../../widgets/sidebar.dart';
import '../../../widgets/top_nav_bar.dart';
import '../../../config/theme_config.dart';
import 'material_request_utils.dart';
import 'material_request_form_dialog.dart';
import 'material_request_detail_dialog.dart';
import 'material_request_summary_screen.dart';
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
  bool _isRefreshing = false;
  String? _errorMessage;
  List<MaterialRequest> _rejectedRequests = [];

  // User permissions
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
      // Always get all data without status filter for tab display
      final resp = await service.getList(
        search: _searchController.text.trim().isNotEmpty
            ? _searchController.text.trim()
            : null,
        startDate: _startDate?.toIso8601String().split('T')[0],
        endDate: _endDate?.toIso8601String().split('T')[0],
        status: null, // Remove status filter to get all data
        sortBy: _sortBy,
        sortOrder: _sortOrder,
        perPage: 100,
      );
      final requests = resp.data;

      // Debug: Print all statuses from backend
      print('DEBUG: All requests statuses:');
      for (var request in requests) {
        print(
          '  - ID: ${request.materialRequestId}, Status: "${request.status}"',
        );
      }

      if (mounted) {
        setState(() {
          // Filter requests berdasarkan status - hanya 3 status: Pending, Approved, Rejected
          _pendingRequests = requests.where((r) {
            final status = r.status.toLowerCase();
            return status == 'pending';
          }).toList();

          _approvedRequests = requests.where((r) {
            final status = r.status.toLowerCase();
            return status == 'approved area manager';
          }).toList();

          _rejectedRequests = requests.where((r) {
            final status = r.status.toLowerCase();
            return status == 'rejected';
          }).toList();

          // Debug: Print filtered results
          print('DEBUG: Filtered results:');
          print('  - Pending: ${_pendingRequests.length}');
          print('  - Approved: ${_approvedRequests.length}');
          print('  - Rejected: ${_rejectedRequests.length}');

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

  Future<void> _refreshData() async {
    setState(() {
      _isRefreshing = true;
      _errorMessage = null;
    });

    try {
      final token = await AuthService.getValidToken();
      if (token == null) {
        throw Exception('Token tidak ditemukan atau tidak valid');
      }

      final service = MaterialRequestService(token);
      // Always get all data without status filter for tab display
      final resp = await service.getList(
        search: _searchController.text.trim().isNotEmpty
            ? _searchController.text.trim()
            : null,
        startDate: _startDate?.toIso8601String().split('T')[0],
        endDate: _endDate?.toIso8601String().split('T')[0],
        status: null, // Remove status filter to get all data
        sortBy: _sortBy,
        sortOrder: _sortOrder,
        perPage: 100,
      );
      final requests = resp.data;

      if (mounted) {
        setState(() {
          // Filter requests berdasarkan status - hanya 3 status: Pending, Approved, Rejected
          _pendingRequests = requests.where((r) {
            final status = r.status.toLowerCase();
            return status == 'pending';
          }).toList();

          _approvedRequests = requests.where((r) {
            final status = r.status.toLowerCase();
            return status == 'approved area manager';
          }).toList();

          _rejectedRequests = requests.where((r) {
            final status = r.status.toLowerCase();
            return status == 'rejected';
          }).toList();

          _isRefreshing = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isRefreshing = false;
          _errorMessage =
              'Failed to refresh material requests: ${e.toString()}';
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
    // Get all material requests for summary
    final allRequests = [
      ..._pendingRequests,
      ..._approvedRequests,
      ..._rejectedRequests,
    ];

    // Calculate summary statistics
    final totalRequests = allRequests.length;
    final pendingCount = _pendingRequests.length;
    final approvedCount = _approvedRequests.length;
    final rejectedCount = _rejectedRequests.length;

    // Calculate total items requested
    final totalItems = allRequests.fold<int>(
      0,
      (sum, request) => sum + request.details.length,
    );

    // Get unique outlets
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
              // Header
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
              // Content
              Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    // Statistics Cards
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
                    // Action Buttons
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

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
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
            _refreshData,
            _showSummarizeDialog,
            _isRefreshing,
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
