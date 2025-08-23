import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../utils/responsive.dart';
import '../../../widgets/sidebar.dart';
import '../../../widgets/top_nav_bar.dart';
import '../../../widgets/mobile_drawer.dart';
import '../../../services/position_service.dart';
import '../../../services/user_service.dart';
import '../../../models/position.dart';
import 'widgets/position_search_bar.dart';
import 'widgets/position_stats_cards.dart';
import 'widgets/position_tab_bar.dart';
import 'widgets/mobile_position_card.dart';
import 'widgets/desktop_position_table.dart';
import 'widgets/position_dialog.dart';
import 'widgets/position_status_chip.dart';
import 'widgets/position_detail_dialog.dart';

class ManagePositionPage extends StatefulWidget {
  const ManagePositionPage({super.key});

  @override
  State<ManagePositionPage> createState() => _ManagePositionPageState();
}

class _ManagePositionPageState extends State<ManagePositionPage>
    with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  late TabController _tabController;
  List<Position> _activePositions = [];
  List<Position> _inactivePositions = [];
  List<Position> _allPositions = [];
  bool _isLoading = true;
  String? _errorMessage;
  Map<String, dynamic>? _userData;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _checkAuthAndLoadPositions();
  }

  Future<void> _checkAuthAndLoadPositions() async {
    // Check if user is authenticated first
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    if (token == null) {
      setState(() {
        _errorMessage = 'Please login first to access this page';
        _isLoading = false;
      });
      return;
    }

    await Future.wait([_loadUserData(), _loadPositions()]);
  }

  Future<void> _loadUserData() async {
    try {
      final result = await UserService.getCurrentUser();

      if (result['success']) {
        setState(() {
          _userData = result['data'];
        });
      } else {
        setState(() {
          _userData = null;
        });
      }
    } catch (e) {
      setState(() {
        _userData = null;
      });
    }
  }

  String _getInitials() {
    if (_userData?['full_name'] != null) {
      List<String> names = _userData!['full_name'].split(' ');
      return names.map((name) => name[0]).take(2).join().toUpperCase();
    }
    return 'AU';
  }

  String _getUserName() {
    return _userData?['full_name'] ?? '';
  }

  Future<void> _loadPositions() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await PositionService.getAllPositions(
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
        perPage: 100, // Load more positions
      );

      if (result['success']) {
        final List<Position> positionsData = result['data'];
        _allPositions = positionsData;

        _initializePositions();
      } else {
        _errorMessage = result['message'] ?? 'Failed to load positions';
        print('API Error: ${result['message']}');
      }
    } catch (e) {
      _errorMessage = 'Error loading positions: ${e.toString()}';
      print('Error in _loadPositions: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Search positions with debounce
  void _onSearchChanged(String value) {
    setState(() {
      _searchQuery = value;
    });

    // Debounce search to avoid too many API calls
    Future.delayed(const Duration(milliseconds: 500), () {
      if (_searchQuery == value) {
        _loadPositions();
      }
    });
  }

  void _initializePositions() {
    _activePositions = _allPositions
        .where((position) => position.isActive == 1)
        .toList();
    _inactivePositions = _allPositions
        .where((position) => position.isActive == 0)
        .toList();
  }

  List<Position> _getFilteredPositions(List<Position> positions) {
    if (_searchQuery.isEmpty) return positions;

    return positions.where((position) {
      return position.positionName.toLowerCase().contains(
            _searchQuery.toLowerCase(),
          ) ||
          (position.createdByUser ?? '').toLowerCase().contains(
            _searchQuery.toLowerCase(),
          );
    }).toList();
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'Error Loading Positions',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _errorMessage ?? 'Unknown error occurred',
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed: _loadPositions,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE91E63),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
                child: const Text('Retry'),
              ),
              const SizedBox(width: 16),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _errorMessage = null;
                    _isLoading = true;
                  });
                  _loadPositions();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey[600],
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
                child: const Text('Refresh'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFE91E63)),
          ),
          const SizedBox(height: 16),
          Text(
            'Loading Positions...',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Please wait while we fetch the latest data',
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isMobile = Responsive.isMobile(context);
    final bool isTablet = Responsive.isTablet(context);

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: isMobile ? const Color(0xFFF8FAFC) : Colors.white,
      drawer: isMobile || isTablet ? const MobileDrawer() : null,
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
            userData: _userData,
            userName: _getUserName(),
            userInitials: _getInitials(),
          ),
          Expanded(child: _buildContent(true, false)),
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
            userData: _userData,
            userName: _getUserName(),
            userInitials: _getInitials(),
          ),
          Expanded(child: _buildContent(false, true)),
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
                  userData: _userData,
                  userName: _getUserName(),
                  userInitials: _getInitials(),
                ),
                Expanded(child: _buildContent(false, false)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(bool isMobile, bool isTablet) {
    return Container(
      color: const Color(0xFFF5F5F5),
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back, color: Color(0xFF333333)),
              ),
              const SizedBox(width: 8),
              Text(
                'Manage Positions',
                style: TextStyle(
                  fontSize: isMobile ? 24 : (isTablet ? 24 : 28),
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF333333),
                ),
              ),
              const Spacer(),
              ElevatedButton.icon(
                onPressed: () => showDialog(
                  context: context,
                  builder: (context) =>
                      PositionDialog(onSuccess: _loadPositions),
                ),
                icon: const Icon(Icons.add, size: 20),
                label: Text(isMobile ? 'Add' : 'Add Position'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE91E63),
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 12 : 16,
                    vertical: 8,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: _isLoading ? null : _loadPositions,
                icon: const Icon(Icons.refresh, color: Color(0xFF333333)),
                tooltip: 'Refresh',
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Search Bar
          PositionSearchBar(
            controller: _searchController,
            onChanged: _onSearchChanged,
            isMobile: isMobile,
          ),
          const SizedBox(height: 24),

          // Stats Cards
          PositionStatsCards(
            totalCount: _allPositions.length,
            activeCount: _activePositions.length,
            inactiveCount: _inactivePositions.length,
            isMobile: isMobile,
          ),
          const SizedBox(height: 24),

          // Tab Bar
          PositionTabBar(
            tabController: _tabController,
            activeCount: _activePositions.length,
            inactiveCount: _inactivePositions.length,
          ),
          const SizedBox(height: 16),

          // Positions Table/List
          Expanded(
            child: _isLoading
                ? _buildLoadingWidget()
                : _errorMessage != null
                ? _buildErrorWidget()
                : RefreshIndicator(
                    onRefresh: _loadPositions,
                    child: TabBarView(
                      controller: _tabController,
                      physics: const BouncingScrollPhysics(),
                      children: [
                        _buildPositionsWidget(
                          isMobile,
                          _activePositions,
                        ), // Active positions
                        _buildPositionsWidget(
                          isMobile,
                          _inactivePositions,
                        ), // Inactive positions
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildPositionsWidget(bool isMobile, List<Position> positions) {
    final filteredPositions = _getFilteredPositions(positions);

    if (filteredPositions.isEmpty) {
      return const Center(
        child: Text(
          'No positions found',
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      );
    }

    if (isMobile) {
      return ListView.builder(
        itemCount: filteredPositions.length,
        physics: const BouncingScrollPhysics(),
        itemBuilder: (context, index) {
          final position = filteredPositions[index];
          return MobilePositionCard(
            position: _convertPositionToMap(position),
            onEdit: () => showDialog(
              context: context,
              builder: (context) => PositionDialog(
                position: _convertPositionToMap(position),
                onSuccess: _loadPositions,
              ),
            ),
          );
        },
      );
    } else {
      return DesktopPositionTable(
        positions: filteredPositions.map(_convertPositionToMap).toList(),
        onEdit: (position) => showDialog(
          context: context,
          builder: (context) =>
              PositionDialog(position: position, onSuccess: _loadPositions),
        ),
        onToggleStatus: (position) =>
            _togglePositionStatus(_convertMapToPosition(position)),
        onDetail: (position) => showDialog(
          context: context,
          builder: (context) => PositionDetailDialog(position: position),
        ),
      );
    }
  }

  // Helper method to convert Position to Map for backward compatibility
  Map<String, dynamic> _convertPositionToMap(Position position) {
    // Extract role information from position_role_trans if available
    String? roleId;
    List<Map<String, dynamic>>? roleTransList;

    if (position.positionRoleTrans != null &&
        position.positionRoleTrans!.isNotEmpty) {
      final firstRoleTrans = position.positionRoleTrans!.first;
      if (firstRoleTrans.role != null) {
        roleId = firstRoleTrans.role!.roleId;
        print('DEBUG: Found role ID from position_role_trans: $roleId');
      }

      // Convert position_role_trans to proper format
      roleTransList = position.positionRoleTrans!
          .map(
            (trans) => {
              'role_id': trans.roleId,
              'is_allowed': trans.isAllowed,
              'role': trans.role?.toJson(),
            },
          )
          .toList();
    }

    final convertedMap = {
      'id': position.positionId,
      'position_id': position.positionId, // Add both for compatibility
      'name': position.positionName,
      'position_name': position.positionName, // Add both for compatibility
      'isActive': position.isActive,
      'is_active': position.isActive, // Add both for compatibility
      'roleId': roleId, // Add role ID for dialog
      'role_id': roleId, // Add both for compatibility
      'position_role_trans': roleTransList,
      'createdBy': position.createdByUser ?? 'System',
      'createdAt': position.createdAt?.toIso8601String() ?? '',
    };

    print('DEBUG: Converted position to map: $convertedMap');
    return convertedMap;
  }

  // Helper method to convert Map to Position
  Position _convertMapToPosition(Map<String, dynamic> map) {
    return Position(
      positionId: map['id']?.toString() ?? '',
      positionName: map['name']?.toString() ?? '',
      isActive: map['isActive'] == 1 ? 1 : 0,
      createdByUser: map['createdBy']?.toString(),
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'])
          : null,
    );
  }

  Future<void> _togglePositionStatus(Position position) async {
    try {
      final currentStatus = position.isActive == 1;
      final newStatus = currentStatus ? 0 : 1;

      final result = await PositionService.togglePositionStatus(
        positionId: position.positionId,
        isActive: newStatus,
      );

      if (result['success']) {
        // Reload positions to get updated data
        await _loadPositions();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Position ${newStatus == 1 ? "activated" : "deactivated"} successfully',
              ),
              backgroundColor: const Color(0xFF10B981),
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                result['message'] ?? 'Failed to update position status',
              ),
              backgroundColor: const Color(0xFFEF4444),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating position status: ${e.toString()}'),
            backgroundColor: const Color(0xFFEF4444),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }
}
