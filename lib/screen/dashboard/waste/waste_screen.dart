import 'package:flutter/material.dart';
import '../../../widgets/sidebar.dart';
import '../../../widgets/top_nav_bar.dart';
import '../../../config/theme_config.dart';
import 'waste_utils.dart';
import 'waste_form_dialog.dart';
import 'waste_detail.dart';
import 'widgets/index.dart' as widgets;
import '../../../services/waste_service.dart';
import '../../../models/waste.dart';
import '../../../services/authService/auth_service.dart';

class WasteScreen extends StatefulWidget {
  const WasteScreen({super.key});

  @override
  State<WasteScreen> createState() => _WasteScreenState();
}

class _WasteScreenState extends State<WasteScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _topSearchController = TextEditingController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  List<Waste>? _allWasteData;
  List<Waste>? _pendingRequests;
  List<Waste>? _approvedRequests;
  List<Waste>? _rejectedRequests;
  bool _loading = true;
  String? _error;
  bool _canCreateWaste = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _checkCreateWastePermission();
    _loadWasteData();
  }

  Future<void> _checkCreateWastePermission() async {
    final user = await AuthService().getCurrentUser();
    bool canCreate = false;
    if (user != null && user['position'] != null) {
      final positionRoleTrans = user['position']['position_role_trans'] as List<dynamic>? ?? [];
      for (final trans in positionRoleTrans) {
        final role = trans['role'];
        if (role != null && role['role_name'] == 'create_waste') {
          canCreate = true;
          break;
        }
      }
    }
    setState(() {
      _canCreateWaste = canCreate;
    });
  }

  Future<void> _loadWasteData() async {
    try {
      setState(() {
        _loading = true;
        _error = null;
      });

      final data = await WasteService.getWasteList();

      if (mounted) {
        setState(() {
          _allWasteData = data;
          _pendingRequests = data
              .where(
                (waste) =>
                    waste.status.toLowerCase() == 'pending' ||
                    waste.status.toLowerCase() == 'approved_area_manager',
              )
              .toList();
          _approvedRequests = data
              .where(
                (waste) =>
                    waste.status.toLowerCase() == 'approved' ||
                    waste.status.toLowerCase() == 'completed',
              )
              .toList();
          _rejectedRequests = data
              .where((waste) => waste.status.toLowerCase() == 'rejected')
              .toList();
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _loading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    _topSearchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Ensure TabController length matches Tabs count (handles hot-reload)
    if (_tabController.length != 3) {
      _tabController.dispose();
      _tabController = TabController(length: 3, vsync: this);
    }
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.white,
      body: _buildDesktopLayout(),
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
                  isTablet: false,
                  scaffoldKey: _scaffoldKey,
                  showMenuButton: false,
                ),
                Expanded(child: _buildWasteContent()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWasteContent() {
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
          WasteUtils.buildTitle(),

          // Header with Search and Actions
          WasteUtils.buildHeader(
          searchController: _searchController,
          onAddPressed: _canCreateWaste ? () => _showAddWasteDialog(context) : () {},
          showAddButton: _canCreateWaste, // pastikan WasteUtils.buildHeader mendukung parameter ini
        ),

          // Tabs
          WasteUtils.buildTabs(_tabController),

          // Tab Content
          Expanded(
            child: _loading
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(color: AppTheme.primaryColor),
                        SizedBox(height: 16),
                        Text('Loading waste data...'),
                      ],
                    ),
                  )
                : _error != null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 64,
                          color: Colors.red[300],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Error loading data',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _error!,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _loadWasteData,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  )
                : TabBarView(
                    controller: _tabController,
                    children: [
                      // Pending Requests Tab
                      (_pendingRequests?.isEmpty ?? true)
                          ? const Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.inbox_outlined,
                                    size: 64,
                                    color: Colors.grey,
                                  ),
                                  SizedBox(height: 16),
                                  Text(
                                    'No pending requests',
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : _buildWasteTable(_pendingRequests!),

                      // Approved Requests Tab
                      (_approvedRequests?.isEmpty ?? true)
                          ? const Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.inbox_outlined,
                                    size: 64,
                                    color: Colors.grey,
                                  ),
                                  SizedBox(height: 16),
                                  Text(
                                    'No approved requests',
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : _buildWasteTable(_approvedRequests!),

                      // Rejected Requests Tab
                      (_rejectedRequests?.isEmpty ?? true)
                          ? const Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.inbox_outlined,
                                    size: 64,
                                    color: Colors.grey,
                                  ),
                                  SizedBox(height: 16),
                                  Text(
                                    'No rejected requests',
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : _buildWasteTable(_rejectedRequests!),
                    ],
                  ),
          ),

          // Pagination removed as requested
        ],
      ),
    );
  }

  void _showDetailDialog(String wasteId) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return WasteDetailDialog(wasteId: wasteId);
      },
    );
  }

  void _showAddWasteDialog(BuildContext context) async {
    final result = await showDialog(
      context: context,
      builder: (BuildContext context) => const WasteFormDialog(),
      barrierDismissible: false,
    );
    if (result == true) {
      _loadWasteData();
    }
  }

  Widget _buildWasteTable(List<Waste> wasteList) {
    return SingleChildScrollView(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 24),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFE5E7EB)),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            // Table Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: const BoxDecoration(
                color: Color(0xFFF8F9FA),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(8),
                  topRight: Radius.circular(8),
                ),
              ),
              child: Row(
                children: [
                  _buildHeaderCell('No Doc', flex: 2),
                  _buildHeaderCell('Date Picker', flex: 2),
                  _buildHeaderCell('Outlet', flex: 2),
                  _buildHeaderCell('Qty', flex: 1),
                  _buildHeaderCell('Status', flex: 2),
                  _buildHeaderCell('Action', flex: 1),
                ],
              ),
            ),
            // Table Rows
            ...wasteList.asMap().entries.map((entry) {
              int index = entry.key;
              Waste waste = entry.value;
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: const Color(0xFFF1F5F9),
                      width: index == 0 ? 0 : 1,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    _buildDataCell(waste.wasteId, flex: 2),
                    _buildDataCell(waste.wasteDate, flex: 2),
                    _buildDataCell(waste.createdBy.storeLocation?['store_name'] ?? '-', flex: 2),
                    _buildStatusCell(waste.status, flex: 2),
                    _buildActionCell(context, waste.wasteId, flex: 1),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCell(String text, {required int flex}) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 14,
          color: Color(0xFF374151),
        ),
      ),
    );
  }

  Widget _buildDataCell(String text, {required int flex}) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        style: const TextStyle(fontSize: 14, color: Color(0xFF111827)),
      ),
    );
  }

  Widget _buildStatusCell(String status, {required int flex}) {
    Color backgroundColor;
    Color textColor;
    String displayStatus;

    switch (status.toLowerCase()) {
      case 'draft':
        backgroundColor = const Color(0xFFFEF3C7);
        textColor = const Color(0xFF92400E);
        displayStatus = 'Draft';
        break;
      case 'pending':
        backgroundColor = const Color(0xFFDBEAFE);
        textColor = const Color(0xFF1E40AF);
        displayStatus = 'Pending';
        break;
      case 'approved':
        backgroundColor = const Color(0xFFD1FAE5);
        textColor = const Color(0xFF065F46);
        displayStatus = 'Approved';
        break;
      case 'rejected':
        backgroundColor = const Color(0xFFFEE2E2);
        textColor = const Color(0xFF991B1B);
        displayStatus = 'Rejected';
        break;
      case 'completed':
        backgroundColor = const Color(0xFFD1FAE5);
        textColor = const Color(0xFF065F46);
        displayStatus = 'Completed';
        break;
      default:
        backgroundColor = const Color(0xFFF3F4F6);
        textColor = const Color(0xFF374151);
        displayStatus = status;
    }

    return Expanded(
      flex: flex,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: textColor.withOpacity(0.2)),
        ),
        child: Text(
          displayStatus,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildActionCell(
    BuildContext context,
    String wasteId, {
    required int flex,
  }) {
    return Expanded(
      flex: flex,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            onPressed: () async {
              final result = await showDialog(
                context: context,
                builder: (context) => WasteDetailDialog(wasteId: wasteId),
              );
              if (result == true) {
                // Reload data and switch to Rejected tab to reflect changes
                await _loadWasteData();
                if (mounted) {
                  _tabController.index = 2; // 0:Pending, 1:Approved, 2:Rejected
                }
              }
            },
            icon: Icon(Icons.visibility, color: AppTheme.primaryColor),
            tooltip: 'View Details',
          ),
        ],
      ),
    );
  }
}
