import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../utils/responsive.dart';
import '../../../widgets/sidebar.dart';
import '../../../widgets/top_nav_bar.dart';
import '../../../widgets/mobile_drawer.dart';
import '../../../services/position_service.dart';
import '../../../services/user_service.dart';
import 'widgets/position_search_bar.dart';
import 'widgets/position_stats_cards.dart';
import 'widgets/position_tab_bar.dart';
import 'widgets/mobile_position_card.dart';
import 'widgets/desktop_position_table.dart';
import 'widgets/position_dialog.dart';
import 'widgets/position_status_chip.dart';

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
  List<Map<String, dynamic>> _activePositions = [];
  List<Map<String, dynamic>> _inactivePositions = [];
  List<Map<String, dynamic>> _allPositions = [];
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
      final result = await PositionService.getAllPositions();

      if (result['success']) {
        final List<dynamic> positionsData = result['data'];
        _allPositions = positionsData
            .map(
              (position) => {
                'id': position['position_id'],
                'name': position['position_name'],
                'isActive': position['isActive'] ?? false,
                'createdBy': position['created_by_user'] ?? 'System',
                'createdAt': position['created_at'] ?? '',
              },
            )
            .toList();

        _initializePositions();
      } else {
        _errorMessage = result['message'] ?? 'Failed to load positions';
      }
    } catch (e) {
      _errorMessage = 'Error loading positions: ${e.toString()}';
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _initializePositions() {
    _activePositions = _allPositions
        .where((position) => position['isActive'] == true)
        .toList();
    _inactivePositions = _allPositions
        .where((position) => position['isActive'] == false)
        .toList();
  }

  List<Map<String, dynamic>> _getFilteredPositions(
    List<Map<String, dynamic>> positions,
  ) {
    if (_searchQuery.isEmpty) return positions;

    return positions.where((position) {
      return position['name'].toString().toLowerCase().contains(
            _searchQuery.toLowerCase(),
          ) ||
          position['createdBy'].toString().toLowerCase().contains(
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
          ElevatedButton(
            onPressed: _loadPositions,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE91E63),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: const Text('Retry'),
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
                  builder: (context) => PositionDialog(
                    onSuccess: _loadPositions,
                  ),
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
            onChanged: (value) {
              setState(() {
                _searchQuery = value;
              });
            },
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
                ? const Center(child: CircularProgressIndicator())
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







  Widget _buildPositionsWidget(
    bool isMobile,
    List<Map<String, dynamic>> positions,
  ) {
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
            position: position,
            onEdit: () => showDialog(
              context: context,
              builder: (context) => PositionDialog(
                position: position,
                onSuccess: _loadPositions,
              ),
            ),
            onToggleStatus: () => _togglePositionStatus(position),
          );
        },
      );
    } else {
      return DesktopPositionTable(
        positions: filteredPositions,
        onEdit: (position) => showDialog(
          context: context,
          builder: (context) => PositionDialog(
            position: position,
            onSuccess: _loadPositions,
          ),
        ),
        onToggleStatus: (position) => _togglePositionStatus(position),
      );
    }
  }







  Future<void> _togglePositionStatus(Map<String, dynamic> position) async {
    try {
      final currentStatus = position['isActive'] == true;
      final newStatus = !currentStatus;

      final result = await PositionService.togglePositionStatus(
        positionId: position['id'].toString(),
        isActive: newStatus,
      );

      if (result['success']) {
        // Reload positions to get updated data
        await _loadPositions();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Position ${newStatus ? "activated" : "deactivated"} successfully',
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
