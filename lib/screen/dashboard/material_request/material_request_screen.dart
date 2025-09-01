import 'package:flutter/material.dart';
import '../../../widgets/sidebar.dart';
import '../../../widgets/top_nav_bar.dart';
import '../../../config/theme_config.dart';
import 'material_request_utils.dart';
import 'add_material_request_dialog.dart';
import 'material_request_detail_dialog.dart';
import 'widgets/index.dart' as widgets;
import '../../../services/material_request_service.dart';
import '../../../models/material_request.dart';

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

  // Material request data
  List<MaterialRequest> _pendingRequests = [];
  List<MaterialRequest> _approvedRequests = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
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
      final requests = await MaterialRequestService.getMaterialRequests();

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
            return status == 'approved' || status == 'completed';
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
      'id': request.id,
      'docNum': request.requestNumber.isNotEmpty
          ? request.requestNumber
          : 'MR-${request.id.toString().padLeft(3, '0')}',
      'date': request.requestedDate,
      'outlet': request.createdBy?.fullName ?? 'Unknown Outlet',
      'qty': request.details.length.toString(),
      'status': request.status,
      'itemsCount': request.details.length,
      'items': request.details
          .map(
            (detail) => {
              'itemCode': detail.item.itemCode,
              'itemName': detail.item.itemName,
              'qty': detail.quantity.toString(),
              'uom': detail.item.uom,
            },
          )
          .toList(),
    };
  }

  void _showAddDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const AddMaterialRequestDialog(),
    ).then((_) => _loadMaterialRequests());
  }

  void _showDetailDialog(int requestId) {
    // Find the request by ID
    final allRequests = [..._pendingRequests, ..._approvedRequests];
    final request = allRequests.firstWhere(
      (r) => r.id == requestId,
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
          MaterialRequestUtils.buildHeader(_searchController, _showAddDialog),

          // Tabs
          MaterialRequestUtils.buildTabs(
            _tabController,
            pendingCount: _pendingRequests.length,
            approvedCount: _approvedRequests.length,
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
                              _pendingRequests
                                  .map((r) => _convertToMap(r))
                                  .toList(),
                              onDetailPressed: _showDetailDialog,
                            ),

                      // Approved Requests Tab
                      _approvedRequests.isEmpty
                          ? _buildEmptyState('approved')
                          : MaterialRequestUtils.buildRequestTable(
                              _approvedRequests
                                  .map((r) => _convertToMap(r))
                                  .toList(),
                              onDetailPressed: _showDetailDialog,
                            ),
                    ],
                  ),
          ),

          // Pagination
          MaterialRequestUtils.buildPagination(),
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
