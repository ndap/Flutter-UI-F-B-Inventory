import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../widgets/dashboard/sidebarguest.dart';
import '../../../widgets/dashboard/top_nav_bar.dart';
import '../../../services/auth_service.dart';

class GuestDashboardPage extends StatefulWidget {
  const GuestDashboardPage({super.key});

  @override
  State<GuestDashboardPage> createState() => _GuestDashboardPageState();
}

class _GuestDashboardPageState extends State<GuestDashboardPage>
    with TickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  // Auth integration
  final AuthService _authService = AuthService();
  Map<String, dynamic>? _userData;
  String _userStatus = 'pending';
  bool _isLoading = true;
  bool _isLoggedIn = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();

    // Load user data on init
    _loadUserData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Check if user is logged in
      final isLoggedIn = await AuthService.isLoggedIn();

      if (isLoggedIn) {
        // Get user data from API
        final result = await _authService.getUser();

        if (result['success'] == true && result['data'] != null) {
          setState(() {
            _userData = result['data'];
            _userStatus = result['data']['user_status'] ?? 'pending';
            _isLoggedIn = true;
          });
        } else {
          // Fallback to local data
          await _loadLocalUserData();
        }
      } else {
        // Try to load local data
        await _loadLocalUserData();
      }
    } catch (e) {
      debugPrint('Error loading user data: $e');
      await _loadLocalUserData();
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _loadLocalUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userString = prefs.getString('user');

      if (userString != null) {
        final userData = json.decode(userString);
        setState(() {
          _userData = userData;
          _userStatus = userData['user_status'] ?? 'pending';
          _isLoggedIn = true;
        });
      }
    } catch (e) {
      debugPrint('Error loading local user data: $e');
    }
  }

  String _getUserName() {
    if (_userData == null) return 'Guest User';

    // Check from API response structure
    if (_userData!['full_name'] != null &&
        (_userData!['full_name'] as String).isNotEmpty) {
      return _userData!['full_name'];
    }

    // Check from nested data if exists
    if (_userData!['data'] != null && _userData!['data']['full_name'] != null) {
      return _userData!['data']['full_name'];
    }

    // Fallback to name field if exists
    if (_userData!['name'] != null &&
        (_userData!['name'] as String).isNotEmpty) {
      return _userData!['name'];
    }

    return 'Guest User';
  }

  String _getUserPosition() {
    if (_userData == null) return 'Guest';

    if (_userData!['position'] != null) {
      return _userData!['position'];
    }

    if (_userData!['data'] != null && _userData!['data']['position'] != null) {
      return _userData!['data']['position'];
    }

    return 'Guest';
  }

  String _getStoreLocation() {
    if (_userData == null) return '';

    // Check store_location from API response
    if (_userData!['store_location'] != null) {
      if (_userData!['store_location'] is Map) {
        final storeLocationObj =
            _userData!['store_location'] as Map<String, dynamic>;
        if (storeLocationObj['store_name'] != null) {
          return storeLocationObj['store_name'] as String;
        }
      } else if (_userData!['store_location'] is String) {
        return _userData!['store_location'] as String;
      }
    }

    // Check from nested data if exists
    if (_userData!['data'] != null &&
        _userData!['data']['store_location'] != null) {
      if (_userData!['data']['store_location'] is Map) {
        final storeLocationObj =
            _userData!['data']['store_location'] as Map<String, dynamic>;
        if (storeLocationObj['store_name'] != null) {
          return storeLocationObj['store_name'] as String;
        }
      } else if (_userData!['data']['store_location'] is String) {
        return _userData!['data']['store_location'] as String;
      }
    }

    return '';
  }

  String _getUserArea() {
    if (_userData == null) return '';

    if (_userData!['area'] != null) {
      return _userData!['area'];
    }

    if (_userData!['data'] != null && _userData!['data']['area'] != null) {
      return _userData!['data']['area'];
    }

    return '';
  }

  String _getUserEmail() {
    if (_userData == null) return '';

    if (_userData!['email'] != null) {
      return _userData!['email'];
    }

    if (_userData!['data'] != null && _userData!['data']['email'] != null) {
      return _userData!['data']['email'];
    }

    return '';
  }

  String _getUserPhone() {
    if (_userData == null) return '';

    if (_userData!['phone'] != null) {
      return _userData!['phone'];
    }

    if (_userData!['data'] != null && _userData!['data']['phone'] != null) {
      return _userData!['data']['phone'];
    }

    return '';
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        bool isDesktop = constraints.maxWidth > 1024;
        bool isMobile = constraints.maxWidth <= 768;
        bool showSidebar = isDesktop;

        return Scaffold(
          key: _scaffoldKey,
          backgroundColor: const Color(0xFFF5F5F5),
          drawer: !showSidebar ? const SidebarGuest() : null,
          body: SafeArea(
            child: Row(
              children: [
                // Sidebar - only show on desktop
                if (showSidebar)
                  const SidebarGuest(currentRoute: '/guest_dashboard'),

                // Main Content
                Expanded(
                  child: Column(
                    children: [
                      // Top Navigation Bar
                      TopNavBar(
                        isMobile: !showSidebar,
                        scaffoldKey: _scaffoldKey,
                        showMenuButton: !showSidebar,
                        searchController: _searchController,
                        userData: _userData,
                        userName: _getUserName(),
                        userInitials: _getInitials(_getUserName()),
                      ),

                      // Dashboard Content
                      Expanded(
                        child: RefreshIndicator(
                          onRefresh: _loadUserData,
                          color: const Color(0xFFE91E63),
                          child: _isLoading
                              ? _buildLoadingState()
                              : SingleChildScrollView(
                                  padding: EdgeInsets.all(isMobile ? 20 : 24),
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  child: FadeTransition(
                                    opacity: _fadeAnimation,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        // Dashboard Title
                                        isMobile
                                            ? _buildMobileDashboardHeader()
                                            : _buildDesktopDashboardHeader(),
                                        SizedBox(height: isMobile ? 32 : 24),

                                        // User Profile Section
                                        _buildUserProfileSection(isMobile),
                                        const SizedBox(height: 32),

                                        // Status Section
                                        _buildStatusSection(isMobile),
                                        const SizedBox(height: 32),

                                        // Features Section
                                        _buildFeaturesSection(isMobile),
                                      ],
                                    ),
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFE91E63)),
          ),
          SizedBox(height: 16),
          Text(
            'Memuat data pengguna...',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  // Enhanced mobile dashboard header
  Widget _buildMobileDashboardHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [const Color(0xFFE91E63), const Color(0xFFD23F8D)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFE91E63).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isLoggedIn ? 'Selamat Datang!' : 'Selamat Datang!',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _isLoggedIn ? 'User Dashboard' : 'Guest Dashboard',
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Today, ${_getCurrentDate()}',
                  style: const TextStyle(fontSize: 14, color: Colors.white70),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              _isLoggedIn ? Icons.person : Icons.person_outline,
              color: Colors.white,
              size: 32,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopDashboardHeader() {
    return Row(
      children: [
        Expanded(
          child: Text(
            _isLoggedIn ? 'User Dashboard' : 'Guest Dashboard',
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Color(0xFF333333),
            ),
          ),
        ),
        if (_isLoggedIn) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: _getStatusColor().withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _getStatusColor().withOpacity(0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(_getStatusIcon(), color: _getStatusColor(), size: 16),
                const SizedBox(width: 8),
                Text(
                  _getStatusText(),
                  style: TextStyle(
                    color: _getStatusColor(),
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  // User profile section
  Widget _buildUserProfileSection(bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 20 : 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFE91E63).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _isLoggedIn ? Icons.person : Icons.person_outline,
                  color: const Color(0xFFE91E63),
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _isLoggedIn
                          ? 'Profil Pengguna'
                          : 'Selamat Datang di HAUS Inventory',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _isLoggedIn
                          ? 'Informasi akun dan status pengguna'
                          : 'Anda sedang menggunakan akun guest',
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
            ],
          ),

          if (_isLoggedIn) ...[
            const SizedBox(height: 24),
            _buildUserInfoGrid(isMobile),
          ],
        ],
      ),
    );
  }

  Widget _buildUserInfoGrid(bool isMobile) {
    final userInfo = [
      {'label': 'Nama Lengkap', 'value': _getUserName(), 'icon': Icons.person},
      {'label': 'Posisi', 'value': _getUserPosition(), 'icon': Icons.work},
      {'label': 'Email', 'value': _getUserEmail(), 'icon': Icons.email},
      {'label': 'Telepon', 'value': _getUserPhone(), 'icon': Icons.phone},
    ];

    // Add store location or area based on position
    if (_getUserPosition() == 'User Outlet' && _getStoreLocation().isNotEmpty) {
      userInfo.add({
        'label': 'Lokasi Toko',
        'value': _getStoreLocation(),
        'icon': Icons.store,
      });
    } else if (_getUserPosition() == 'Area Manager' &&
        _getUserArea().isNotEmpty) {
      userInfo.add({
        'label': 'Area',
        'value': _getUserArea(),
        'icon': Icons.location_on,
      });
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isMobile ? 1 : 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: isMobile ? 4 : 3,
      ),
      itemCount: userInfo.length,
      itemBuilder: (context, index) {
        final info = userInfo[index];
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    info['icon'] as IconData,
                    color: const Color(0xFFE91E63),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    info['label'] as String,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                info['value'] as String,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1E293B),
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        );
      },
    );
  }

  // Status section
  Widget _buildStatusSection(bool isMobile) {
    if (!_isLoggedIn) {
      return _buildGuestInfoSection(isMobile);
    }

    return Container(
      padding: EdgeInsets.all(isMobile ? 20 : 24),
      decoration: BoxDecoration(
        color: _getStatusColor().withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _getStatusColor().withOpacity(0.3), width: 1),
        boxShadow: [
          BoxShadow(
            color: _getStatusColor().withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _getStatusColor().withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(_getStatusIcon(), color: _getStatusColor(), size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _getStatusTitle(),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: _getStatusColor(),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _getStatusDescription(),
                  style: TextStyle(
                    fontSize: 14,
                    color: _getStatusColor().withOpacity(0.8),
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGuestInfoSection(bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 20 : 24),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF3C7),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFF59E0B).withOpacity(0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFF59E0B).withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF59E0B).withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.info_outline,
              color: Color(0xFFD97706),
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Akun Guest',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF92400E),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Anda sedang menggunakan akun guest. Silakan login untuk mengakses fitur lengkap aplikasi.',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF92400E),
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Features section
  Widget _buildFeaturesSection(bool isMobile) {
    if (!_isLoggedIn) {
      return const SizedBox.shrink(); // Hide features section for guest users
    }

    return Container(
      padding: EdgeInsets.all(isMobile ? 20 : 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.featured_play_list,
                  color: Color(0xFF10B981),
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Fitur yang Tersedia',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _userStatus == 'approved'
                          ? 'Fitur lengkap berdasarkan posisi dan akses Anda'
                          : 'Fitur akan tersedia setelah akun disetujui',
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),
          _buildFeaturesGrid(isMobile),
        ],
      ),
    );
  }

  Widget _buildFeaturesGrid(bool isMobile) {
    List<Map<String, dynamic>> features = [];

    if (_userStatus == 'approved') {
      // Add features based on user position
      if (_getUserPosition() == 'User Outlet') {
        features = [
          {
            'name': 'Inventory Management',
            'icon': Icons.inventory,
            'available': true,
          },
          {'name': 'Stock Opname', 'icon': Icons.assessment, 'available': true},
          {
            'name': 'Transfer Stock',
            'icon': Icons.swap_horiz,
            'available': true,
          },
          {
            'name': 'Material Request',
            'icon': Icons.request_page,
            'available': true,
          },
          {'name': 'Reports', 'icon': Icons.analytics, 'available': true},
        ];
      } else if (_getUserPosition() == 'Area Manager') {
        features = [
          {'name': 'Area Overview', 'icon': Icons.map, 'available': true},
          {'name': 'Outlet Management', 'icon': Icons.store, 'available': true},
          {
            'name': 'Regional Reports',
            'icon': Icons.analytics,
            'available': true,
          },
          {'name': 'User Management', 'icon': Icons.people, 'available': true},
        ];
      } else {
        features = [
          {
            'name': 'Dashboard Overview',
            'icon': Icons.dashboard,
            'available': true,
          },
          {
            'name': 'System Reports',
            'icon': Icons.analytics,
            'available': true,
          },
          {'name': 'User Management', 'icon': Icons.people, 'available': true},
        ];
      }
    } else {
      features = [
        {'name': 'View Profile', 'icon': Icons.person, 'available': true},
        {'name': 'Update Profile', 'icon': Icons.edit, 'available': false},
        {
          'name': 'Inventory Access',
          'icon': Icons.inventory,
          'available': false,
        },
        {'name': 'Reports Access', 'icon': Icons.analytics, 'available': false},
      ];
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isMobile ? 2 : 3,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: isMobile ? 1.2 : 1.5,
      ),
      itemCount: features.length,
      itemBuilder: (context, index) {
        final feature = features[index];
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: feature['available'] ? Colors.green[50] : Colors.grey[100],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: feature['available']
                  ? Colors.green.shade200
                  : Colors.grey.shade300,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                feature['icon'] as IconData,
                color: feature['available']
                    ? Colors.green[600]
                    : Colors.grey[400],
                size: 32,
              ),
              const SizedBox(height: 12),
              Text(
                feature['name'] as String,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: feature['available']
                      ? Colors.green[800]
                      : Colors.grey[600],
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: feature['available']
                      ? Colors.green[100]
                      : Colors.grey[200],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  feature['available'] ? 'Tersedia' : 'Tidak Tersedia',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: feature['available']
                        ? Colors.green[700]
                        : Colors.grey[600],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // Helper methods for status
  Color _getStatusColor() {
    switch (_userStatus) {
      case 'approved':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon() {
    switch (_userStatus) {
      case 'approved':
        return Icons.check_circle;
      case 'pending':
        return Icons.pending;
      case 'rejected':
        return Icons.cancel;
      default:
        return Icons.help;
    }
  }

  String _getStatusText() {
    switch (_userStatus) {
      case 'approved':
        return 'Disetujui';
      case 'pending':
        return 'Menunggu';
      case 'rejected':
        return 'Ditolak';
      default:
        return 'Unknown';
    }
  }

  String _getStatusTitle() {
    switch (_userStatus) {
      case 'approved':
        return 'Akun Disetujui';
      case 'pending':
        return 'Status Akun Pending';
      case 'rejected':
        return 'Akun Ditolak';
      default:
        return 'Status Akun';
    }
  }

  String _getStatusDescription() {
    switch (_userStatus) {
      case 'approved':
        return 'Selamat! Akun Anda telah disetujui. Anda dapat mengakses semua fitur yang tersedia sesuai dengan posisi dan akses yang diberikan.';
      case 'pending':
        return 'Akun Anda saat ini berstatus pending. Mohon menunggu hingga proses persetujuan selesai dilakukan oleh admin.';
      case 'rejected':
        return 'Akun Anda ditolak. Silakan hubungi admin untuk informasi lebih lanjut atau daftar ulang dengan data yang benar.';
      default:
        return 'Status akun tidak diketahui. Silakan hubungi admin untuk bantuan.';
    }
  }

  String _getCurrentDate() {
    final now = DateTime.now();
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${now.day} ${months[now.month - 1]} ${now.year}';
  }

  String _getInitials(String name) {
    if (name.isEmpty) return '';
    final words = name.split(' ');
    if (words.length == 1) {
      return words[0][0].toUpperCase();
    } else if (words.length > 1) {
      return '${words[0][0].toUpperCase()}${words[1][0].toUpperCase()}';
    }
    return '';
  }
}
