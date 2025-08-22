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

class OutletLocationsPage extends StatefulWidget {
  final Map<String, dynamic> areaOutlet;

  const OutletLocationsPage({super.key, required this.areaOutlet});

  @override
  State<OutletLocationsPage> createState() => _OutletLocationsPageState();
}

class _OutletLocationsPageState extends State<OutletLocationsPage> {
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _outletLocations = [];
  List<Map<String, dynamic>> _allOutletLocations = [];
  bool _isLoading = true;
  String? _errorMessage;
  Map<String, dynamic>? _userData;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Data dummy untuk outlet locations berdasarkan area
  late final List<Map<String, dynamic>> _dummyOutletLocations;

  @override
  void initState() {
    super.initState();
    _initializeDummyData();
    _checkAuthAndLoadOutletLocations();
  }

  void _initializeDummyData() {
    // Data dummy berdasarkan area outlet yang dipilih
    switch (widget.areaOutlet['code']) {
      case 'JKT-CENT':
        _dummyOutletLocations = [
          {
            'id': '1',
            'name': 'Menteng Plaza',
            'address': 'Jl. Menteng Raya No. 25, Menteng, Jakarta Pusat',
            'phone': '+62-21-1234-5678',
            'email': 'menteng@outlet.com',
            'manager': 'Budi Santoso',
            'status': 'active',
            'opening_hours': '08:00 - 22:00',
            'created_at': '2024-01-15',
            'area_code': 'JKT-CENT',
            'area_name': 'Jakarta Central',
          },
          {
            'id': '2',
            'name': 'Tanah Abang Center',
            'address': 'Jl. Tanah Abang I No. 15, Tanah Abang, Jakarta Pusat',
            'phone': '+62-21-1234-5679',
            'email': 'tanahabang@outlet.com',
            'manager': 'Siti Nurhaliza',
            'status': 'active',
            'opening_hours': '09:00 - 21:00',
            'created_at': '2024-01-16',
            'area_code': 'JKT-CENT',
            'area_name': 'Jakarta Central',
          },
          {
            'id': '3',
            'name': 'Gambir Station Mall',
            'address': 'Jl. Stasiun Gambir No. 8, Gambir, Jakarta Pusat',
            'phone': '+62-21-1234-5680',
            'email': 'gambir@outlet.com',
            'manager': 'Ahmad Rizki',
            'status': 'active',
            'opening_hours': '07:00 - 23:00',
            'created_at': '2024-01-17',
            'area_code': 'JKT-CENT',
            'area_name': 'Jakarta Central',
          },
          {
            'id': '4',
            'name': 'Senen Market',
            'address': 'Jl. Senen Raya No. 45, Senen, Jakarta Pusat',
            'phone': '+62-21-1234-5681',
            'email': 'senen@outlet.com',
            'manager': 'Rina Marlina',
            'status': 'active',
            'opening_hours': '08:30 - 21:30',
            'created_at': '2024-01-18',
            'area_code': 'JKT-CENT',
            'area_name': 'Jakarta Central',
          },
          {
            'id': '5',
            'name': 'Cikini Plaza',
            'address': 'Jl. Cikini Raya No. 12, Cikini, Jakarta Pusat',
            'phone': '+62-21-1234-5682',
            'email': 'cikini@outlet.com',
            'manager': 'Dewi Sartika',
            'status': 'active',
            'opening_hours': '09:00 - 22:00',
            'created_at': '2024-01-19',
            'area_code': 'JKT-CENT',
            'area_name': 'Jakarta Central',
          },
          {
            'id': '6',
            'name': 'Kemayoran Center',
            'address': 'Jl. Kemayoran Gempol No. 30, Kemayoran, Jakarta Pusat',
            'phone': '+62-21-1234-5683',
            'email': 'kemayoran@outlet.com',
            'manager': 'Rudi Hartono',
            'status': 'active',
            'opening_hours': '08:00 - 21:00',
            'created_at': '2024-01-20',
            'area_code': 'JKT-CENT',
            'area_name': 'Jakarta Central',
          },
          {
            'id': '7',
            'name': 'Pasar Baru Mall',
            'address': 'Jl. Pasar Baru No. 22, Pasar Baru, Jakarta Pusat',
            'phone': '+62-21-1234-5684',
            'email': 'pasar baru@outlet.com',
            'manager': 'Wayan Suteja',
            'status': 'active',
            'opening_hours': '09:30 - 21:30',
            'created_at': '2024-01-21',
            'area_code': 'JKT-CENT',
            'area_name': 'Jakarta Central',
          },
          {
            'id': '8',
            'name': 'Mangga Dua Square',
            'address': 'Jl. Mangga Dua Raya No. 18, Mangga Dua, Jakarta Utara',
            'phone': '+62-21-1234-5685',
            'email': 'mangga dua@outlet.com',
            'manager': 'Budi Santoso',
            'status': 'active',
            'opening_hours': '08:00 - 22:00',
            'created_at': '2024-01-22',
            'area_code': 'JKT-CENT',
            'area_name': 'Jakarta Central',
          },
          {
            'id': '9',
            'name': 'Kota Tua Heritage',
            'address': 'Jl. Taman Fatahillah No. 5, Kota Tua, Jakarta Barat',
            'phone': '+62-21-1234-5686',
            'email': 'kotatua@outlet.com',
            'manager': 'Siti Nurhaliza',
            'status': 'active',
            'opening_hours': '10:00 - 20:00',
            'created_at': '2024-01-23',
            'area_code': 'JKT-CENT',
            'area_name': 'Jakarta Central',
          },
          {
            'id': '10',
            'name': 'Monas Park Mall',
            'address': 'Jl. Medan Merdeka No. 12, Gambir, Jakarta Pusat',
            'phone': '+62-21-1234-5687',
            'email': 'monas@outlet.com',
            'manager': 'Ahmad Rizki',
            'status': 'active',
            'opening_hours': '08:00 - 23:00',
            'created_at': '2024-01-24',
            'area_code': 'JKT-CENT',
            'area_name': 'Jakarta Central',
          },
          {
            'id': '11',
            'name': 'Thamrin Business Center',
            'address': 'Jl. M.H. Thamrin No. 28, Thamrin, Jakarta Pusat',
            'phone': '+62-21-1234-5688',
            'email': 'thamrin@outlet.com',
            'manager': 'Rina Marlina',
            'status': 'active',
            'opening_hours': '07:30 - 22:30',
            'created_at': '2024-01-25',
            'area_code': 'JKT-CENT',
            'area_name': 'Jakarta Central',
          },
          {
            'id': '12',
            'name': 'Sudirman Central Business District',
            'address': 'Jl. Jend. Sudirman No. 52, Sudirman, Jakarta Pusat',
            'phone': '+62-21-1234-5689',
            'email': 'sudirman@outlet.com',
            'manager': 'Dewi Sartika',
            'status': 'active',
            'opening_hours': '08:00 - 23:00',
            'created_at': '2024-01-26',
            'area_code': 'JKT-CENT',
            'area_name': 'Jakarta Central',
          },
        ];
        break;
      case 'JKT-SOUTH':
        _dummyOutletLocations = [
          {
            'id': '13',
            'name': 'Blok M Plaza',
            'address': 'Jl. Bulungan No. 76, Blok M, Jakarta Selatan',
            'phone': '+62-21-1234-5690',
            'email': 'blokm@outlet.com',
            'manager': 'Siti Nurhaliza',
            'status': 'active',
            'opening_hours': '09:00 - 22:00',
            'created_at': '2024-01-27',
            'area_code': 'JKT-SOUTH',
            'area_name': 'Jakarta South',
          },
          {
            'id': '14',
            'name': 'Mall Taman Anggrek',
            'address': 'Jl. Letjen S. Parman No. 1, Grogol, Jakarta Barat',
            'phone': '+62-21-1234-5691',
            'email': 'tamananggrek@outlet.com',
            'manager': 'Budi Santoso',
            'status': 'active',
            'opening_hours': '08:00 - 23:00',
            'created_at': '2024-01-28',
            'area_code': 'JKT-SOUTH',
            'area_name': 'Jakarta South',
          },
          {
            'id': '15',
            'name': 'Central Park Mall',
            'address': 'Jl. Letjen S. Parman No. 28, Grogol, Jakarta Barat',
            'phone': '+62-21-1234-5692',
            'email': 'centralpark@outlet.com',
            'manager': 'Ahmad Rizki',
            'status': 'active',
            'opening_hours': '08:00 - 23:00',
            'created_at': '2024-01-29',
            'area_code': 'JKT-SOUTH',
            'area_name': 'Jakarta South',
          },
          {
            'id': '16',
            'name': 'Mall Kelapa Gading',
            'address':
                'Jl. Boulevard Kelapa Gading No. 1, Kelapa Gading, Jakarta Utara',
            'phone': '+62-21-1234-5693',
            'email': 'kelapagading@outlet.com',
            'manager': 'Rina Marlina',
            'status': 'active',
            'opening_hours': '09:00 - 22:00',
            'created_at': '2024-01-30',
            'area_code': 'JKT-SOUTH',
            'area_name': 'Jakarta South',
          },
          {
            'id': '17',
            'name': 'Mall Artha Gading',
            'address':
                'Jl. Boulevard Artha Gading No. 1, Kelapa Gading, Jakarta Utara',
            'phone': '+62-21-1234-5694',
            'email': 'arthagading@outlet.com',
            'manager': 'Dewi Sartika',
            'status': 'active',
            'opening_hours': '09:00 - 22:00',
            'created_at': '2024-01-31',
            'area_code': 'JKT-SOUTH',
            'area_name': 'Jakarta South',
          },
          {
            'id': '18',
            'name': 'Mall Taman Palem',
            'address': 'Jl. Outer Ring Road No. 45, Cengkareng, Jakarta Barat',
            'phone': '+62-21-1234-5695',
            'email': 'tamanpalem@outlet.com',
            'manager': 'Rudi Hartono',
            'status': 'active',
            'opening_hours': '08:00 - 21:00',
            'created_at': '2024-02-01',
            'area_code': 'JKT-SOUTH',
            'area_name': 'Jakarta South',
          },
          {
            'id': '19',
            'name': 'Mall Puri Indah',
            'address': 'Jl. Puri Indah Raya No. 15, Kembangan, Jakarta Barat',
            'phone': '+62-21-1234-5696',
            'email': 'puriindah@outlet.com',
            'manager': 'Wayan Suteja',
            'status': 'active',
            'opening_hours': '09:00 - 22:00',
            'created_at': '2024-02-02',
            'area_code': 'JKT-SOUTH',
            'area_name': 'Jakarta South',
          },
          {
            'id': '20',
            'name': 'Mall Taman Sari',
            'address': 'Jl. Taman Sari Raya No. 8, Taman Sari, Jakarta Barat',
            'phone': '+62-21-1234-5697',
            'email': 'tamansari@outlet.com',
            'manager': 'Budi Santoso',
            'status': 'active',
            'opening_hours': '08:30 - 21:30',
            'created_at': '2024-02-03',
            'area_code': 'JKT-SOUTH',
            'area_name': 'Jakarta South',
          },
        ];
        break;
      default:
        _dummyOutletLocations = [
          {
            'id': '1',
            'name': 'Sample Outlet',
            'address': 'Jl. Sample No. 1, Sample Area',
            'phone': '+62-21-1234-5000',
            'email': 'sample@outlet.com',
            'manager': 'Sample Manager',
            'status': 'active',
            'opening_hours': '08:00 - 22:00',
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

  Future<void> _checkAuthAndLoadOutletLocations() async {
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

      await _loadOutletLocations();
    } catch (e) {
      setState(() {
        _errorMessage = 'Error checking authentication: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _loadOutletLocations() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Simulasi loading delay
      await Future.delayed(const Duration(seconds: 1));

      setState(() {
        _allOutletLocations = List.from(_dummyOutletLocations);
        _outletLocations = List.from(_dummyOutletLocations);
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to load outlet locations: $e';
        _isLoading = false;
      });
    }
  }

  void _handleSearch(String query) {
    setState(() {
      _searchQuery = query;
      _outletLocations = _getFilteredOutletLocations(_allOutletLocations);
    });
  }

  void _clearSearch() {
    setState(() {
      _searchQuery = '';
      _searchController.clear();
      _outletLocations = List.from(_allOutletLocations);
    });
  }

  List<Map<String, dynamic>> _getFilteredOutletLocations(
    List<Map<String, dynamic>> outletLocations,
  ) {
    if (_searchQuery.isEmpty) return outletLocations;

    return outletLocations.where((outlet) {
      final query = _searchQuery.toLowerCase();
      return outlet['name'].toString().toLowerCase().contains(query) ||
          outlet['address'].toString().toLowerCase().contains(query) ||
          outlet['manager'].toString().toLowerCase().contains(query) ||
          outlet['phone'].toString().toLowerCase().contains(query) ||
          outlet['email'].toString().toLowerCase().contains(query);
    }).toList();
  }

  void _showAddEditDialog({Map<String, dynamic>? outletLocation}) {
    showDialog(
      context: context,
      builder: (context) => OutletLocationDialog(
        outletLocation: outletLocation,
        areaOutlet: widget.areaOutlet,
        isEditing: outletLocation != null,
      ),
    ).then((result) {
      if (result != null) {
        if (outletLocation != null) {
          _updateOutletLocation(outletLocation['id'], result);
        } else {
          _createOutletLocation(result);
        }
      }
    });
  }

  void _createOutletLocation(Map<String, dynamic> data) {
    final newId = (_allOutletLocations.length + 1).toString();
    final newOutletLocation = {
      ...data,
      'id': newId,
      'status': 'active',
      'created_at': DateTime.now().toIso8601String().split('T')[0],
      'area_code': widget.areaOutlet['code'],
      'area_name': widget.areaOutlet['name'],
    };

    setState(() {
      _allOutletLocations.add(newOutletLocation);
      _outletLocations = _getFilteredOutletLocations(_allOutletLocations);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Outlet location "${data['name']}" created successfully'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _updateOutletLocation(String id, Map<String, dynamic> data) {
    final index = _allOutletLocations.indexWhere(
      (outlet) => outlet['id'] == id,
    );
    if (index != -1) {
      setState(() {
        _allOutletLocations[index] = {..._allOutletLocations[index], ...data};
        _outletLocations = _getFilteredOutletLocations(_allOutletLocations);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Outlet location "${data['name']}" updated successfully',
          ),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  void _viewOutletLocationDetails(Map<String, dynamic> outletLocation) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.store, color: const Color(0xFFE91E63), size: 24),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                outletLocation['name'] ?? 'N/A',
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
              _buildDetailRow('Name', outletLocation['name'] ?? 'N/A'),
              _buildDetailRow('Address', outletLocation['address'] ?? 'N/A'),
              _buildDetailRow('Phone', outletLocation['phone'] ?? 'N/A'),
              _buildDetailRow('Email', outletLocation['email'] ?? 'N/A'),
              _buildDetailRow('Manager', outletLocation['manager'] ?? 'N/A'),
              _buildDetailRow('Status', outletLocation['status'] ?? 'N/A'),
              _buildDetailRow(
                'Opening Hours',
                outletLocation['opening_hours'] ?? 'N/A',
              ),
              _buildDetailRow('Area', outletLocation['area_name'] ?? 'N/A'),
              _buildDetailRow(
                'Created At',
                outletLocation['created_at'] ?? 'N/A',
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
            onPressed: _loadOutletLocations,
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
                        'Outlet Locations',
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
                  onPressed: _loadOutletLocations,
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
              totalOutlets: _allOutletLocations.length,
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
                      onRefresh: _loadOutletLocations,
                      child: _buildOutletLocationsList(
                        !Responsive.isDesktop(context),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOutletLocationsList(bool isMobile) {
    if (isMobile) {
      return ListView.builder(
        itemCount: _outletLocations.length,
        physics: const BouncingScrollPhysics(),
        itemBuilder: (context, index) {
          final outletLocation = _outletLocations[index];
          return MobileOutletLocationCard(
            outletLocation: outletLocation,
            onEdit: () => _showAddEditDialog(outletLocation: outletLocation),
            onViewDetails: () => _viewOutletLocationDetails(outletLocation),
          );
        },
      );
    } else {
      return DesktopOutletLocationTable(
        outletLocations: _outletLocations,
        onEdit: (outletLocation) =>
            _showAddEditDialog(outletLocation: outletLocation),
        onViewDetails: (outletLocation) =>
            _viewOutletLocationDetails(outletLocation),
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
