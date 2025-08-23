import 'package:flutter/material.dart';
import '../../../../models/position.dart';
import '../../../../services/role_service.dart';

class RoleSelectionDialog extends StatefulWidget {
  final Map<String, Role> initialRolesMap;
  final String selectedRoleId;
  final Function(String roleId, String roleName) onRoleSelected;

  const RoleSelectionDialog({
    super.key,
    required this.initialRolesMap,
    required this.selectedRoleId,
    required this.onRoleSelected,
  });

  @override
  State<RoleSelectionDialog> createState() => _RoleSelectionDialogState();
}

class _RoleSelectionDialogState extends State<RoleSelectionDialog> {
  late TextEditingController _searchController;
  late List<Role> _allRoles;
  late List<Role> _filteredRoles;
  late List<Role> _displayedRoles;
  String _searchQuery = '';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _allRoles = widget.initialRolesMap.values.toList();
    _filteredRoles = _allRoles;
    _displayedRoles = _filteredRoles;

    // Fetch all roles immediately
    _fetchAllRoles();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchAllRoles() async {
    try {
      setState(() {
        _isLoading = true;
      });

      print('DEBUG: Starting _fetchAllRoles...');
      print(
        'DEBUG: Initial roles from widget: ${widget.initialRolesMap.length}',
      );

      // Test API endpoints first to debug
      await RoleService.testRoleAPI();

      // Try the new getAllRoles method first
      Map<String, Role> rolesMap;
      try {
        print('DEBUG: Trying getAllRoles method...');
        rolesMap = await RoleService.getAllRoles();
        print(
          'DEBUG: Successfully used getAllRoles method, got ${rolesMap.length} roles',
        );
      } catch (e) {
        print('DEBUG: getAllRoles failed, falling back to getRolesAsMap: $e');
        // Fallback to the old method with large per_page
        try {
          print('DEBUG: Trying getRolesAsMap fallback...');
          rolesMap = await RoleService.getRolesAsMap(perPage: 1000);
          print('DEBUG: getRolesAsMap fallback got ${rolesMap.length} roles');
        } catch (fallbackError) {
          print('DEBUG: Both methods failed. getAllRoles error: $e');
          print('DEBUG: getRolesAsMap fallback error: $fallbackError');

          // Last resort: use initial roles from widget
          print('DEBUG: Using initial roles from widget as last resort');
          rolesMap = widget.initialRolesMap;
        }
      }

      if (mounted) {
        setState(() {
          _allRoles = rolesMap.values.toList();
          // Sort roles by ID (ROLE-001, ROLE-002, etc.)
          _allRoles.sort((a, b) => _compareRoleIds(a.roleId, b.roleId));
          _filteredRoles = _allRoles;
          _displayedRoles = _filteredRoles;
          _isLoading = false;
        });

        // Debug: Print all roles to console (now sorted by ID)
        print('Total roles fetched: ${_allRoles.length}');
        print('Roles sorted by ID:');
        for (final role in _allRoles) {
          print('  ${role.roleId} - ${role.roleName}');
        }

        // Verify we have roles from ROLE-001 to ROLE-051
        final roleIds = _allRoles.map((r) => r.roleId).toList();
        print('Available role IDs (in order): $roleIds');

        // Check for specific role ranges
        final hasRole001 = _allRoles.any((r) => r.roleId == 'ROLE-001');
        final hasRole051 = _allRoles.any((r) => r.roleId == 'ROLE-051');
        print('Has ROLE-001: $hasRole001, Has ROLE-051: $hasRole051');

        // Check for role range completeness
        _verifyRoleRange();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error fetching roles: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
      print('Error fetching all roles: $e');
    }
  }

  void _verifyRoleRange() {
    // Check if we have roles from ROLE-001 to ROLE-051
    final roleIds = _allRoles.map((r) => r.roleId).toList();

    // Find the range of role IDs
    final roleNumbers = <int>[];
    for (final roleId in roleIds) {
      if (roleId.startsWith('ROLE-')) {
        final numberStr = roleId.replaceFirst('ROLE-', '');
        final number = int.tryParse(numberStr);
        if (number != null) {
          roleNumbers.add(number);
        }
      }
    }

    if (roleNumbers.isNotEmpty) {
      roleNumbers.sort();
      final minRole = roleNumbers.first;
      final maxRole = roleNumbers.last;
      print('Role range: ROLE-$minRole to ROLE-$maxRole');

      // Check for missing roles in sequence
      final missingRoles = <String>[];
      for (int i = minRole; i <= maxRole; i++) {
        final expectedRoleId = 'ROLE-${i.toString().padLeft(3, '0')}';
        if (!roleIds.contains(expectedRoleId)) {
          missingRoles.add(expectedRoleId);
        }
      }

      if (missingRoles.isNotEmpty) {
        print('Missing roles: $missingRoles');
      } else {
        print('All roles from ROLE-$minRole to ROLE-$maxRole are present');
      }
    }
  }

  /// Compare role IDs for sorting (ROLE-001, ROLE-002, etc.)
  int _compareRoleIds(String roleId1, String roleId2) {
    // Extract numbers from role IDs (e.g., "001" from "ROLE-001")
    final number1 = _extractRoleNumber(roleId1);
    final number2 = _extractRoleNumber(roleId2);

    // Compare numbers numerically
    return number1.compareTo(number2);
  }

  /// Extract numeric part from role ID
  int _extractRoleNumber(String roleId) {
    if (roleId.startsWith('ROLE-')) {
      final numberStr = roleId.replaceFirst('ROLE-', '');
      return int.tryParse(numberStr) ?? 0;
    }
    return 0;
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query.toLowerCase();

      if (query.isEmpty) {
        _filteredRoles = _allRoles;
      } else {
        _filteredRoles = _allRoles.where((role) {
          return role.roleName.toLowerCase().contains(_searchQuery) ||
              role.roleId.toLowerCase().contains(_searchQuery);
        }).toList();

        // Sort filtered results by role ID to maintain order
        _filteredRoles.sort((a, b) => _compareRoleIds(a.roleId, b.roleId));
      }

      _displayedRoles = _filteredRoles;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        width: 500,
        height: 600,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 20),
            _buildSearchBar(),
            const SizedBox(height: 20),
            _buildRolesList(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFFE91E63).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.security, color: Color(0xFFE91E63), size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Select Role',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
              Text(
                _isLoading
                    ? 'Loading roles...'
                    : _searchQuery.isNotEmpty
                    ? '${_filteredRoles.length} search results'
                    : '${_allRoles.length} total roles available',
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: () => _fetchAllRoles(),
          icon: const Icon(Icons.refresh, size: 20),
          tooltip: 'Refresh roles',
          style: IconButton.styleFrom(
            backgroundColor: Colors.grey[100],
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        const SizedBox(width: 8),
        IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.close, size: 20),
          style: IconButton.styleFrom(
            backgroundColor: Colors.grey[100],
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: _onSearchChanged,
        decoration: InputDecoration(
          hintText: 'Search roles by name or ID...',
          hintStyle: TextStyle(color: Colors.grey[400]),
          prefixIcon: Icon(Icons.search, color: Colors.grey[500]),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
        ),
      ),
    );
  }

  Widget _buildRolesList() {
    if (_isLoading) {
      return Expanded(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFE91E63)),
              ),
              const SizedBox(height: 16),
              Text(
                'Loading all roles...',
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      );
    }

    if (_displayedRoles.isEmpty) {
      return Expanded(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
              const SizedBox(height: 16),
              Text(
                _searchQuery.isNotEmpty
                    ? 'No roles found'
                    : 'No roles available',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[600],
                ),
              ),
              Text(
                _searchQuery.isNotEmpty
                    ? 'Try adjusting your search terms'
                    : 'Please check your connection or try again',
                style: TextStyle(fontSize: 14, color: Colors.grey[500]),
              ),
            ],
          ),
        ),
      );
    }

    return Expanded(
      child: ListView.builder(
        itemCount: _displayedRoles.length,
        itemBuilder: (context, index) {
          final role = _displayedRoles[index];
          final isSelected = role.roleId == widget.selectedRoleId;

          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              color: isSelected
                  ? const Color(0xFFE91E63).withOpacity(0.1)
                  : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? const Color(0xFFE91E63) : Colors.grey[300]!,
                width: isSelected ? 2 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  spreadRadius: 1,
                  blurRadius: 3,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFFE91E63).withOpacity(0.2)
                      : Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.security,
                  color: isSelected
                      ? const Color(0xFFE91E63)
                      : Colors.grey[600],
                  size: 20,
                ),
              ),
              title: Text(
                role.roleName,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: isSelected
                      ? const Color(0xFFE91E63)
                      : const Color(0xFF374151),
                ),
              ),
              subtitle: Text(
                role.roleId,
                style: TextStyle(
                  fontSize: 12,
                  color: isSelected
                      ? const Color(0xFFE91E63).withOpacity(0.8)
                      : Colors.grey[500],
                ),
              ),
              trailing: isSelected
                  ? Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE91E63),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check,
                        color: Colors.white,
                        size: 16,
                      ),
                    )
                  : null,
              onTap: () => widget.onRoleSelected(role.roleId, role.roleName),
            ),
          );
        },
      ),
    );
  }
}
