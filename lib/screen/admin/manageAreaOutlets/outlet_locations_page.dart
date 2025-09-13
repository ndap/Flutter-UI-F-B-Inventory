import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../widgets/components/sidebar.dart';
import '../../../widgets/components/top_navbar.dart';
import '../../../widgets/components/snackbar_helper.dart';
import '../../../services/masterDataService/area_and_store_location_service.dart';
import '../../../models/store_location.dart';
import '../../../config/theme_config.dart';
import 'widgets/stats_cards.dart';
import 'widgets/search_bar.dart';
import 'widgets/outlet_location_table.dart';
import 'widgets/form_dialog.dart';
import 'widgets/outlet_detail_dialog.dart';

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
      final allStoreLocations =
          await AreaAndStoreLocationService.getAllStoreLocations(
            token: _authToken,
          );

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

      await _loadStoreLocations();

      if (mounted) {
        context.showSuccessSnackBar('Store location berhasil dibuat');
      }
    } catch (e) {
      if (mounted) {
        context.showErrorSnackBar('Error creating store location: $e');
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

      await _loadStoreLocations();

      if (mounted) {
        context.showSuccessSnackBar('Store location berhasil diupdate');
      }
    } catch (e) {
      if (mounted) {
        context.showErrorSnackBar('Error updating store location: $e');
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
        await _loadStoreLocations();

        if (mounted) {
          context.showSuccessSnackBar('Store location berhasil dinonaktifkan');
        }
      }
    } catch (e) {
      if (mounted) {
        context.showErrorSnackBar('Error toggling store location status: $e');
      }
    }
  }

  Future<void> _showAddEditDialog({StoreLocation? storeLocation}) async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => FormDialog(
        data: storeLocation != null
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
        type: 'outlet',
      ),
    );

    if (result != null) {
      if (storeLocation != null) {
        await _updateStoreLocation(
          storeLocation.storeLocationId,
          result['name'],
          result['address'],
        );
      } else {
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
      body: SafeArea(
        child: Row(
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
      ),
    );
  }

  Widget _buildContent() {
    return Container(
      color: const Color(0xFFF5F5F5),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(
                    Icons.arrow_back,
                    color: AppTheme.primaryColor,
                  ),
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
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                IconButton(
                  onPressed: _isLoading ? null : _loadStoreLocations,
                  icon: const Icon(Icons.refresh, color: AppTheme.primaryColor),
                  tooltip: 'Refresh',
                ),
              ],
            ),
            const SizedBox(height: 24),

            CustomSearchBar(
              controller: _searchController,
              onChanged: _onSearchChanged,
              onClear: _onSearchClear,
              type: 'outlet',
            ),
            const SizedBox(height: 24),

            StatsCards(totalCount: _allStoreLocations.length, type: 'outlet'),
            const SizedBox(height: 24),

            SizedBox(
              height:
                  MediaQuery.of(context).size.height *
                  0.4,
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppTheme.primaryColor,
                        ),
                      ),
                    )
                  : _errorMessage != null
                  ? _buildErrorWidget()
                  : RefreshIndicator(
                      onRefresh: _loadStoreLocations,
                      color: AppTheme.primaryColor,
                      child: _buildStoreLocationsList(),
                    ),
            ),
            const SizedBox(
              height: 24,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStoreLocationsList() {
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
      builder: (context) => OutletDetailDialog(
        storeLocation: {
          'name': storeLocation.storeName,
          'address': storeLocation.storeAddress,
          'isActive': storeLocation.isActive,
          'createdAt': storeLocation.createdAt,
          'updatedAt': storeLocation.updatedAt,
        },
        areaOutlet: widget.areaOutlet,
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
            onPressed: _loadStoreLocations,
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
