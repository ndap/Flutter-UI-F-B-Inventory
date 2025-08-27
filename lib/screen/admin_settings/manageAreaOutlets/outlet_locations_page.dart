import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../widgets/sidebar.dart';
import '../../../widgets/top_nav_bar.dart';
import '../../../services/area_and_store_location_service.dart';
import '../../../models/store_location.dart';
import 'widgets/outlet_location_stats_cards.dart';
import 'widgets/outlet_location_search_bar.dart';
import 'widgets/desktop_outlet_location_table.dart';
import 'widgets/outlet_location_dialog.dart';

class StoreLocationsPage extends StatefulWidget {
  final Map<String, dynamic> areaOutlet;

  const StoreLocationsPage({super.key, required this.areaOutlet});

  @override
  State<StoreLocationsPage> createState() => _StoreLocationsPageState();
}

class _StoreLocationsPageState extends State<StoreLocationsPage> {
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  List<StoreLocation> _storeLocations = [];
  List<StoreLocation> _allStoreLocations = [];
  bool _isLoading = true;
  String? _errorMessage;
  Map<String, dynamic>? _userData;
  String? _authToken;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _checkAuthAndLoadStoreLocations();
  }

  Future<void> _checkAuthAndLoadStoreLocations() async {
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

    await _loadStoreLocations();
  }

  Future<void> _loadStoreLocations() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Load all store locations and filter by area
      final allStoreLocations =
          await AreaAndStoreLocationService.getAllStoreLocations(
            token: _authToken,
          );

      // Filter store locations by area ID
      final filteredStoreLocations = allStoreLocations
          .where((store) => store.areaId == widget.areaOutlet['id'])
          .toList();

      setState(() {
        _allStoreLocations = filteredStoreLocations;
        _storeLocations = filteredStoreLocations;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Error loading store locations: $e';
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

  List<StoreLocation> _getFilteredStoreLocations(
    List<StoreLocation> storeLocations,
  ) {
    if (_searchQuery.isEmpty) return storeLocations;

    return storeLocations.where((store) {
      final query = _searchQuery.toLowerCase();
      return store.storeName.toLowerCase().contains(query) ||
          (store.storeAddress?.toLowerCase().contains(query) ?? false) ||
          store.storeLocationId.toLowerCase().contains(query);
    }).toList();
  }

  Future<void> _refreshData() async {
    await _loadStoreLocations();
  }

  Future<void> _createStoreLocation(
    String storeName,
    String? storeAddress,
  ) async {
    try {
      await AreaAndStoreLocationService.createStoreLocation(
        storeName: storeName,
        storeAddress: storeAddress,
        areaId: widget.areaOutlet['id'],
        token: _authToken,
      );

      // Refresh data setelah create
      await _loadStoreLocations();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Store location berhasil dibuat'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error creating store location: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _updateStoreLocation(
    String storeLocationId,
    String storeName,
    String? storeAddress,
  ) async {
    try {
      await AreaAndStoreLocationService.updateStoreLocation(
        storeLocationId: storeLocationId,
        storeName: storeName,
        storeAddress: storeAddress,
        areaId: widget.areaOutlet['id'],
        token: _authToken,
      );

      // Refresh data setelah update
      await _loadStoreLocations();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Store location berhasil diupdate'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating store location: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _toggleStoreLocationStatus(StoreLocation storeLocation) async {
    try {
      bool success = await AreaAndStoreLocationService.deactivateStoreLocation(
        storeLocation.storeLocationId,
        token: _authToken,
      );

      if (success) {
        // Refresh data setelah toggle status
        await _loadStoreLocations();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Store location berhasil dinonaktifkan'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error toggling store location status: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _showAddEditDialog({StoreLocation? storeLocation}) async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => OutletLocationDialog(
        outletLocation: storeLocation != null
            ? {
                'id': storeLocation.storeLocationId,
                'name': storeLocation.storeName,
                'address': storeLocation.storeAddress ?? '',
                'status': storeLocation.isActive ? 'active' : 'inactive',
                'created_at': storeLocation.createdAt ?? '',
              }
            : null,
        areaOutlet: widget.areaOutlet,
        isEditing: storeLocation != null,
      ),
    );

    if (result != null) {
      if (storeLocation != null) {
        // Update existing store location
        await _updateStoreLocation(
          storeLocation.storeLocationId,
          result['name'],
          result['address'],
        );
      } else {
        // Create new store location
        await _createStoreLocation(result['name'], result['address']);
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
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
      ),
    );
  }

  Widget _buildContent() {
    return Container(
      color: const Color(0xFFF5F5F5),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back, color: Color(0xFF333333)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Outlet Locations - ${widget.areaOutlet['name']}',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF333333),
                        ),
                      ),
                      Text(
                        'Area Code: ${widget.areaOutlet['code']}',
                        style: const TextStyle(
                          fontSize: 16,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ],
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => _showAddEditDialog(),
                  icon: const Icon(Icons.add),
                  label: const Text('Add New Outlet'),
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
                  onPressed: _isLoading ? null : _refreshData,
                  icon: const Icon(Icons.refresh, color: Color(0xFF333333)),
                  tooltip: 'Refresh',
                ),
              ],
            ),
          ),

          // Stats Cards
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: OutletLocationStatsCards(
              totalOutlets: _allStoreLocations.length,
            ),
          ),

          const SizedBox(height: 24),

          // Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: OutletLocationSearchBar(
              controller: _searchController,
              onChanged: _onSearchChanged,
              onClear: _onSearchClear,
            ),
          ),

          const SizedBox(height: 24),

          // Content
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _errorMessage != null
                  ? _buildErrorWidget()
                  : RefreshIndicator(
                      onRefresh: _refreshData,
                      child: _buildStoreLocationsList(),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStoreLocationsList() {
    // Convert StoreLocation models to Map for compatibility with existing widget
    final storeLocationMaps = _storeLocations
        .map(
          (store) => {
            'id': store.storeLocationId,
            'name': store.storeName,
            'address': store.storeAddress ?? '',
            'status': store.isActive ? 'active' : 'inactive',
            'created_at': store.createdAt ?? '',
            'area_code': widget.areaOutlet['code'],
            'area_name': widget.areaOutlet['name'],
          },
        )
        .toList();

    return DesktopStoreLocationTable(
      storeLocations: storeLocationMaps,
      onEdit: (storeLocationMap) {
        final storeLocation = _storeLocations.firstWhere(
          (s) => s.storeLocationId == storeLocationMap['id'],
        );
        _showAddEditDialog(storeLocation: storeLocation);
      },
      onViewDetails: (storeLocationMap) {
        final storeLocation = _storeLocations.firstWhere(
          (s) => s.storeLocationId == storeLocationMap['id'],
        );
        _viewStoreLocationDetails(storeLocation);
      },
      onAddNew: () => _showAddEditDialog(),
    );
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

  void _viewStoreLocationDetails(StoreLocation storeLocation) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.store, color: const Color(0xFFE91E63), size: 24),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                storeLocation.storeName,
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
              _buildDetailRow('Name', storeLocation.storeName),
              _buildDetailRow('Address', storeLocation.storeAddress ?? 'N/A'),
              _buildDetailRow(
                'Status',
                storeLocation.isActive ? 'Active' : 'Inactive',
              ),
              _buildDetailRow('Area', widget.areaOutlet['name'] ?? 'N/A'),
              _buildDetailRow('Created At', storeLocation.createdAt ?? 'N/A'),
            ],
          ),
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

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Color(0xFF374151),
              ),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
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
            _errorMessage ?? 'An error occurred',
            style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _refreshData,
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
