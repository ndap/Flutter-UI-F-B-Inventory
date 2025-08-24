import 'package:flutter/material.dart';
import '../../../widgets/sidebar.dart';
import '../../../widgets/mobile_drawer.dart';
import '../../../widgets/top_nav_bar.dart';
import '../../../utils/responsive.dart';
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
              'qty': detail.quantity,
              'uom': detail.item.uom ?? 'PCS',
              'notes': '', // ItemInfo doesn't have description field
            },
          )
          .toList(),
      'notes': request.reason ?? '',
      'createdBy': request.createdBy?.fullName ?? 'Unknown User',
      'createdAt': request.createdAt,
      'approvedBy': request.approvedAreaManagerBy?.fullName,
      'approvedAt': request.approvedAt,
    };
  }

  void _showAddDialog() {
    showDialog(
      context: context,
      builder: (context) => const AddMaterialRequestDialog(),
      barrierDismissible: false,
    ).then((_) => _loadMaterialRequests());
  }

  void _showDetailDialog(int id) {
    // Find the request by ID
    final allRequests = [..._pendingRequests, ..._approvedRequests];
    final request = allRequests.firstWhere(
      (r) => r.id == id,
      orElse: () => throw Exception('Request not found'),
    );

    showDialog(
      context: context,
      builder: (context) =>
          MaterialRequestDetailDialog(request: _convertToMap(request)),
    );
  }

  void _retryLoad() {
    _loadMaterialRequests();
  }

  @override
  Widget build(BuildContext context) {
    final bool isMobile = Responsive.isMobile(context);
    final bool isTablet = Responsive.isTablet(context);

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: isMobile ? const Color(0xFFF8FAFC) : Colors.white,
      drawer: isMobile || isTablet ? const MobileDrawer() : null,
      floatingActionButton: isMobile ? _buildFloatingActionButton() : null,
      body: Responsive(
        mobile: _buildMobileLayout(),
        tablet: _buildTabletLayout(),
        desktop: _buildDesktopLayout(),
      ),
    );
  }

  Widget _buildMobileLayout() {
    return SafeArea(
      child: Column(
        children: [
          TopNavBar(
            isMobile: true,
            scaffoldKey: _scaffoldKey,
            showMenuButton: true,
          ),
          Expanded(child: _buildMobileContentWithHeader()),
        ],
      ),
    );
  }

  Widget _buildTabletLayout() {
    return SafeArea(
      child: Column(
        children: [
          TopNavBar(
            isMobile: false,
            scaffoldKey: _scaffoldKey,
            showMenuButton: true,
          ),
          Expanded(child: _buildMaterialRequestContent(false, true)),
        ],
      ),
    );
  }

  Widget _buildDesktopLayout() {
    return SafeArea(
      child: Row(
        children: [
          const Sidebar(),
          Expanded(
            child: Column(
              children: [
                TopNavBar(
                  isMobile: false,
                  scaffoldKey: _scaffoldKey,
                  showMenuButton: false,
                ),
                Expanded(child: _buildMaterialRequestContent(false, false)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMaterialRequestContent(bool isMobile, bool isTablet) {
    return Container(
      width: double.infinity,
      margin: isMobile ? const EdgeInsets.symmetric(horizontal: 4) : null,
      padding: EdgeInsets.all(isMobile ? 8 : 24),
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
          MaterialRequestUtils.buildTitle(isMobile),

          // Header with Search and Actions
          MaterialRequestUtils.buildHeader(
            isMobile,
            _searchController,
            _showAddDialog,
          ),

          // Tabs
          MaterialRequestUtils.buildTabs(
            _tabController,
            isMobile,
            pendingCount: _pendingRequests.length,
            approvedCount: _approvedRequests.length,
          ),

          // Tab Content
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFFE91E63)),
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
                              isMobile,
                              isTablet,
                              onDetailPressed: _showDetailDialog,
                            ),

                      // Approved Requests Tab
                      _approvedRequests.isEmpty
                          ? _buildEmptyState('approved')
                          : MaterialRequestUtils.buildRequestTable(
                              _approvedRequests
                                  .map((r) => _convertToMap(r))
                                  .toList(),
                              isMobile,
                              isTablet,
                              onDetailPressed: _showDetailDialog,
                            ),
                    ],
                  ),
          ),

          // Pagination
          MaterialRequestUtils.buildPagination(isMobile),
        ],
      ),
    );
  }

  Widget _buildMobileContentWithHeader() {
    return NestedScrollView(
      headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) {
        return [
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(color: Color(0xFFE91E63)),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: Column(
                    children: [
                      // Title and Search Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Material Request',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: IconButton(
                              icon: const Icon(
                                Icons.search,
                                color: Colors.white,
                                size: 24,
                              ),
                              onPressed: () {
                                // Handle search
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      // TabBar
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: TabBar(
                          controller: _tabController,
                          labelColor: Colors.white,
                          unselectedLabelColor: Colors.white70,
                          indicatorColor: Colors.white,
                          indicatorWeight: 3,
                          indicatorPadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                          ),
                          labelStyle: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                          tabs: [
                            Tab(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.pending_actions, size: 16),
                                  const SizedBox(width: 8),
                                  const Text('Pending'),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      '${_pendingRequests.length}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Tab(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.check_circle, size: 16),
                                  const SizedBox(width: 8),
                                  const Text('Approved'),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      '${_approvedRequests.length}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ];
      },
      body: Container(
        decoration: const BoxDecoration(
          color: Color(0xFFF8FAFC),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: Color(0xFFE91E63)),
              )
            : _errorMessage != null
            ? _buildErrorState()
            : TabBarView(
                controller: _tabController,
                children: [
                  // Pending Requests Tab
                  _pendingRequests.isEmpty
                      ? _buildEmptyState('pending')
                      : _buildMaterialRequestList(_pendingRequests),
                  // Approved Requests Tab
                  _approvedRequests.isEmpty
                      ? _buildEmptyState('approved')
                      : _buildMaterialRequestList(_approvedRequests),
                ],
              ),
      ),
    );
  }

  Widget _buildFloatingActionButton() {
    return widgets.MaterialRequestFloatingActionButton(
      onPressed: _showAddDialog,
    );
  }

  Widget _buildEmptyState(String type) {
    return widgets.MaterialRequestEmptyState(
      message: 'No $type material requests',
      onActionPressed: _showAddDialog,
      isMobile: true,
    );
  }

  Widget _buildMaterialRequestList(List<MaterialRequest> requests) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: requests.length,
      itemBuilder: (context, index) => widgets.MaterialRequestCard(
        materialRequest: _convertToMap(requests[index]),
        onTap: () {
          _showDetailDialog(requests[index].id);
        },
      ),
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
              backgroundColor: const Color(0xFFE91E63),
              foregroundColor: Colors.white,
            ),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
