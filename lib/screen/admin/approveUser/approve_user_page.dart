import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../widgets/sidebar.dart';
import '../../../widgets/top_nav_bar.dart';
import '../../../services/user_service.dart';
import '../../../models/user.dart';
import '../../../config/theme_config.dart';
import 'widgets/user_stats_cards.dart';
import 'widgets/user_search_bar.dart';
import 'widgets/user_tab_bar.dart';
import 'widgets/desktop_user_row.dart';
import 'widgets/status_chip.dart';
import 'widgets/user_detail_dialog.dart';

class ApproveUserPage extends StatefulWidget {
  const ApproveUserPage({super.key});

  @override
  State<ApproveUserPage> createState() => _ApproveUserPageState();
}

class _ApproveUserPageState extends State<ApproveUserPage>
    with SingleTickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  final ValueNotifier<String> _searchNotifier = ValueNotifier<String>('');
  late TabController _tabController;
  List<Map<String, dynamic>> _pendingUsers = [];
  List<Map<String, dynamic>> _approvedUsers = [];
  List<Map<String, dynamic>> _inactiveUsers = [];
  List<User> _users = [];
  bool _isLoading = true;
  String? _errorMessage;
  Map<String, dynamic>? _userData;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 3,
      vsync: this,
      animationDuration: const Duration(milliseconds: 200), // Faster animation
    );
    _checkAuthAndLoadUsers();
  }

  Future<void> _checkAuthAndLoadUsers() async {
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

    await Future.wait([_loadUserData(), _loadUsers()]);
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

  Future<void> _loadUsers() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await UserService.getAllUsers();

      if (result['success']) {
        final List<dynamic> usersData = result['data'] ?? [];
        _users = usersData.map((userData) => User.fromJson(userData)).toList();
        _initializeUsers();
      } else {
        _errorMessage = result['message'] ?? 'Failed to load users';
      }
    } catch (e) {
      _errorMessage = 'Error loading users: ${e.toString()}';
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _initializeUsers() {
    final userDisplayMaps = _users.map((user) => user.toDisplayMap()).toList();

    // Pending: User yang baru register (status = 'pending')
    _pendingUsers = userDisplayMaps
        .where((user) => user['status'] == 'pending')
        .toList();

    // Approved: User yang sudah di-approve dan aktif (status = 'approved')
    _approvedUsers = userDisplayMaps
        .where((user) => user['status'] == 'approved')
        .toList();

    // Inactive: User yang pernah di-approve tapi dinonaktifkan (status = 'inactive')
    _inactiveUsers = userDisplayMaps
        .where((user) => user['status'] == 'inactive')
        .toList();
  }

  List<Map<String, dynamic>> _getFilteredUsers(
    List<Map<String, dynamic>> users,
  ) {
    if (_searchQuery.isEmpty) return users;

    return users.where((user) {
      return user['name'].toString().toLowerCase().contains(
            _searchQuery.toLowerCase(),
          ) ||
          user['email'].toString().toLowerCase().contains(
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
            'Error Loading Users',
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
            onPressed: _loadUsers,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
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
    super.build(context);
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
                  scaffoldKey: _scaffoldKey,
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
      child: SingleChildScrollView(
        physics:
            const ClampingScrollPhysics(), // Changed from BouncingScrollPhysics
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(Icons.arrow_back, color: AppTheme.primaryColor),
                ),
                const SizedBox(width: 8),
                const Text(
                  'Approve User',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                IconButton(
                  onPressed: _isLoading ? null : _loadUsers,
                  icon: Icon(Icons.refresh, color: AppTheme.primaryColor),
                  tooltip: 'Refresh',
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Search Bar
            UserSearchBar(
              controller: _searchController,
              onChanged: (value) {
                _searchQuery = value;
                _searchNotifier.value = value;
              },
            ),
            const SizedBox(height: 24),

            // Stats Cards - Memoized to prevent unnecessary rebuilds
            RepaintBoundary(child: _buildMemoizedStatsCards()),
            const SizedBox(height: 24),

            // Tab Bar - Memoized to prevent unnecessary rebuilds
            RepaintBoundary(child: _buildMemoizedTabBar()),
            const SizedBox(height: 16),

            // Users Table
            SizedBox(
              height:
                  MediaQuery.of(context).size.height *
                  0.5, // Reduced height for better scrolling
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
                      onRefresh: _loadUsers,
                      color: AppTheme.primaryColor,
                      child: TabBarView(
                        controller: _tabController,
                        physics:
                            const NeverScrollableScrollPhysics(), // Disable scroll physics for better touchpad performance
                        children: [
                          RepaintBoundary(
                            child: ValueListenableBuilder<String>(
                              valueListenable: _searchNotifier,
                              builder: (context, searchValue, child) {
                                return _buildUsersList(_pendingUsers);
                              },
                            ),
                          ),
                          RepaintBoundary(
                            child: ValueListenableBuilder<String>(
                              valueListenable: _searchNotifier,
                              builder: (context, searchValue, child) {
                                return _buildUsersList(_approvedUsers);
                              },
                            ),
                          ),
                          RepaintBoundary(
                            child: ValueListenableBuilder<String>(
                              valueListenable: _searchNotifier,
                              builder: (context, searchValue, child) {
                                return _buildUsersList(_inactiveUsers);
                              },
                            ),
                          ),
                        ],
                      ),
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

  // Memoized widgets to prevent unnecessary rebuilds
  Widget _buildMemoizedStatsCards() {
    return UserStatsCards(
      totalCount: _users.length,
      pendingCount: _pendingUsers.length,
      approvedCount: _approvedUsers.length,
      inactiveCount: _inactiveUsers.length,
    );
  }

  Widget _buildMemoizedTabBar() {
    return UserTabBar(
      tabController: _tabController,
      pendingCount: _pendingUsers.length,
      approvedCount: _approvedUsers.length,
      inactiveCount: _inactiveUsers.length,
    );
  }

  Widget _buildUsersList(List<Map<String, dynamic>> users) {
    final filteredUsers = _getFilteredUsers(users);

    if (filteredUsers.isEmpty) {
      return const Center(
        child: Text(
          'No users found',
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      );
    }

    return _buildDesktopUsersTable(filteredUsers);
  }

  Widget _buildDesktopUsersTable(List<Map<String, dynamic>> users) {
    return Card(
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      color: Colors.white,
      child: Column(
        children: [
          // Table Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Color(0xFFF9FAFB),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(8),
                topRight: Radius.circular(8),
              ),
            ),
            child: const Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Text(
                    'User',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    'Contact',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Position',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Outlet',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Text(
                    'Status',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Actions',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
          // Table Body
          Expanded(
            child: ListView.builder(
              itemCount: users.length,
              physics:
                  const BouncingScrollPhysics(), // Use BouncingScrollPhysics for better touchpad feel
              padding: EdgeInsets.zero,
              cacheExtent: 500, // Increased cache extent for better performance
              addAutomaticKeepAlives: true, // Keep alive for better performance
              addRepaintBoundaries: true, // Add repaint boundaries
              itemExtent: 80, // Fixed item height for better performance
              itemBuilder: (context, index) {
                final user = users[index];
                return RepaintBoundary(
                  child: DesktopUserRow(
                    key: ValueKey(user['id']), // Add key for better performance
                    user: user,
                    onApprove: () => _approveUser(user['id']),
                    onReject: () => _performRejectUser(user['id']),
                    onDetail: () => _showUserDetail(user),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _approveUser(dynamic userId) async {
    final String employeeId = userId.toString();

    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
        ),
      ),
    );

    try {
      final result = await UserService.approveUser(employeeId);

      if (!mounted) return; // In case the widget was disposed while awaiting

      Navigator.of(context).pop(); // Close loading dialog

      if (result['success'] == true) {
        // Refresh users from server to keep state consistent
        await _loadUsers();

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'User approved successfully'),
            backgroundColor: AppTheme.primaryColor,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Gagal approve user'),
            backgroundColor: Colors.red[600],
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context).pop(); // Ensure dialog is closed on error
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error saat approve user: ${e.toString()}'),
          backgroundColor: Colors.red[600],
        ),
      );
    }
  }

  void _performRejectUser(dynamic userId) async {
    try {
      // Show confirmation dialog
      final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: const Text(
            'Konfirmasi Reject',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Color(0xFF111827),
            ),
          ),
          content: const Text(
            'Apakah Anda yakin ingin menolak (reject) user ini? User akan dihapus dari sistem.',
          ),
          actions: [
            OutlinedButton(
              onPressed: () => Navigator.pop(context, false),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF6B7280),
                side: const BorderSide(color: Color(0xFFE5E7EB)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('Reject'),
            ),
          ],
        ),
      );

      if (confirm != true) return;

      // Show loading dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const AlertDialog(
          content: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(
                  AppTheme.primaryColor,
                ),
              ),
              SizedBox(width: 16),
              Text('Rejecting user...'),
            ],
          ),
        ),
      );

      // Call rejectUser service (delete user)
      final result = await UserService.rejectUser(userId.toString());

      if (mounted) {
        Navigator.of(context).pop(); // Close loading dialog

        if (result['success'] == true) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message'] ?? 'User rejected successfully'),
              backgroundColor: AppTheme.primaryColor,
            ),
          );
          // Refresh the user list
          _loadUsers();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message'] ?? 'Failed to reject user'),
              backgroundColor: Colors.red[600],
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop(); // Close loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red[600],
          ),
        );
      }
    }
  }

  void _showUserDetail(Map<String, dynamic> user) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return UserDetailDialog(
          user: user,
          onApprove: user['status'] == 'pending'
              ? () {
                  Navigator.of(context).pop();
                  _approveUser(user['id']);
                }
              : null,
          onReject: user['status'] == 'pending'
              ? () {
                  Navigator.of(context).pop();
                  _performRejectUser(user['id']);
                }
              : null,
          onInactive:
              (user['isActive'] == 1 || user['isActive'] == true) &&
                  user['status'] != 'pending'
              ? () {
                  Navigator.of(context).pop();
                  _setUserInactive(user['id']);
                }
              : null,
          onReactivate:
              (user['isActive'] == 0 || user['isActive'] == false) &&
                  user['status'] != 'pending'
              ? () {
                  Navigator.of(context).pop();
                  _setUserActive(user['id']);
                }
              : null,
          onDataUpdated: (updatedUserData) {
            // Update the user data in the local list
            final userIndex = _users.indexWhere(
              (u) => u.employeeId == updatedUserData['id'],
            );
            if (userIndex != -1) {
              setState(() {
                // Update the user in the list
                final updatedUser = User.fromJson(updatedUserData);
                _users[userIndex] = updatedUser;

                // Reinitialize users to update the display maps
                _initializeUsers();
              });
            }
          },
        );
      },
    );
  }

  Future<void> _setUserActive(dynamic userId) async {
    try {
      // Show confirmation dialog
      final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: const Text(
            'Konfirmasi Reactivate',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Color(0xFF111827),
            ),
          ),
          content: const Text(
            'Apakah Anda yakin ingin mengaktifkan kembali user ini? User akan bisa login ke sistem.',
          ),
          actions: [
            OutlinedButton(
              onPressed: () => Navigator.pop(context, false),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF6B7280),
                side: const BorderSide(color: Color(0xFFE5E7EB)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('Reactivate'),
            ),
          ],
        ),
      );

      if (confirm != true) return;

      // Show loading dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const AlertDialog(
          content: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
              ),
              SizedBox(width: 16),
              Text('Activating user...'),
            ],
          ),
        ),
      );

      // Call reactivate service
      final result = await UserService.reactivateUser(userId.toString());

      if (mounted) {
        Navigator.of(context).pop(); // Close loading dialog

        if (result['success'] == true) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message'] ?? 'User berhasil di-reactivate'),
              backgroundColor: Colors.green,
            ),
          );
          // Refresh the user list
          _loadUsers();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message'] ?? 'Gagal reactivate user'),
              backgroundColor: Colors.red[600],
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop(); // Close loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saat reactivate user: ${e.toString()}'),
            backgroundColor: Colors.red[600],
          ),
        );
      }
    }
  }

  Future<void> _setUserInactive(dynamic userId) async {
    try {
      // Show confirmation dialog
      final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: const Text(
            'Konfirmasi Deactivate',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Color(0xFF111827),
            ),
          ),
          content: const Text(
            'Apakah Anda yakin ingin menonaktifkan user ini? User tidak akan bisa login ke sistem.',
          ),
          actions: [
            OutlinedButton(
              onPressed: () => Navigator.pop(context, false),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF6B7280),
                side: const BorderSide(color: Color(0xFFE5E7EB)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('Deactivate'),
            ),
          ],
        ),
      );

      if (confirm != true) return;

      // Show loading dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const AlertDialog(
          content: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(
                  AppTheme.primaryColor,
                ),
              ),
              SizedBox(width: 16),
              Text('Setting user inactive...'),
            ],
          ),
        ),
      );

      // Call deactivate service
      final result = await UserService.deactivateUser(userId.toString());

      if (mounted) {
        Navigator.of(context).pop(); // Close loading dialog

        if (result['success'] == true) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                result['message'] ?? 'User berhasil di-set inactive',
              ),
              backgroundColor: AppTheme.primaryColor,
            ),
          );
          // Refresh the user list
          _loadUsers();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message'] ?? 'Gagal set user inactive'),
              backgroundColor: Colors.red[600],
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop(); // Close loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saat set user inactive: ${e.toString()}'),
            backgroundColor: Colors.red[600],
          ),
        );
      }
    }
  }

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _searchController.dispose();
    _searchNotifier.dispose();
    _tabController.dispose();
    super.dispose();
  }
}
