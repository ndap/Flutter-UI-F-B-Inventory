import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../widgets/sidebar.dart';
import '../../../widgets/top_nav_bar.dart';
import '../../../services/area_and_store_location_service.dart';
import '../../../services/user_service.dart';
import '../../../models/area.dart';
import 'widgets/area_outlet_stats_cards.dart';
import 'widgets/area_outlet_search_bar.dart';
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
  List<Area> _areas = [];
  List<Area> _allAreas = [];
  bool _isLoading = true;
  String? _errorMessage;
  Map<String, dynamic>? _userData;
  String? _authToken;

  @override
  void initState() {
    super.initState();
    _checkAuthAndLoadAreas();
  }

  Future<void> _checkAuthAndLoadAreas() async {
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

    setState(() {
      _authToken = token;
    });

    await Future.wait([_loadUserData(), _loadAreas()]);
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

  Future<void> _loadAreas() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final areas = await AreaAndStoreLocationService.getAllAreas(
        token: _authToken,
      );

      setState(() {
        _allAreas = areas;
        _areas = areas;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Error loading areas: $e';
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

  List<Area> _getFilteredAreas(List<Area> areas) {
    if (_searchQuery.isEmpty) return areas;

    return areas.where((area) {
      final query = _searchQuery.toLowerCase();
      return area.areaName.toLowerCase().contains(query) ||
          area.areaId.toLowerCase().contains(query);
    }).toList();
  }

  Future<void> _refreshData() async {
    await _loadAreas();
  }

  Future<void> _createArea(String areaName) async {
    try {
      // Test authentication terlebih dahulu
      final isAuthenticated =
          await AreaAndStoreLocationService.testAuthentication(
            token: _authToken,
          );
      if (!isAuthenticated) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Authentication gagal. Silakan login ulang.'),
              backgroundColor: const Color(0xFFE91E63),
            ),
          );
        }
        return;
      }

      // Test koneksi API
      final isConnected = await AreaAndStoreLocationService.testApiConnection(
        token: _authToken,
      );
      if (!isConnected) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Tidak dapat terhubung ke server. Silakan cek koneksi internet dan coba lagi.',
              ),
              backgroundColor: const Color(0xFFE91E63),
            ),
          );
        }
        return;
      }

      await AreaAndStoreLocationService.createArea(
        areaName: areaName,
        token: _authToken,
      );

      // Refresh data setelah create
      await _loadAreas();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Area berhasil dibuat'),
            backgroundColor: const Color(0xFFE91E63),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        String errorMessage = 'Error creating area: $e';

        // Customize error message berdasarkan jenis error
        if (e.toString().contains('HTML error page')) {
          errorMessage =
              'Server error: Endpoint API tidak ditemukan atau authentication gagal. Silakan cek konfigurasi API.';
        } else if (e.toString().contains('invalid response format')) {
          errorMessage =
              'Server error: Response tidak valid. Silakan cek koneksi dan coba lagi.';
        } else if (e.toString().contains('timeout')) {
          errorMessage =
              'Koneksi timeout. Silakan cek koneksi internet dan coba lagi.';
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: const Color(0xFFE91E63),
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  Future<void> _updateArea(String areaId, String areaName) async {
    try {
      await AreaAndStoreLocationService.updateArea(
        areaId: areaId,
        areaName: areaName,
        token: _authToken,
      );

      // Refresh data setelah update
      await _loadAreas();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Area berhasil diupdate'),
            backgroundColor: const Color(0xFFE91E63),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating area: $e'),
            backgroundColor: const Color(0xFFE91E63),
          ),
        );
      }
    }
  }

  Future<void> _toggleAreaStatus(Area area) async {
    try {
      bool success;
      if (area.isActive) {
        success = await AreaAndStoreLocationService.deactivateArea(
          area.areaId,
          token: _authToken,
        );
      } else {
        success = await AreaAndStoreLocationService.activateArea(
          area.areaId,
          token: _authToken,
        );
      }

      if (success) {
        // Refresh data setelah toggle status
        await _loadAreas();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                area.isActive
                    ? 'Area berhasil dinonaktifkan'
                    : 'Area berhasil diaktifkan',
              ),
              backgroundColor: const Color(0xFFE91E63),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error toggling area status: $e'),
            backgroundColor: const Color(0xFFE91E63),
          ),
        );
      }
    }
  }

  void _navigateToStoreLocations(Area area) {
    // Convert Area model to Map for compatibility with existing StoreLocationsPage
    final areaMap = {
      'id': area.areaId,
      'name': area.areaName,
      'code': area.areaId,
      'status': area.isActive ? 'active' : 'inactive',
      'created_at': area.createdAt ?? '',
    };

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => StoreLocationsPage(areaOutlet: areaMap),
      ),
    );
  }

  Future<void> _showAddEditDialog({Area? area}) async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => AreaOutletDialog(
        areaOutlet: area != null
            ? {
                'id': area.areaId,
                'name': area.areaName,
                'code': area.areaId,
                'status': area.isActive ? 'active' : 'inactive',
                'created_at': area.createdAt ?? '',
              }
            : null,
        isEditing: area != null,
      ),
    );

    if (result != null) {
      if (area != null) {
        // Update existing area
        await _updateArea(area.areaId, result['name']);
      } else {
        // Create new area
        await _createArea(result['name']);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(key: _scaffoldKey, body: _buildDesktopLayout());
  }

  Widget _buildDesktopLayout() {
    return Row(
      children: [
        const Sidebar(),
        Expanded(
          child: Column(
            children: [
              TopNavBar(
                showMenuButton: false,
                userData: _userData,
                userName: _getUserName(),
                userInitials: _getInitials(),
              ),
              Expanded(child: _buildContent()),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFE91E63)),
            ),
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
              onPressed: _loadAreas,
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

    return Container(
      color: const Color(0xFFF5F5F5),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back, color: Color(0xFFE91E63)),
                ),
                const SizedBox(width: 8),
                const Text(
                  'Manage Area Outlets',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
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
                  onPressed: _isLoading ? null : _loadAreas,
                  icon: const Icon(Icons.refresh, color: Color(0xFFE91E63)),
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
            AreaOutletStatsCards(totalAreas: _allAreas.length),
            const SizedBox(height: 24),

            // Area Outlets Table
            SizedBox(
              height:
                  MediaQuery.of(context).size.height *
                  0.45, // Reduced height for better scrolling
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Color(0xFFE91E63),
                        ),
                      ),
                    )
                  : _errorMessage != null
                  ? _buildErrorWidget()
                  : RefreshIndicator(
                      onRefresh: _loadAreas,
                      color: const Color(0xFFE91E63),
                      child: _buildAreaOutletsList(),
                    ),
            ),
            const SizedBox(
              height: 24,
            ), // Add bottom padding for better scrolling
          ],
        ),
      ),
    );
  }

  Widget _buildAreaOutletsList() {
    final filteredAreas = _getFilteredAreas(_areas);

    if (filteredAreas.isEmpty) {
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

    return _buildDesktopAreaOutletsTable(filteredAreas);
  }

  Widget _buildDesktopAreaOutletsTable(List<Area> areas) {
    // Convert Area models to Map for compatibility with existing widget
    final areaMaps = areas
        .map(
          (area) => {
            'id': area.areaId,
            'name': area.areaName,
            'code': area.areaId,
            'status': area.isActive ? 'active' : 'inactive',
            'created_at': area.createdAt ?? '',
            'outlet_count': area.storeLocations?.length ?? 0,
          },
        )
        .toList();

    return DesktopAreaOutletTable(
      areaOutlets: areaMaps,
      onEdit: (areaMap) {
        final area = areas.firstWhere((a) => a.areaId == areaMap['id']);
        _showAddEditDialog(area: area);
      },
      onViewOutlets: (areaMap) {
        final area = areas.firstWhere((a) => a.areaId == areaMap['id']);
        _navigateToStoreLocations(area);
      },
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
            onPressed: _loadAreas,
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

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
