import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../widgets/sidebar.dart';
import '../../../widgets/top_nav_bar.dart';
import '../../../utils/responsive.dart';
import 'widgets/outlet_location_stats_cards.dart';
import 'widgets/outlet_location_search_bar.dart';
import 'widgets/mobile_outlet_location_card.dart';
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
  List<Map<String, dynamic>> _storeLocations = [];
  List<Map<String, dynamic>> _allStoreLocations = [];
  bool _isLoading = true;
  String? _errorMessage;
  Map<String, dynamic>? _userData;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Data dummy untuk store locations berdasarkan area
  late final List<Map<String, dynamic>> _dummyStoreLocations;

  @override
  void initState() {
    super.initState();
    _initializeDummyData();
    _checkAuthAndLoadStoreLocations();
  }

  void _initializeDummyData() {
    // Data dummy berdasarkan area outlet yang dipilih
    switch (widget.areaOutlet['code']) {
      case 'JKT-CENT':
        _dummyStoreLocations = [
          {
            'id': '1',
            'name': 'Menteng Plaza',
            'address': 'Jl. Menteng Raya No. 25, Menteng, Jakarta Pusat',
            'status': 'active',
            'created_at': '2024-01-15',
            'area_code': 'JKT-CENT',
            'area_name': 'Jakarta Central',
          },
          {
            'id': '2',
            'name': 'Tanah Abang Center',
            'address': 'Jl. Tanah Abang I No. 15, Tanah Abang, Jakarta Pusat',
            'status': 'active',
            'created_at': '2024-01-16',
            'area_code': 'JKT-CENT',
            'area_name': 'Jakarta Central',
          },
          {
            'id': '3',
            'name': 'Gambir Station Mall',
            'address': 'Jl. Stasiun Gambir No. 8, Gambir, Jakarta Pusat',
            'status': 'active',
            'created_at': '2024-01-17',
            'area_code': 'JKT-CENT',
            'area_name': 'Jakarta Central',
          },
          {
            'id': '4',
            'name': 'Senen Market',
            'address': 'Jl. Senen Raya No. 45, Senen, Jakarta Pusat',
            'status': 'active',
            'created_at': '2024-01-18',
            'area_code': 'JKT-CENT',
            'area_name': 'Jakarta Central',
          },
          {
            'id': '5',
            'name': 'Cikini Plaza',
            'address': 'Jl. Cikini Raya No. 12, Cikini, Jakarta Pusat',
            'status': 'active',
            'created_at': '2024-01-19',
            'area_code': 'JKT-CENT',
            'area_name': 'Jakarta Central',
          },
          {
            'id': '6',
            'name': 'Kemayoran Center',
            'address': 'Jl. Kemayoran Gempol No. 30, Kemayoran, Jakarta Pusat',
            'status': 'active',
            'created_at': '2024-01-20',
            'area_code': 'JKT-CENT',
            'area_name': 'Jakarta Central',
          },
          {
            'id': '7',
            'name': 'Pasar Baru Mall',
            'address': 'Jl. Pasar Baru No. 22, Pasar Baru, Jakarta Pusat',
            'status': 'active',
            'created_at': '2024-01-21',
            'area_code': 'JKT-CENT',
            'area_name': 'Jakarta Central',
          },
          {
            'id': '8',
            'name': 'Mangga Dua Square',
            'address': 'Jl. Mangga Dua Raya No. 18, Mangga Dua, Jakarta Utara',
            'status': 'active',
            'created_at': '2024-01-22',
            'area_code': 'JKT-CENT',
            'area_name': 'Jakarta Central',
          },
          {
            'id': '9',
            'name': 'Kota Tua Heritage',
            'address': 'Jl. Taman Fatahillah No. 5, Kota Tua, Jakarta Barat',
            'status': 'active',
            'created_at': '2024-01-23',
            'area_code': 'JKT-CENT',
            'area_name': 'Jakarta Central',
          },
          {
            'id': '10',
            'name': 'Monas Park Mall',
            'address': 'Jl. Medan Merdeka No. 12, Gambir, Jakarta Pusat',
            'status': 'active',
            'created_at': '2024-01-24',
            'area_code': 'JKT-CENT',
            'area_name': 'Jakarta Central',
          },
          {
            'id': '11',
            'name': 'Thamrin Business Center',
            'address': 'Jl. M.H. Thamrin No. 28, Thamrin, Jakarta Pusat',
            'status': 'active',
            'created_at': '2024-01-25',
            'area_code': 'JKT-CENT',
            'area_name': 'Jakarta Central',
          },
          {
            'id': '12',
            'name': 'Sudirman Central Business District',
            'address': 'Jl. Jend. Sudirman No. 52, Sudirman, Jakarta Pusat',
            'status': 'active',
            'created_at': '2024-01-26',
            'area_code': 'JKT-CENT',
            'area_name': 'Jakarta Central',
          },
        ];
        break;
      case 'JKT-SOUTH':
        _dummyStoreLocations = [
          {
            'id': '13',
            'name': 'Blok M Plaza',
            'address': 'Jl. Bulungan No. 76, Blok M, Jakarta Selatan',
            'status': 'active',
            'created_at': '2024-01-27',
            'area_code': 'JKT-SOUTH',
            'area_name': 'Jakarta South',
          },
          {
            'id': '14',
            'name': 'Mall Taman Anggrek',
            'address': 'Jl. Letjen S. Parman No. 1, Grogol, Jakarta Barat',
            'status': 'active',
            'created_at': '2024-01-28',
            'area_code': 'JKT-SOUTH',
            'area_name': 'Jakarta South',
          },
          {
            'id': '15',
            'name': 'Central Park Mall',
            'address': 'Jl. Letjen S. Parman No. 28, Grogol, Jakarta Barat',
            'status': 'active',
            'created_at': '2024-01-29',
            'area_code': 'JKT-SOUTH',
            'area_name': 'Jakarta South',
          },
          {
            'id': '16',
            'name': 'Mall Kelapa Gading',
            'address':
                'Jl. Boulevard Kelapa Gading No. 1, Kelapa Gading, Jakarta Utara',
            'status': 'active',
            'created_at': '2024-01-30',
            'area_code': 'JKT-SOUTH',
            'area_name': 'Jakarta South',
          },
          {
            'id': '17',
            'name': 'Mall Artha Gading',
            'address':
                'Jl. Boulevard Artha Gading No. 1, Kelapa Gading, Jakarta Utara',
            'status': 'active',
            'created_at': '2024-01-31',
            'area_code': 'JKT-SOUTH',
            'area_name': 'Jakarta South',
          },
          {
            'id': '18',
            'name': 'Mall Taman Palem',
            'address': 'Jl. Outer Ring Road No. 45, Cengkareng, Jakarta Barat',
            'status': 'active',
            'created_at': '2024-02-01',
            'area_code': 'JKT-SOUTH',
            'area_name': 'Jakarta South',
          },
          {
            'id': '19',
            'name': 'Mall Puri Indah',
            'address': 'Jl. Puri Indah Raya No. 15, Kembangan, Jakarta Barat',
            'status': 'active',
            'created_at': '2024-02-02',
            'area_code': 'JKT-SOUTH',
            'area_name': 'Jakarta South',
          },
          {
            'id': '20',
            'name': 'Mall Taman Sari',
            'address': 'Jl. Taman Sari Raya No. 8, Taman Sari, Jakarta Barat',
            'status': 'active',
            'created_at': '2024-02-03',
            'area_code': 'JKT-SOUTH',
            'area_name': 'Jakarta South',
          },
        ];
        break;
      default:
        _dummyStoreLocations = [
          {
            'id': '1',
            'name': 'Sample Store',
            'address': 'Jl. Sample No. 1, Sample Area',
            'status': 'active',
            'created_at': '2024-01-15',
            'area_code': widget.areaOutlet['code'],
            'area_name': widget.areaOutlet['name'],
          },
        ];
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _checkAuthAndLoadStoreLocations() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final authToken = prefs.getString('auth_token');

      if (authToken == null) {
        setState(() {
          _errorMessage = 'Authentication required';
          _isLoading = false;
        });
        return;
      }

      await _loadStoreLocations();
    } catch (e) {
      setState(() {
        _errorMessage = 'Error checking authentication: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _loadStoreLocations() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Simulasi loading delay
      await Future.delayed(const Duration(seconds: 1));

      setState(() {
        _allStoreLocations = List.from(_dummyStoreLocations);
        _storeLocations = List.from(_dummyStoreLocations);
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to load store locations: $e';
        _isLoading = false;
      });
    }
  }

  void _handleSearch(String query) {
    setState(() {
      _searchQuery = query;
      _storeLocations = _getFilteredStoreLocations(_allStoreLocations);
    });
  }

  void _clearSearch() {
    setState(() {
      _searchQuery = '';
      _searchController.clear();
      _storeLocations = List.from(_allStoreLocations);
    });
  }

  List<Map<String, dynamic>> _getFilteredStoreLocations(
    List<Map<String, dynamic>> storeLocations,
  ) {
    if (_searchQuery.isEmpty) return storeLocations;

    return storeLocations.where((store) {
      final query = _searchQuery.toLowerCase();
      return store['name'].toString().toLowerCase().contains(query) ||
          store['address'].toString().toLowerCase().contains(query);
    }).toList();
  }

  void _showAddEditDialog({Map<String, dynamic>? storeLocation}) {
    showDialog(
      context: context,
      builder: (context) => OutletLocationDialog(
        outletLocation: storeLocation,
        areaOutlet: widget.areaOutlet,
        isEditing: storeLocation != null,
      ),
    ).then((result) {
      if (result != null) {
        if (storeLocation != null) {
          _updateStoreLocation(storeLocation['id'], result);
        } else {
          _createStoreLocation(result);
        }
      }
    });
  }

  void _createStoreLocation(Map<String, dynamic> data) {
    final newId = (_allStoreLocations.length + 1).toString();
    final newStoreLocation = {
      ...data,
      'id': newId,
      'status': 'active',
      'created_at': DateTime.now().toIso8601String().split('T')[0],
      'area_code': widget.areaOutlet['code'],
      'area_name': widget.areaOutlet['name'],
    };

    setState(() {
      _allStoreLocations.add(newStoreLocation);
      _storeLocations = _getFilteredStoreLocations(_allStoreLocations);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Store location "${data['name']}" created successfully'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _updateStoreLocation(String id, Map<String, dynamic> data) {
    final index = _allStoreLocations.indexWhere((store) => store['id'] == id);
    if (index != -1) {
      setState(() {
        _allStoreLocations[index] = {..._allStoreLocations[index], ...data};
        _storeLocations = _getFilteredStoreLocations(_allStoreLocations);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Store location "${data['name']}" updated successfully',
          ),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  void _viewStoreLocationDetails(Map<String, dynamic> storeLocation) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.store, color: const Color(0xFFE91E63), size: 24),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                storeLocation['name'] ?? 'N/A',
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
              _buildDetailRow('Name', storeLocation['name'] ?? 'N/A'),
              _buildDetailRow('Address', storeLocation['address'] ?? 'N/A'),
              _buildDetailRow('Status', storeLocation['status'] ?? 'N/A'),
              _buildDetailRow('Area', storeLocation['area_name'] ?? 'N/A'),
              _buildDetailRow(
                'Created At',
                storeLocation['created_at'] ?? 'N/A',
              ),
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
            onPressed: _loadStoreLocations,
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
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back),
                  tooltip: 'Back to Area Outlets',
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Store Locations',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF111827),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${widget.areaOutlet['name']} (${widget.areaOutlet['code']})',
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
                  label: const Text('Add New Store'),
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
                  onPressed: _loadStoreLocations,
                  icon: const Icon(Icons.refresh),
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
              isMobile: !Responsive.isDesktop(context),
            ),
          ),

          const SizedBox(height: 24),

          // Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: OutletLocationSearchBar(
              controller: _searchController,
              onChanged: _handleSearch,
              onClear: _clearSearch,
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
                      onRefresh: _loadStoreLocations,
                      child: _buildStoreLocationsList(
                        !Responsive.isDesktop(context),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStoreLocationsList(bool isMobile) {
    if (isMobile) {
      return ListView.builder(
        itemCount: _storeLocations.length,
        physics: const BouncingScrollPhysics(),
        itemBuilder: (context, index) {
          final storeLocation = _storeLocations[index];
          return MobileOutletLocationCard(
            outletLocation: storeLocation,
            onEdit: () => _showAddEditDialog(storeLocation: storeLocation),
            onViewDetails: () => _viewStoreLocationDetails(storeLocation),
          );
        },
      );
    } else {
      return DesktopStoreLocationTable(
        storeLocations: _storeLocations,
        onEdit: (storeLocation) =>
            _showAddEditDialog(storeLocation: storeLocation),
        onViewDetails: (storeLocation) =>
            _viewStoreLocationDetails(storeLocation),
        onAddNew: () => _showAddEditDialog(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (Responsive.isDesktop(context)) {
      return Scaffold(
        body: Row(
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
        ),
      );
    } else {
      return Scaffold(
        key: _scaffoldKey,
        drawer: const Sidebar(),
        body: Column(
          children: [
            TopNavBar(
              isMobile: true,
              showMenuButton: true,
              scaffoldKey: _scaffoldKey,
            ),
            Expanded(child: _buildContent()),
          ],
        ),
      );
    }
  }
}
