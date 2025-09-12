import 'package:flutter/material.dart';
import '../../../../services/position_service.dart';
import '../../../../services/role_service.dart';
import '../../../../models/position.dart';
import '../../../../config/theme_config.dart';

class PositionUpdateDialog extends StatefulWidget {
  final Map<String, dynamic> position;
  final VoidCallback onSuccess;

  const PositionUpdateDialog({
    super.key,
    required this.position,
    required this.onSuccess,
  });

  @override
  State<PositionUpdateDialog> createState() => _PositionUpdateDialogState();
}

class _PositionUpdateDialogState extends State<PositionUpdateDialog> {
  late TextEditingController _nameController;
  late int _isActive;
  bool _isLoading = false;
  bool _isLoadingRoles = true;

  // Map untuk menyimpan data role dari API
  Map<String, Role> _rolesMap = {};
  // Set untuk menyimpan role IDs yang dipilih
  final Set<String> _selectedRoleIds = {};

  @override
  void initState() {
    super.initState();

    print('DEBUG: PositionUpdateDialog initState called');
    print('DEBUG: Position data received: ${widget.position}');

    // Initialize name controller dengan data existing
    _nameController = TextEditingController(
      text: widget.position['name'] ?? widget.position['position_name'] ?? '',
    );

    // Handle isActive field dengan proper tinyint conversion
    final activeValue =
        widget.position['isActive'] ?? widget.position['is_active'];
    if (activeValue is int) {
      _isActive = activeValue;
    } else if (activeValue is bool) {
      _isActive = activeValue ? 1 : 0;
    } else if (activeValue is String) {
      _isActive = (activeValue.toLowerCase() == 'true' || activeValue == '1')
          ? 1
          : 0;
    } else {
      _isActive = 1; // Default to active
    }

    print(
      'DEBUG: Initialized with name: ${_nameController.text}, isActive: $_isActive',
    );

    // Load roles dari API
    _loadRoles();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  // Load roles dari API
  Future<void> _loadRoles() async {
    try {
      setState(() {
        _isLoadingRoles = true;
      });

      print('DEBUG: Loading roles from API...');
      final rolesMap = await RoleService.getRolesAsMap();

      if (mounted) {
        setState(() {
          _rolesMap = rolesMap;
          _isLoadingRoles = false;

          print('DEBUG: Loaded ${_rolesMap.length} roles from API');
          print('DEBUG: Roles map keys: ${_rolesMap.keys.toList()}');
          print(
            'DEBUG: Roles map values: ${_rolesMap.values.map((r) => '${r.roleId}: ${r.roleName}').toList()}',
          );

          // Jika tidak ada role yang valid dari API, gunakan fallback
          if (_rolesMap.isEmpty) {
            print('DEBUG: No valid roles from API, using fallback roles');
            _rolesMap = {
              'admin': Role(roleId: 'admin', roleName: 'Admin'),
              'manager': Role(roleId: 'manager', roleName: 'Manager'),
              'staff': Role(roleId: 'staff', roleName: 'Staff'),
              'viewer': Role(roleId: 'viewer', roleName: 'Viewer'),
            };
          }

          // Set selected roles berdasarkan data existing position
          // Pastikan ini dipanggil SETELAH _rolesMap terisi
          print('DEBUG: Calling _setInitialSelectedRoles() after roles loaded');
          _setInitialSelectedRoles();
        });
      }
    } catch (e) {
      print('DEBUG: Error loading roles: $e');
      if (mounted) {
        setState(() {
          _isLoadingRoles = false;
          // Fallback ke default roles jika API gagal
          _rolesMap = {
            'admin': Role(roleId: 'admin', roleName: 'Admin'),
            'manager': Role(roleId: 'manager', roleName: 'Manager'),
            'staff': Role(roleId: 'staff', roleName: 'Staff'),
            'viewer': Role(roleId: 'viewer', roleName: 'Viewer'),
          };

          print('DEBUG: Using fallback roles: $_rolesMap');

          // Set default selected role
          _setInitialSelectedRoles();
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Warning: Using fallback roles due to API error: ${e.toString()}',
            ),
            backgroundColor: const Color(0xFFFF9800),
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  // Set initial selected roles berdasarkan data existing
  void _setInitialSelectedRoles() {
    _selectedRoleIds.clear();

    print('DEBUG: Setting initial selected roles...');
    print('DEBUG: Position data: ${widget.position}');

    // Handle multiple roles dari position_role_trans
    if (widget.position['position_role_trans'] != null) {
      final roleTrans = widget.position['position_role_trans'] as List;
      print('DEBUG: Found ${roleTrans.length} role transactions');

      for (int i = 0; i < roleTrans.length; i++) {
        final trans = roleTrans[i];
        print('DEBUG: Role trans $i: $trans');

        if (trans['role'] != null) {
          final roleData = trans['role'] as Map<String, dynamic>;
          final roleId = roleData['role_id'] ?? roleData['id'];
          final isAllowed = trans['is_allowed'] ?? 1; // Default to allowed

          print('DEBUG: Role $i - ID: $roleId, isAllowed: $isAllowed');

          // Jika role ada di roles map dan isAllowed = 1, tambahkan ke selection
          if (roleId != null &&
              isAllowed == 1 &&
              _rolesMap.containsKey(roleId)) {
            _selectedRoleIds.add(roleId);
            print('DEBUG: Added role $roleId to selection (isAllowed = 1)');
          } else if (roleId != null && isAllowed == 1) {
            print(
              'DEBUG: Warning: Role $roleId not found in roles map but isAllowed = 1',
            );
          }
        }
      }
    }

    // Fallback: Handle single role ID jika tidak ada position_role_trans
    if (_selectedRoleIds.isEmpty) {
      String selectedRoleId =
          widget.position['roleId'] ?? widget.position['role_id'] ?? '';

      print('DEBUG: Fallback - extracted role ID: $selectedRoleId');

      // Add selected role to set if it exists in the roles map
      if (selectedRoleId.isNotEmpty && _rolesMap.containsKey(selectedRoleId)) {
        _selectedRoleIds.add(selectedRoleId);
        print('DEBUG: Successfully added existing role: $selectedRoleId');
      } else if (selectedRoleId.isNotEmpty) {
        print('DEBUG: Warning: Role ID $selectedRoleId not found in roles map');
        print('DEBUG: Available role IDs: ${_rolesMap.keys.toList()}');

        // Try to find role by name as fallback
        bool foundByName = false;
        for (final role in _rolesMap.values) {
          if (role.roleName.toLowerCase() == selectedRoleId.toLowerCase()) {
            _selectedRoleIds.add(role.roleId);
            print(
              'DEBUG: Found role by name fallback: ${role.roleName} -> ${role.roleId}',
            );
            foundByName = true;
            break;
          }
        }

        if (!foundByName) {
          print('DEBUG: Could not find role by name either, will use default');
        }
      }
    }

    // If no role found, set default to first available role
    if (_selectedRoleIds.isEmpty && _rolesMap.isNotEmpty) {
      final firstRole = _rolesMap.values.first;
      _selectedRoleIds.add(firstRole.roleId);
      print(
        'DEBUG: Set default role: ${firstRole.roleId} (${firstRole.roleName})',
      );
    }

    print('DEBUG: Final selected role IDs: $_selectedRoleIds');
  }

  // Toggle role selection
  void _toggleRoleSelection(String roleId) {
    setState(() {
      if (_selectedRoleIds.contains(roleId)) {
        _selectedRoleIds.remove(roleId);
      } else {
        _selectedRoleIds.add(roleId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 8,
      child: Container(
        width: 450, // Increased width for better role display
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: Colors.white,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 24),
            _buildForm(),
            const SizedBox(height: 32),
            _buildActionButtons(),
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
            color: AppTheme.primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.edit, color: Color(0xFFE91E63), size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Edit Position',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
              Text(
                'Update position details',
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ],
          ),
        ),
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

  Widget _buildForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildNameField(),
        const SizedBox(height: 20),
        _buildRoleField(),
        const SizedBox(height: 20),
        _buildStatusField(),
      ],
    );
  }

  Widget _buildNameField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Position Name',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _nameController,
          decoration: InputDecoration(
            hintText: 'Enter position name',
            hintStyle: TextStyle(color: Colors.grey[400]),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE91E63), width: 2),
            ),
            filled: true,
            fillColor: Colors.grey[50],
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRoleField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Roles',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF374151),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${_selectedRoleIds.length} selected',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFE91E63),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: _isLoadingRoles
              ? Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Color(0xFF6B7280),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Loading roles...',
                        style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                      ),
                    ],
                  ),
                )
              : Container(
                  constraints: const BoxConstraints(maxHeight: 200),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: _rolesMap.length,
                    itemBuilder: (context, index) {
                      final role = _rolesMap.values.elementAt(index);
                      final isSelected = _selectedRoleIds.contains(role.roleId);

                      return InkWell(
                        onTap: () => _toggleRoleSelection(role.roleId),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 20,
                                height: 20,
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppTheme.primaryColor
                                      : Colors.transparent,
                                  border: Border.all(
                                    color: isSelected
                                        ? AppTheme.primaryColor
                                        : Colors.grey[400]!,
                                    width: 2,
                                  ),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: isSelected
                                    ? const Icon(
                                        Icons.check,
                                        size: 14,
                                        color: Colors.white,
                                      )
                                    : null,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  role.roleName,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: isSelected
                                        ? FontWeight.w600
                                        : FontWeight.normal,
                                    color: isSelected
                                        ? AppTheme.primaryColor
                                        : const Color(0xFF374151),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
        ),
        const SizedBox(height: 8),
        Text(
          'Select one or more roles for this position. Each selected role will have isAllowed = 1.',
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }

  Widget _buildStatusField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Status',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: _isActive == 1
                      ? const Color(0xFF10B981).withOpacity(0.1)
                      : Colors.grey.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(
                  _isActive == 1 ? Icons.check_circle : Icons.cancel,
                  color: _isActive == 1
                      ? const Color(0xFF10B981)
                      : Colors.grey[600],
                  size: 16,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _isActive == 1 ? 'Active' : 'Inactive',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: _isActive == 1
                            ? const Color(0xFF10B981)
                            : Colors.grey[600],
                      ),
                    ),
                    Text(
                      _isActive == 1
                          ? 'Position is available for use'
                          : 'Position is disabled',
                      style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                    ),
                  ],
                ),
              ),
              Switch(
                value: _isActive == 1,
                onChanged: (value) {
                  setState(() {
                    _isActive = value ? 1 : 0; // Convert to tinyint
                  });
                },
                activeColor: const Color(0xFF10B981),
                activeTrackColor: const Color(0xFF10B981).withOpacity(0.3),
                inactiveThumbColor: Colors.grey[400],
                inactiveTrackColor: Colors.grey[300],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: TextButton(
            onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.grey[300]!),
              ),
            ),
            child: Text(
              'Cancel',
              style: TextStyle(
                color: Colors.grey[700],
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton(
            onPressed: _isLoading ? null : _updatePosition,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 2,
            ),
            child: _isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.update, size: 18),
                      const SizedBox(width: 8),
                      const Text(
                        'Update Position',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  Future<void> _updatePosition() async {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a position name'),
          backgroundColor: Color(0xFFEF4444),
        ),
      );
      return;
    }

    if (_selectedRoleIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least one role'),
          backgroundColor: Color(0xFFEF4444),
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Update position dengan data yang sudah dikonversi ke tinyint
      final result = await PositionService.updatePosition(
        positionId:
            widget.position['id']?.toString() ??
            widget.position['position_id']?.toString() ??
            '',
        positionName: _nameController.text.trim(),
        isActive: _isActive, // Sudah dalam format tinyint (0 atau 1)
        roles: _selectedRoleIds.toList(), // Convert Set to List
      );

      if (result['success']) {
        if (mounted) {
          Navigator.of(context).pop();
          widget.onSuccess();

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                result['message'] ?? 'Position updated successfully',
              ),
              backgroundColor: const Color(0xFF10B981),
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message'] ?? 'Failed to update position'),
              backgroundColor: const Color(0xFFEF4444),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating position: ${e.toString()}'),
            backgroundColor: const Color(0xFFEF4444),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}
