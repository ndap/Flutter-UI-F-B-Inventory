import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../utils/responsive.dart';
import '../../../widgets/sidebar.dart';
import '../../../widgets/top_nav_bar.dart';
import '../../../widgets/mobile_drawer.dart';
import '../../../services/area_outlet_service.dart';
import '../../../services/user_service.dart';
import 'widgets/area_outlet_stats_cards.dart';
import 'widgets/area_outlet_search_bar.dart';
import 'widgets/area_outlet_tab_bar.dart';
import 'widgets/mobile_area_outlet_card.dart';
import 'widgets/desktop_area_outlet_table.dart';
import 'widgets/area_outlet_dialog.dart';
import 'outlet_locations_page.dart';

class ManageAreaOutletsPage extends StatefulWidget {
  const ManageAreaOutletsPage({super.key});

  @override
  State<ManageAreaOutletsPage> createState() => _ManageAreaOutletsPageState();
}

class _ManageAreaOutletsPageState extends State<ManageAreaOutletsPage>
    with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _areaOutlets = [];
  List<Map<String, dynamic>> _allAreaOutlets = [];
  bool _isLoading = true;
  String? _errorMessage;
  Map<String, dynamic>? _userData;

  // Data dummy untuk area outlets (hanya active)
  final List<Map<String, dynamic>> _dummyAreaOutlets = [
    {
      'id': '1',
      'name': 'Jakarta Central',
      'code': 'JKT-CENT',
      'manager_area': 'Ahmad Rizki',
      'status': 'active',
      'created_at': '2024-01-15',
      'outlet_count': 12,
    },
    {
      'id': '2',
      'name': 'Jakarta South',
      'code': 'JKT-SOUTH',
      'manager_area': 'Siti Nurhaliza',
      'status': 'active',
      'created_at': '2024-01-16',
      'outlet_count': 8,
    },
    {
      'id': '3',
      'name': 'Bandung West',
      'code': 'BDG-WEST',
      'manager_area': 'Budi Santoso',
      'status': 'active',
      'created_at': '2024-01-17',
      'outlet_count': 15,
    },
    {
      'id': '4',
      'name': 'Surabaya East',
      'code': 'SBY-EAST',
      'manager_area': 'Dewi Sartika',
      'status': 'active',
      'created_at': '2024-01-18',
      'outlet_count': 10,
    },
    {
      'id': '5',
      'name': 'Medan Central',
      'code': 'MDN-CENT',
      'manager_area': 'Rudi Hartono',
      'status': 'active',
      'created_at': '2024-01-19',
      'outlet_count': 6,
    },
    {
      'id': '6',
      'name': 'Palembang Central',
      'code': 'PLB-CENT',
      'manager_area': 'Rina Marlina',
      'status': 'active',
      'created_at': '2024-01-20',
      'outlet_count': 7,
    },
    {
      'id': '7',
      'name': 'Denpasar South',
      'code': 'DPS-SOUTH',
      'manager_area': 'Wayan Suteja',
      'status': 'active',
      'created_at': '2024-01-21',
      'outlet_count': 9,
    },
  ];

  @override
  void initState() {
    super.initState();
    _checkAuthAndLoadAreaOutlets();
  }

  Future<void> _checkAuthAndLoadAreaOutlets() async {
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

    await Future.wait([_loadUserData(), _loadAreaOutlets()]);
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

  Future<void> _loadAreaOutlets() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Simulasi loading delay
      await Future.delayed(const Duration(milliseconds: 1000));

      // Gunakan data dummy
      final areaOutlets = List<Map<String, dynamic>>.from(_dummyAreaOutlets);

      setState(() {
        _allAreaOutlets = areaOutlets;
        _areaOutlets = areaOutlets;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Error: $e';
        _isLoading = false;
      });
    }
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query.toLowerCase();
    });
  }

  void _onSearchClear() {
    setState(() {
      _searchQuery = '';
      _searchController.clear();
    });
  }

  List<Map<String, dynamic>> _getFilteredAreaOutlets(
    List<Map<String, dynamic>> areaOutlets,
  ) {
    if (_searchQuery.isEmpty) return areaOutlets;

    return areaOutlets.where((area) {
      final query = _searchQuery.toLowerCase();
      return area['name'].toString().toLowerCase().contains(query) ||
          area['code'].toString().toLowerCase().contains(query) ||
          area['manager_area'].toString().toLowerCase().contains(query);
    }).toList();
  }

  Future<void> _showAddEditDialog({Map<String, dynamic>? areaOutlet}) async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => AreaOutletDialog(
        areaOutlet: areaOutlet,
        isEditing: areaOutlet != null,
      ),
    );

    if (result != null) {
      if (areaOutlet != null) {
        // Update existing area outlet
        _updateAreaOutlet(areaOutlet['id'], result);
      } else {
        // Create new area outlet
        _createAreaOutlet(result);
      }
    }
  }

  void _createAreaOutlet(Map<String, dynamic> data) {
    final newId = (_allAreaOutlets.length + 1).toString();
    final newAreaOutlet = {
      ...data,
      'id': newId,
      'status': 'active',
      'created_at': DateTime.now().toIso8601String().split('T')[0],
      'outlet_count': 0,
    };

    setState(() {
      _allAreaOutlets.add(newAreaOutlet);
      _areaOutlets = _getFilteredAreaOutlets(_allAreaOutlets);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Area outlet "${data['name']}" created successfully'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _updateAreaOutlet(String id, Map<String, dynamic> data) {
    final index = _allAreaOutlets.indexWhere((area) => area['id'] == id);
    if (index != -1) {
      setState(() {
        _allAreaOutlets[index] = {..._allAreaOutlets[index], ...data};
        _areaOutlets = _getFilteredAreaOutlets(_allAreaOutlets);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Area outlet "${data['name']}" updated successfully'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  void _viewAreaOutletDetails(Map<String, dynamic> areaOutlet) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.location_on, color: const Color(0xFFE91E63), size: 24),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                areaOutlet['name'] ?? 'N/A',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF111827),
                ),
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDetailRow('Name', areaOutlet['name'] ?? 'N/A'),
              _buildDetailRow('Code', areaOutlet['code'] ?? 'N/A'),
              _buildDetailRow(
                'Manager Area',
                areaOutlet['manager_area'] ?? 'N/A',
              ),
              _buildDetailRow(
                'Outlet Count',
                areaOutlet['outlet_count']?.toString() ?? 'N/A',
              ),
              _buildDetailRow('Created At', areaOutlet['created_at'] ?? 'N/A'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _navigateToOutletLocations(areaOutlet);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3B82F6),
              foregroundColor: Colors.white,
            ),
            child: const Text('View Outlets'),
          ),
        ],
      ),
    );
  }

  void _navigateToOutletLocations(Map<String, dynamic> areaOutlet) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => OutletLocationsPage(areaOutlet: areaOutlet),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      body: Responsive.isDesktop(context)
          ? _buildDesktopLayout()
          : _buildMobileLayout(),
    );
  }

  Widget _buildDesktopLayout() {
    return Row(
      children: [
        const Sidebar(),
        Expanded(
          child: Column(
            children: [
              TopNavBar(isMobile: false, showMenuButton: false),
              Expanded(child: _buildContent()),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMobileLayout() {
    return Column(
      children: [
        TopNavBar(
          isMobile: true,
          showMenuButton: true,
          scaffoldKey: _scaffoldKey,
        ),
        Expanded(child: _buildContent()),
      ],
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Loading area outlets...'),
          ],
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              _errorMessage!,
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadAreaOutlets,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    return Container(
      color: const Color(0xFFF5F5F5),
      padding: const EdgeInsets.all(24),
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
              const Text(
                'Manage Area Outlets',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF333333),
                ),
              ),
              const Spacer(),
              ElevatedButton.icon(
                onPressed: () => _showAddEditDialog(),
                icon: const Icon(Icons.add),
                label: const Text('Add New Area'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE91E63),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              IconButton(
                onPressed: _isLoading ? null : _loadAreaOutlets,
                icon: const Icon(Icons.refresh, color: Color(0xFF333333)),
                tooltip: 'Refresh',
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Search Bar
          AreaOutletSearchBar(
            controller: _searchController,
            onChanged: _onSearchChanged,
            onClear: _onSearchClear,
          ),
          const SizedBox(height: 24),

          // Stats Cards
          AreaOutletStatsCards(
            totalAreas: _allAreaOutlets.length,
            isMobile: !Responsive.isDesktop(context),
          ),
          const SizedBox(height: 24),

          // Area Outlets Table/List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _errorMessage != null
                ? _buildErrorWidget()
                : RefreshIndicator(
                    onRefresh: _loadAreaOutlets,
                    child: _buildAreaOutletsList(
                      !Responsive.isDesktop(context),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildAreaOutletsList(bool isMobile) {
    final filteredAreaOutlets = _getFilteredAreaOutlets(_areaOutlets);

    if (filteredAreaOutlets.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32.0),
          child: Text(
            'No area outlets found',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ),
      );
    }

    if (isMobile) {
      return _buildMobileAreaOutletsList(filteredAreaOutlets);
    } else {
      return _buildDesktopAreaOutletsTable(filteredAreaOutlets);
    }
  }

  Widget _buildMobileAreaOutletsList(List<Map<String, dynamic>> areaOutlets) {
    return ListView.builder(
      itemCount: areaOutlets.length,
      physics: const BouncingScrollPhysics(),
      itemBuilder: (context, index) {
        final areaOutlet = areaOutlets[index];
        return MobileAreaOutletCard(
          areaOutlet: areaOutlet,
          onEdit: () => _showAddEditDialog(areaOutlet: areaOutlet),
          onViewDetails: () => _viewAreaOutletDetails(areaOutlet),
          onViewOutlets: () => _navigateToOutletLocations(areaOutlet),
        );
      },
    );
  }

  Widget _buildDesktopAreaOutletsTable(List<Map<String, dynamic>> areaOutlets) {
    return DesktopAreaOutletTable(
      areaOutlets: areaOutlets,
      onEdit: (areaOutlet) => _showAddEditDialog(areaOutlet: areaOutlet),
      onViewDetails: (areaOutlet) => _viewAreaOutletDetails(areaOutlet),
      onViewOutlets: (areaOutlet) => _navigateToOutletLocations(areaOutlet),
      onAddNew: () => _showAddEditDialog(),
    );
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            _errorMessage!,
            style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _loadAreaOutlets,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
