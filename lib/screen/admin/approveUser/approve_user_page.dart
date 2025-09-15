import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../widgets/components/sidebar.dart';
import '../../../widgets/components/top_navbar.dart';
import '../../../widgets/components/search_bar.dart';
import '../../../widgets/components/snackbar_helper.dart';
import '../../../services/user/user_service.dart';
import '../../../models/user.dart';
import '../../../config/theme_config.dart';
import 'widgets/user_stats_cards.dart';
import 'widgets/user_tab_bar.dart';
import 'widgets/user_row.dart';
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
      animationDuration: const Duration(milliseconds: 200),
    );
    _checkAuthAndLoadUsers();
  }

  Future<void> _checkAuthAndLoadUsers() async {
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

    _pendingUsers = userDisplayMaps
        .where((user) => user['status'] == 'pending')
        .toList();

    _approvedUsers = userDisplayMaps
        .where((user) => user['status'] == 'approved')
        .toList();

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
        physics: const ClampingScrollPhysics(),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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

            ReusableSearchBar(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
              hintText: 'Search users...',
            ),
            const SizedBox(height: 24),

            _buildStatsCards(),
            const SizedBox(height: 24),

            _buildTabBar(),
            const SizedBox(height: 16),
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.5,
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
                        physics: const NeverScrollableScrollPhysics(),
                        children: [
                          _buildUsersList(_pendingUsers),
                          _buildUsersList(_approvedUsers),
                          _buildUsersList(_inactiveUsers),
                        ],
                      ),
                    ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsCards() {
    return UserStatsCards(
      totalCount: _users.length,
      pendingCount: _pendingUsers.length,
      approvedCount: _approvedUsers.length,
      inactiveCount: _inactiveUsers.length,
    );
  }

  Widget _buildTabBar() {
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
          Expanded(
            child: ListView.builder(
              itemCount: users.length,
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.zero,
              cacheExtent: 500,
              addAutomaticKeepAlives: true,
              addRepaintBoundaries: true,
              itemExtent: 80,
              itemBuilder: (context, index) {
                final user = users[index];
                return DesktopUserRow(
                  key: ValueKey(user['id']),
                  user: user,
                  onApprove: () => _approveUser(user['id']),
                  onReject: () => _performRejectUser(user['id']),
                  onDetail: () => _showUserDetail(user),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _approveUser(dynamic userId) async {
    await _handleUserAction(
      userId: userId,
      action: 'approve',
      serviceCall: () => UserService.approveUser(userId.toString()),
      successMessage: 'User approved successfully',
      errorMessage: 'Gagal approve user',
    );
  }

  Future<void> _handleUserAction({
    required dynamic userId,
    required String action,
    required Future<Map<String, dynamic>> Function() serviceCall,
    required String successMessage,
    required String errorMessage,
  }) async {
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
      final result = await serviceCall();

      if (!mounted) return;
      Navigator.of(context).pop();

      if (result['success'] == true) {
        await _loadUsers();
        if (!mounted) return;
        SnackBarHelper.showSuccess(
          context,
          message: result['message'] ?? successMessage,
        );
      } else {
        SnackBarHelper.showError(
          context,
          message: result['message'] ?? errorMessage,
        );
      }
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context).pop();
      SnackBarHelper.showError(
        context,
        message: 'Error saat $action user: ${e.toString()}',
      );
    }
  }

  void _performRejectUser(dynamic userId) async {
    try {
      final confirm = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (context) => Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 8,
          child: Container(
            width: 400,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header dengan icon
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(32),
                  ),
                  child: Icon(
                    Icons.person_remove_rounded,
                    size: 32,
                    color: Colors.red.shade600,
                  ),
                ),
                const SizedBox(height: 20),

                // Title
                const Text(
                  'Konfirmasi Reject',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF111827),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),

                // Content
                Text(
                  'Apakah Anda yakin ingin menolak (reject) user ini? User akan dihapus dari sistem.',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),

                // Action buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context, false),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF6B7280),
                          side: const BorderSide(color: Color(0xFFE5E7EB)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text(
                          'Batal',
                          style: TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context, true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red.shade600,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          elevation: 0,
                        ),
                        child: const Text(
                          'Reject',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );

      if (confirm != true) return;

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 8,
          child: Container(
            width: 300,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Loading indicator
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Colors.red.shade600,
                    ),
                    strokeWidth: 3,
                  ),
                ),
                const SizedBox(height: 16),

                // Loading text
                Text(
                  'Menolak User...',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey.shade700,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),

                Text(
                  'Mohon tunggu sebentar',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );

      final result = await UserService.rejectUser(userId.toString());

      if (mounted) {
        Navigator.of(context).pop();

        if (result['success'] == true) {
          SnackBarHelper.showSuccess(
            context,
            message: result['message'] ?? 'User rejected successfully',
          );
          _loadUsers();
        } else {
          SnackBarHelper.showError(
            context,
            message: result['message'] ?? 'Failed to reject user',
          );
        }
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop();
        SnackBarHelper.showError(context, message: 'Error: ${e.toString()}');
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
            final userIndex = _users.indexWhere(
              (u) => u.employeeId == updatedUserData['id'],
            );
            if (userIndex != -1) {
              setState(() {
                final updatedUser = User.fromJson(updatedUserData);
                _users[userIndex] = updatedUser;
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
      final confirm = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (context) => Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 8,
          child: Container(
            width: 400,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header dengan icon
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(32),
                  ),
                  child: Icon(
                    Icons.person_add_rounded,
                    size: 32,
                    color: Colors.green.shade600,
                  ),
                ),
                const SizedBox(height: 20),

                // Title
                const Text(
                  'Konfirmasi Reactivate',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF111827),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),

                // Content
                Text(
                  'Apakah Anda yakin ingin mengaktifkan kembali user ini? User akan bisa login ke sistem.',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),

                // Action buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context, false),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF6B7280),
                          side: const BorderSide(color: Color(0xFFE5E7EB)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text(
                          'Batal',
                          style: TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context, true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green.shade600,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          elevation: 0,
                        ),
                        child: const Text(
                          'Reactivate',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );

      if (confirm != true) return;

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 8,
          child: Container(
            width: 300,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Loading indicator
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Colors.green.shade600,
                    ),
                    strokeWidth: 3,
                  ),
                ),
                const SizedBox(height: 16),

                // Loading text
                Text(
                  'Mengaktifkan User...',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey.shade700,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),

                Text(
                  'Mohon tunggu sebentar',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );

      final result = await UserService.reactivateUser(userId.toString());

      if (mounted) {
        Navigator.of(context).pop();

        if (result['success'] == true) {
          SnackBarHelper.showSuccess(
            context,
            message: result['message'] ?? 'User berhasil di-reactivate',
          );
          _loadUsers();
        } else {
          SnackBarHelper.showError(
            context,
            message: result['message'] ?? 'Gagal reactivate user',
          );
        }
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop();
        SnackBarHelper.showError(
          context,
          message: 'Error saat reactivate user: ${e.toString()}',
        );
      }
    }
  }

  Future<void> _setUserInactive(dynamic userId) async {
    try {
      final confirm = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (context) => Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 8,
          child: Container(
            width: 400,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header dengan icon
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(32),
                  ),
                  child: Icon(
                    Icons.person_off_rounded,
                    size: 32,
                    color: Colors.orange.shade600,
                  ),
                ),
                const SizedBox(height: 20),

                // Title
                const Text(
                  'Konfirmasi Deactivate',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF111827),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),

                // Content
                Text(
                  'Apakah Anda yakin ingin menonaktifkan user ini? User tidak akan bisa login ke sistem.',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),

                // Action buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context, false),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF6B7280),
                          side: const BorderSide(color: Color(0xFFE5E7EB)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text(
                          'Batal',
                          style: TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context, true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange.shade600,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          elevation: 0,
                        ),
                        child: const Text(
                          'Deactivate',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );

      if (confirm != true) return;

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 8,
          child: Container(
            width: 300,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Loading indicator
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Colors.orange.shade600,
                    ),
                    strokeWidth: 3,
                  ),
                ),
                const SizedBox(height: 16),

                // Loading text
                Text(
                  'Menonaktifkan User...',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey.shade700,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),

                Text(
                  'Mohon tunggu sebentar',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );

      final result = await UserService.deactivateUser(userId.toString());

      if (mounted) {
        Navigator.of(context).pop();

        if (result['success'] == true) {
          SnackBarHelper.showSuccess(
            context,
            message: result['message'] ?? 'User berhasil di-set inactive',
          );
          _loadUsers();
        } else {
          SnackBarHelper.showError(
            context,
            message: result['message'] ?? 'Gagal set user inactive',
          );
        }
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop();
        SnackBarHelper.showError(
          context,
          message: 'Error saat set user inactive: ${e.toString()}',
        );
      }
    }
  }

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _searchController.dispose();
    _tabController.dispose();
    super.dispose();
  }
}
