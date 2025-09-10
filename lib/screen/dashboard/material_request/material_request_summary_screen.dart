import 'package:flutter/material.dart';
import '../../../widgets/sidebar.dart';
import '../../../widgets/top_nav_bar.dart';
import '../../../config/theme_config.dart';
import '../../../services/material_request_summary_service.dart';
import '../../../models/material_request_summary.dart';
import '../../../services/authService/auth_service.dart';
import '../../../utils/table_utils.dart';
import 'material_request_summary_utils.dart';
import 'material_request_summary_detail_dialog.dart';
import 'material_request_summary_create_dialog.dart';
import 'widgets/material_request_summary_widgets.dart';
import 'widgets/material_request_summary_filter_dialog.dart';

class MaterialRequestSummaryScreen extends StatefulWidget {
  const MaterialRequestSummaryScreen({super.key});

  @override
  State<MaterialRequestSummaryScreen> createState() =>
      _MaterialRequestSummaryScreenState();
}

class _MaterialRequestSummaryScreenState
    extends State<MaterialRequestSummaryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Advanced filtering
  String? _selectedStatus;
  DateTime? _startDate;
  DateTime? _endDate;
  String _sortBy = 'created_at';
  String _sortOrder = 'desc';

  // Material request summary data
  List<MaterialRequestSummary> _pendingSummaries = [];
  List<MaterialRequestSummary> _approvedSummaries = [];
  List<MaterialRequestSummary> _rejectedSummaries = [];
  bool _isLoading = true;
  bool _isRefreshing = false;
  String? _errorMessage;

  // User permissions
  String _currentUserPosition = '';
  bool _canApproveSummary = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _searchController.addListener(_onSearchChanged);
    _fetchUserPosition();
    _loadMaterialRequestSummaries();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    // Debounce search to avoid too many API calls
    Future.delayed(const Duration(milliseconds: 500), () {
      if (_searchController.text.trim().isNotEmpty ||
          _searchController.text.trim().isEmpty) {
        _loadMaterialRequestSummaries();
      }
    });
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
            _canApproveSummary = _checkCanApproveSummary(_currentUserPosition);
          });
          print('DEBUG: Set _currentUserPosition to: "$_currentUserPosition"');
          print('DEBUG: Can approve summary: $_canApproveSummary');
        }
      }
    } catch (e) {
      print('DEBUG: Error fetching user position: $e');
      // If error, default to no permission
      if (mounted) {
        setState(() {
          _currentUserPosition = '';
          _canApproveSummary = false;
        });
      }
    }
  }

  bool _checkCanApproveSummary(String position) {
    // Based on backend permission: approved_proc_material_request_summarize
    switch (position.toLowerCase()) {
      case 'procurement':
      case 'supply chain management':
      case 'it head office':
        return true;
      default:
        return false;
    }
  }

  Future<void> _loadMaterialRequestSummaries() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final token = await AuthService.getValidToken();
      if (token == null) {
        throw Exception('Token tidak ditemukan atau tidak valid');
      }

      final service = MaterialRequestSummaryService(token);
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
      final summaries = resp.data;

      // Debug: Print all statuses from backend
      print('DEBUG: All summary statuses:');
      for (var summary in summaries) {
        print(
          '  - ID: ${summary.materialRequestSumId}, Status: "${summary.status}"',
        );
        print(
          '    Created By: ${summary.createdBy?.fullName ?? "NULL"} (${summary.createdBy?.employeeId ?? "NO_ID"})',
        );
        print(
          '    Approved By: ${summary.approvedProcBy?.fullName ?? "NULL"} (${summary.approvedProcBy?.employeeId ?? "NO_ID"})',
        );
        print(
          '    Rejected By: ${summary.rejectedProcBy?.fullName ?? "NULL"} (${summary.rejectedProcBy?.employeeId ?? "NO_ID"})',
        );
      }

      if (mounted) {
        setState(() {
          // Filter summaries berdasarkan status
          _pendingSummaries = summaries.where((s) {
            final status = s.status.toLowerCase();
            return status == 'pending';
          }).toList();

          _approvedSummaries = summaries.where((s) {
            final status = s.status.toLowerCase();
            return status == 'approved proc';
          }).toList();

          _rejectedSummaries = summaries.where((s) {
            final status = s.status.toLowerCase();
            return status == 'rejected';
          }).toList();

          // Debug: Print filtered results
          print('DEBUG: Filtered results:');
          print('  - Pending: ${_pendingSummaries.length}');
          print('  - Approved: ${_approvedSummaries.length}');
          print('  - Rejected: ${_rejectedSummaries.length}');

          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage =
              'Failed to load material request summaries: ${e.toString()}';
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

      final service = MaterialRequestSummaryService(token);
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
      final summaries = resp.data;

      if (mounted) {
        setState(() {
          // Filter summaries berdasarkan status
          _pendingSummaries = summaries.where((s) {
            final status = s.status.toLowerCase();
            return status == 'pending';
          }).toList();

          _approvedSummaries = summaries.where((s) {
            final status = s.status.toLowerCase();
            return status == 'approved proc';
          }).toList();

          _rejectedSummaries = summaries.where((s) {
            final status = s.status.toLowerCase();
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
              'Failed to refresh material request summaries: ${e.toString()}';
        });
      }
    }
  }

  Map<String, dynamic> _convertToMap(MaterialRequestSummary summary) {
    // Convert MaterialRequestSummary to Map<String, dynamic> for widget compatibility
    return {
      'id': summary.materialRequestSumId,
      'docNum': summary.materialRequestSumId,
      'date': TableUtils.formatDate(summary.createdAt?.toIso8601String()),
      'createdBy': summary.createdBy != null
          ? {
              'fullName': summary.createdBy!.fullName,
              'full_name': summary.createdBy!.fullName,
              'employee_id': summary.createdBy!.employeeId,
              'email': summary.createdBy!.email,
            }
          : null,
      'status': summary.status,
      'totalRequests': summary.totalMaterialRequests,
      'approvedBy': summary.approvedProcBy != null
          ? {
              'fullName': summary.approvedProcBy!.fullName,
              'full_name': summary.approvedProcBy!.fullName,
              'employee_id': summary.approvedProcBy!.employeeId,
              'email': summary.approvedProcBy!.email,
            }
          : null,
      'approvedAt': TableUtils.formatDate(
        summary.approvedProcAt?.toIso8601String(),
      ),
      'rejectedBy': summary.rejectedProcBy != null
          ? {
              'fullName': summary.rejectedProcBy!.fullName,
              'full_name': summary.rejectedProcBy!.fullName,
              'employee_id': summary.rejectedProcBy!.employeeId,
              'email': summary.rejectedProcBy!.email,
            }
          : null,
      'rejectedAt': TableUtils.formatDate(
        summary.rejectedProcAt?.toIso8601String(),
      ),
      'rejectedRemarks': summary.rejectedRemarks,
      'materialRequests': summary.materialRequestSumTrans
          .map(
            (trans) => {
              'material_request_id': trans.materialRequestId,
              'materialRequest': trans.materialRequest != null
                  ? {
                      'material_request_id':
                          trans.materialRequest!.materialRequestId,
                      'requested_date': trans.materialRequest!.requestedDate
                          ?.toIso8601String(),
                      'requestedDate': trans.materialRequest!.requestedDate
                          ?.toIso8601String(),
                      'due_date': trans.materialRequest!.dueDate
                          ?.toIso8601String(),
                      'reason': trans.materialRequest!.reason,
                      'status': trans.materialRequest!.status,
                      'details': trans.materialRequest!.details
                          .map(
                            (detail) => {
                              'item': detail.item.toJson(),
                              'quantity': detail.quantity,
                            },
                          )
                          .toList(),
                      'createdBy': trans.materialRequest!.createdBy != null
                          ? {
                              'fullName':
                                  trans.materialRequest!.createdBy!.fullName,
                              'full_name':
                                  trans.materialRequest!.createdBy!.fullName,
                              'employee_id':
                                  trans.materialRequest!.createdBy!.employeeId,
                              'email': trans.materialRequest!.createdBy!.email,
                            }
                          : null,
                      'created_at': trans.materialRequest!.createdAt
                          ?.toIso8601String(),
                      'updated_at': trans.materialRequest!.updatedAt
                          ?.toIso8601String(),
                    }
                  : null,
            },
          )
          .toList(),
    };
  }

  void _showCreateDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const MaterialRequestSummaryCreateDialog(),
    ).then((_) => _loadMaterialRequestSummaries());
  }

  void _showDetailDialog(String summaryId) {
    // Find the summary by ID
    final allSummaries = [
      ..._pendingSummaries,
      ..._approvedSummaries,
      ..._rejectedSummaries,
    ];
    final summary = allSummaries.firstWhere(
      (s) => s.materialRequestSumId == summaryId,
      orElse: () => throw Exception('Summary not found'),
    );

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => MaterialRequestSummaryDetailDialog(
        summary: _convertToMap(summary),
        canApprove: _canApproveSummary,
        canReject: _canApproveSummary,
      ),
    ).then((_) => _loadMaterialRequestSummaries());
  }

  void _retryLoad() {
    _loadMaterialRequestSummaries();
  }

  void _showFilterDialog() async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => MaterialRequestSummaryFilterDialog(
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
      _loadMaterialRequestSummaries();
    }
  }

  void _showSummarizeDialog() {
    // Get all material request summaries for summary
    final allSummaries = [
      ..._pendingSummaries,
      ..._approvedSummaries,
      ..._rejectedSummaries,
    ];

    // Calculate summary statistics
    final totalSummaries = allSummaries.length;
    final pendingCount = _pendingSummaries.length;
    final approvedCount = _approvedSummaries.length;
    final rejectedCount = _rejectedSummaries.length;

    // Calculate total material requests in summaries
    final totalMaterialRequests = allSummaries.fold<int>(
      0,
      (sum, summary) => sum + summary.totalMaterialRequests,
    );

    // Get unique creators
    final creators = allSummaries
        .map((summary) => summary.createdBy?.fullName ?? 'Unknown')
        .toSet()
        .length;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Material Request Summary Statistics'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSummaryRow('Total Summaries', totalSummaries.toString()),
            _buildSummaryRow('Pending', pendingCount.toString()),
            _buildSummaryRow('Approved', approvedCount.toString()),
            _buildSummaryRow('Rejected', rejectedCount.toString()),
            const Divider(),
            _buildSummaryRow(
              'Total Material Requests',
              totalMaterialRequests.toString(),
            ),
            _buildSummaryRow('Unique Creators', creators.toString()),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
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
                Expanded(child: _buildMaterialRequestSummaryContent()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMaterialRequestSummaryContent() {
    return Container(
      width: double.infinity,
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
          Padding(
            padding: const EdgeInsets.all(24),
            child: MaterialRequestSummaryUtils.buildTitle(),
          ),

          // Header with Search and Actions
          MaterialRequestSummaryUtils.buildHeader(
            _searchController,
            _showCreateDialog,
            _showFilterDialog,
            _refreshData,
            _showSummarizeDialog,
            _isRefreshing,
          ),

          // Tabs
          MaterialRequestSummaryUtils.buildTabs(
            _tabController,
            pendingCount: _pendingSummaries.length,
            approvedCount: _approvedSummaries.length,
            rejectedCount: _rejectedSummaries.length,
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
                      // Pending Summaries Tab
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: _pendingSummaries.isEmpty
                            ? _buildEmptyState('pending')
                            : MaterialRequestSummaryUtils.buildSummaryTable(
                                _pendingSummaries,
                                onDetailPressed: _showDetailDialog,
                              ),
                      ),

                      // Approved Summaries Tab
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: _approvedSummaries.isEmpty
                            ? _buildEmptyState('approved')
                            : MaterialRequestSummaryUtils.buildSummaryTable(
                                _approvedSummaries,
                                onDetailPressed: _showDetailDialog,
                              ),
                      ),

                      // Rejected Summaries Tab
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: _rejectedSummaries.isEmpty
                            ? _buildEmptyState('rejected')
                            : MaterialRequestSummaryUtils.buildSummaryTable(
                                _rejectedSummaries,
                                onDetailPressed: _showDetailDialog,
                              ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String type) {
    return MaterialRequestSummaryEmptyState(
      message: 'No $type material request summaries',
      onActionPressed: _showCreateDialog,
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
