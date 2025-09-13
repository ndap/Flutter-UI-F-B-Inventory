import 'package:flutter/material.dart';
import '../../../../services/masterDataService/position_service.dart';
import '../../../../services/masterDataService/role_service.dart';
import '../../../../models/position.dart';
import '../../../../config/theme_config.dart';

class PositionFormDialog extends StatefulWidget {
  final Map<String, dynamic>?
  position; // null untuk create, ada data untuk update
  final VoidCallback onSuccess;

  const PositionFormDialog({super.key, this.position, required this.onSuccess});

  @override
  State<PositionFormDialog> createState() => _PositionFormDialogState();
}

class _PositionFormDialogState extends State<PositionFormDialog> {
  late TextEditingController _nameController;
  late int _isActive;
  bool _isLoading = false;
  bool _isLoadingRoles = true;

  Map<String, Role> _rolesMap = {};
  final Set<String> _selectedRoleIds = {};

  bool get _isEditMode => widget.position != null;

  @override
  void initState() {
    super.initState();
    _initializeForm();
    _loadRoles();
  }

  void _initializeForm() {
    if (_isEditMode) {
      _nameController = TextEditingController(
        text:
            widget.position!['name'] ?? widget.position!['position_name'] ?? '',
      );

      final activeValue =
          widget.position!['isActive'] ?? widget.position!['is_active'];
      if (activeValue is int) {
        _isActive = activeValue;
      } else if (activeValue is bool) {
        _isActive = activeValue ? 1 : 0;
      } else if (activeValue is String) {
        _isActive = (activeValue.toLowerCase() == 'true' || activeValue == '1')
            ? 1
            : 0;
      } else {
        _isActive = 1;
      }
    } else {
      _nameController = TextEditingController();
      _isActive = 1;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _loadRoles() async {
    try {
      setState(() => _isLoadingRoles = true);

      final rolesMap = await RoleService.getRolesAsMap();

      if (mounted) {
        setState(() {
          _rolesMap = rolesMap;
          _isLoadingRoles = false;

          if (_rolesMap.isEmpty) {
            _rolesMap = {
              'admin': Role(roleId: 'admin', roleName: 'Admin'),
              'manager': Role(roleId: 'manager', roleName: 'Manager'),
              'staff': Role(roleId: 'staff', roleName: 'Staff'),
              'viewer': Role(roleId: 'viewer', roleName: 'Viewer'),
            };
          }

          _setInitialSelectedRoles();
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingRoles = false;
          _rolesMap = {
            'admin': Role(roleId: 'admin', roleName: 'Admin'),
            'manager': Role(roleId: 'manager', roleName: 'Manager'),
            'staff': Role(roleId: 'staff', roleName: 'Staff'),
            'viewer': Role(roleId: 'viewer', roleName: 'Viewer'),
          };
          _setInitialSelectedRoles();
        });

        _showSnackBar(
          'Warning: Using fallback roles due to API error',
          const Color(0xFFFF9800),
        );
      }
    }
  }

  void _setInitialSelectedRoles() {
    _selectedRoleIds.clear();

    if (_isEditMode && widget.position!['position_role_trans'] != null) {
      final roleTrans = widget.position!['position_role_trans'] as List;
      for (final trans in roleTrans) {
        if (trans['role'] != null && trans['is_allowed'] == 1) {
          final roleData = trans['role'] as Map<String, dynamic>;
          final roleId = roleData['role_id'] ?? roleData['id'];
          if (roleId != null && _rolesMap.containsKey(roleId)) {
            _selectedRoleIds.add(roleId);
          }
        }
      }
    }

    if (_selectedRoleIds.isEmpty && _isEditMode) {
      final selectedRoleId =
          widget.position!['roleId'] ?? widget.position!['role_id'] ?? '';
      if (selectedRoleId.isNotEmpty && _rolesMap.containsKey(selectedRoleId)) {
        _selectedRoleIds.add(selectedRoleId);
      }
    }

    if (_selectedRoleIds.isEmpty && _rolesMap.isNotEmpty) {
      final defaultRole = _rolesMap.containsKey('staff')
          ? 'staff'
          : _rolesMap.keys.first;
      _selectedRoleIds.add(defaultRole);
    }
  }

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
        width: 450,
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
          child: Icon(
            _isEditMode ? Icons.edit : Icons.add,
            color: AppTheme.primaryColor,
            size: 20,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _isEditMode ? 'Edit Position' : 'Add New Position',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
              Text(
                _isEditMode
                    ? 'Update position details'
                    : 'Create a new position',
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
              borderSide: const BorderSide(
                color: AppTheme.primaryColor,
                width: 2,
              ),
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
                  color: AppTheme.primaryColor,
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
          child: _isLoadingRoles ? _buildLoadingIndicator() : _buildRolesList(),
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

  Widget _buildLoadingIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF6B7280)),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            'Loading roles...',
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildRolesList() {
    return Container(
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
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                        ? const Icon(Icons.check, size: 14, color: Colors.white)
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
                    _isActive = value ? 1 : 0;
                  });
                },
                activeColor: AppTheme.primaryColor,
                activeTrackColor: AppTheme.primaryColor.withOpacity(0.3),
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
            onPressed: _isLoading
                ? null
                : (_isEditMode ? _updatePosition : _createPosition),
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
                      Icon(_isEditMode ? Icons.update : Icons.add, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        _isEditMode ? 'Update Position' : 'Add Position',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  Future<void> _createPosition() async {
    if (!_validateForm()) return;

    setState(() => _isLoading = true);

    try {
      final result = await PositionService.createPosition(
        positionName: _nameController.text.trim(),
        roles: _selectedRoleIds.toList(),
      );

      if (result['success']) {
        if (mounted) {
          Navigator.of(context).pop();
          widget.onSuccess();
          _showSuccessDialog(
            'Position Created Successfully!',
            'Position "${_nameController.text.trim()}" has been created with ${_selectedRoleIds.length} role(s) and is now available.',
          );
        }
      } else {
        _showSnackBar(
          result['message'] ?? 'Failed to create position',
          const Color(0xFFEF4444),
        );
      }
    } catch (e) {
      _showSnackBar(
        'Error creating position: ${e.toString()}',
        const Color(0xFFEF4444),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _updatePosition() async {
    if (!_validateForm()) return;

    setState(() => _isLoading = true);

    try {
      final result = await PositionService.updatePosition(
        positionId:
            widget.position!['id']?.toString() ??
            widget.position!['position_id']?.toString() ??
            '',
        positionName: _nameController.text.trim(),
        isActive: _isActive,
        roles: _selectedRoleIds.toList(),
      );

      if (result['success']) {
        if (mounted) {
          Navigator.of(context).pop();
          widget.onSuccess();
          _showSnackBar(
            result['message'] ?? 'Position updated successfully',
            const Color(0xFF10B981),
          );
        }
      } else {
        _showSnackBar(
          result['message'] ?? 'Failed to update position',
          const Color(0xFFEF4444),
        );
      }
    } catch (e) {
      _showSnackBar(
        'Error updating position: ${e.toString()}',
        const Color(0xFFEF4444),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  bool _validateForm() {
    if (_nameController.text.trim().isEmpty) {
      _showSnackBar('Please enter a position name', const Color(0xFFEF4444));
      return false;
    }

    if (_selectedRoleIds.isEmpty) {
      _showSnackBar('Please select at least one role', const Color(0xFFEF4444));
      return false;
    }

    return true;
  }

  void _showSnackBar(String message, Color color) {
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message), backgroundColor: color));
    }
  }

  void _showSuccessDialog(String title, String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        elevation: 8,
        child: Container(
          width: 350,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: Colors.white,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle,
                  color: Color(0xFF10B981),
                  size: 40,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                message,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 2,
                  ),
                  child: const Text(
                    'OK',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
