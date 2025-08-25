import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../utils/responsive.dart';
import '../../../widgets/sidebar.dart';
import '../../../widgets/top_nav_bar.dart';
import '../../../widgets/mobile_drawer.dart';
import '../../../services/user_service.dart';
import '../../../models/user.dart';
import 'widgets/user_stats_cards.dart';
import 'widgets/user_search_bar.dart';
import 'widgets/user_tab_bar.dart';
import 'widgets/mobile_user_card.dart';
import 'widgets/desktop_user_row.dart';
import 'widgets/status_chip.dart';
import 'widgets/user_detail_dialog.dart';

class ApproveUserPage extends StatefulWidget {
  const ApproveUserPage({super.key});

  @override
  State<ApproveUserPage> createState() => _ApproveUserPageState();
}

class _ApproveUserPageState extends State<ApproveUserPage>
    with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  late TabController _tabController;
  List<Map<String, dynamic>> _pendingUsers = [];
  List<Map<String, dynamic>> _approvedUsers = [];
  List<User> _users = [];
  bool _isLoading = true;
  String? _errorMessage;
  Map<String, dynamic>? _userData;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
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
    _pendingUsers = userDisplayMaps
        .where((user) => user['isActive'] == 0)
        .toList();
    _approvedUsers = userDisplayMaps
        .where((user) => user['isActive'] == 1)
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
                'Approve User',
                style: TextStyle(
                  fontSize: isMobile ? 24 : (isTablet ? 24 : 28),
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF333333),
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: _isLoading ? null : _loadUsers,
                icon: const Icon(Icons.refresh, color: Color(0xFF333333)),
                tooltip: 'Refresh',
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Search Bar
          UserSearchBar(
            controller: _searchController,
            onChanged: (value) {
              setState(() {
                _searchQuery = value;
              });
            },
          ),
          const SizedBox(height: 24),

          // Stats Cards
          UserStatsCards(
            totalCount: _users.length,
            pendingCount: _pendingUsers.length,
            approvedCount: _approvedUsers.length,
            isMobile: isMobile,
          ),
          const SizedBox(height: 24),

          // Tab Bar
          UserTabBar(
            tabController: _tabController,
            pendingCount: _pendingUsers.length,
            approvedCount: _approvedUsers.length,
          ),
          const SizedBox(height: 16),

          // Users Table/List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _errorMessage != null
                ? _buildErrorWidget()
                : RefreshIndicator(
                    onRefresh: _loadUsers,
                    child: TabBarView(
                      controller: _tabController,
                      physics: const BouncingScrollPhysics(),
                      children: [
                        _buildUsersList(
                          isMobile,
                          _pendingUsers,
                        ), // Pending users
                        _buildUsersList(
                          isMobile,
                          _approvedUsers,
                        ), // Approved users
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildUsersList(bool isMobile, List<Map<String, dynamic>> users) {
    final filteredUsers = _getFilteredUsers(users);

    if (filteredUsers.isEmpty) {
      return const Center(
        child: Text(
          'No users found',
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      );
    }

    if (isMobile) {
      return _buildMobileUsersList(filteredUsers);
    } else {
      return _buildDesktopUsersTable(filteredUsers);
    }
  }

  Widget _buildMobileUsersList(List<Map<String, dynamic>> users) {
    return ListView.builder(
      itemCount: users.length,
      physics: const BouncingScrollPhysics(),
      itemBuilder: (context, index) {
        final user = users[index];
        return MobileUserCard(
          user: user,
          onApprove: () => _approveUser(user['id']),
          onReject: () => _rejectUser(user['id']),
          onDetail: () => _showUserDetail(user),
        );
      },
    );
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
              physics: const BouncingScrollPhysics(),
              itemBuilder: (context, index) {
                final user = users[index];
                return DesktopUserRow(
                  user: user,
                  onApprove: () => _approveUser(user['id']),
                  onReject: () => _rejectUser(user['id']),
                  onDetail: () => _showUserDetail(user),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color backgroundColor;
    Color textColor;
    String displayText;

    switch (status.toLowerCase()) {
      case 'pending':
        backgroundColor = const Color(0xFFFEF3C7);
        textColor = const Color(0xFFD97706);
        displayText = 'Pending';
        break;
      case 'approved':
        backgroundColor = const Color(0xFFD1FAE5);
        textColor = const Color(0xFF059669);
        displayText = 'Approved';
        break;
      default:
        backgroundColor = const Color(0xFFF3F4F6);
        textColor = const Color(0xFF6B7280);
        displayText = status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        displayText,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: textColor,
        ),
      ),
    );
  }

  Future<void> _approveUser(dynamic userId) async {
    final String employeeId = userId.toString();

    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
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
            backgroundColor: const Color(0xFF10B981),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Failed to approve user'),
            backgroundColor: const Color(0xFFEF4444),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context).pop(); // Ensure dialog is closed on error
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error approving user: ${e.toString()}'),
          backgroundColor: const Color(0xFFEF4444),
        ),
      );
    }
  }

  void _rejectUser(dynamic userId) {
    // Show confirmation dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reject User'),
        content: const Text(
          'Are you sure you want to reject this user? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _performRejectUser(userId);
            },
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFFEF4444),
            ),
            child: const Text('Reject'),
          ),
        ],
      ),
    );
  }

  void _performRejectUser(dynamic userId) async {
    try {
      // Show loading dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const AlertDialog(
          content: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 16),
              Text('Rejecting user...'),
            ],
          ),
        ),
      );

      // Call deactivateUser service with default reason
      final result = await UserService.deactivateUser(
        userId.toString(),
        'User registration rejected by admin',
      );

      if (mounted) {
        Navigator.of(context).pop(); // Close loading dialog

        if (result['success'] == true) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message'] ?? 'User rejected successfully'),
              backgroundColor: Colors.green,
            ),
          );
          // Refresh the user list
          _loadUsers();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message'] ?? 'Failed to reject user'),
              backgroundColor: Colors.red,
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
            backgroundColor: Colors.red,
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
                  _rejectUser(user['id']);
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

  @override
  void dispose() {
    _searchController.dispose();
    _tabController.dispose();
    super.dispose();
  }
}

// Optimized const widgets for better performance
class _MobileUserCard extends StatelessWidget {
  final Map<String, dynamic> user;
  final VoidCallback onApprove;
  final VoidCallback onReject;
  final VoidCallback onDetail;

  const _MobileUserCard({
    required this.user,
    required this.onApprove,
    required this.onReject,
    required this.onDetail,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: const Color(0xFF3B82F6),
                  child: Text(
                    user['avatar'],
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user['name'],
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF111827),
                        ),
                      ),
                      Text(
                        user['email'],
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ],
                  ),
                ),
                StatusChip(status: user['status']),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Position: ${user['position']}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                      Text(
                        'Outlet: ${user['outlet']}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                      Text(
                        'Registered: ${user['registeredDate']}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onDetail,
                    icon: const Icon(Icons.info_outline, size: 16),
                    label: const Text('Detail'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF3B82F6),
                      side: const BorderSide(color: Color(0xFF3B82F6)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DesktopUserRow extends StatelessWidget {
  final Map<String, dynamic> user;
  final VoidCallback onApprove;
  final VoidCallback onReject;
  final VoidCallback onDetail;

  const _DesktopUserRow({
    required this.user,
    required this.onApprove,
    required this.onReject,
    required this.onDetail,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: const Color(0xFFE5E7EB).withOpacity(0.5)),
        ),
      ),
      child: Row(
        children: [
          // User
          Expanded(
            flex: 3,
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: const Color(0xFF3B82F6),
                  radius: 20,
                  child: Text(
                    user['avatar'],
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user['name'],
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF111827),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        'Registered: ${user['registeredDate']}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF6B7280),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Contact
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user['email'],
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF111827),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  user['phone'],
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF6B7280),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          // Position
          Expanded(
            flex: 2,
            child: Text(
              user['position'],
              style: const TextStyle(fontSize: 14, color: Color(0xFF111827)),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          // Outlet
          Expanded(
            flex: 2,
            child: Text(
              user['outlet'],
              style: const TextStyle(fontSize: 14, color: Color(0xFF111827)),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          // Status
          Expanded(flex: 1, child: StatusChip(status: user['status'])),
          // Actions
          Expanded(
            flex: 2,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  onPressed: onDetail,
                  icon: const Icon(
                    Icons.info_outline,
                    color: Color(0xFF3B82F6),
                    size: 20,
                  ),
                  tooltip: 'Detail',
                  padding: const EdgeInsets.all(4),
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String status;

  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    Color backgroundColor;
    Color textColor;
    String displayText;

    switch (status.toLowerCase()) {
      case 'pending':
        backgroundColor = const Color(0xFFFEF3C7);
        textColor = const Color(0xFFD97706);
        displayText = 'Pending';
        break;
      case 'approved':
        backgroundColor = const Color(0xFFD1FAE5);
        textColor = const Color(0xFF059669);
        displayText = 'Approved';
        break;
      default:
        backgroundColor = const Color(0xFFF3F4F6);
        textColor = const Color(0xFF6B7280);
        displayText = status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        displayText,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: textColor,
        ),
      ),
    );
  }
}
