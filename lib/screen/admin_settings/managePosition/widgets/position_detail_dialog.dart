import 'package:flutter/material.dart';

class PositionDetailDialog extends StatelessWidget {
  final Map<String, dynamic> position;

  const PositionDetailDialog({super.key, required this.position});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 8,
      child: Container(
        width: 500,
        constraints: const BoxConstraints(maxHeight: 600),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: Color(0xFFE91E63),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.work,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Detail Position',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Informasi lengkap position dan role yang dapat diakses',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withOpacity(0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 20,
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white.withOpacity(0.2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Position Information Section
                    _buildSectionHeader(
                      'Informasi Position',
                      Icons.info_outline,
                    ),
                    const SizedBox(height: 16),
                    _buildInfoGrid([
                      {
                        'label': 'Position ID',
                        'value': position['id']?.toString() ?? '-',
                      },
                      {
                        'label': 'Nama Position',
                        'value': position['name']?.toString() ?? '-',
                      },
                      {
                        'label': 'Status',
                        'value': position['isActive'] == 1
                            ? 'Aktif'
                            : 'Tidak Aktif',
                      },
                      {
                        'label': 'Dibuat Oleh',
                        'value': position['createdBy']?.toString() ?? 'System',
                      },
                      {
                        'label': 'Tanggal Dibuat',
                        'value': _formatDate(position['createdAt']),
                      },
                      {
                        'label': 'Terakhir Diupdate',
                        'value': _formatDate(position['updatedAt']),
                      },
                    ]),

                    const SizedBox(height: 32),

                    // Accessible Roles Section
                    _buildSectionHeader(
                      'Role yang Dapat Diakses',
                      Icons.security,
                    ),
                    const SizedBox(height: 16),
                    _buildAccessibleRolesList(),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),

            // Footer
            Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: Color(0xFFF9FAFB),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text(
                      'Tutup',
                      style: TextStyle(
                        color: Color(0xFF6B7280),
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      // TODO: Navigate to edit page or show edit dialog
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE91E63),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 2,
                    ),
                    child: const Text(
                      'Edit Position',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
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
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: const Color(0xFFE91E63).withOpacity(0.1),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(icon, size: 16, color: const Color(0xFFE91E63)),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF111827),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoGrid(List<Map<String, String>> infoItems) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 3.5,
      ),
      itemCount: infoItems.length,
      itemBuilder: (context, index) {
        final item = infoItems[index];
        final isStatus = item['label'] == 'Status';
        final isActive = item['value'] == 'Aktif';

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isStatus
                  ? (isActive
                        ? const Color(0xFF10B981)
                        : const Color(0xFFEF4444))
                  : const Color(0xFFE5E7EB),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item['label']!,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF6B7280),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                item['value']!,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: isStatus
                      ? (isActive
                            ? const Color(0xFF10B981)
                            : const Color(0xFFEF4444))
                      : const Color(0xFF111827),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAccessibleRolesList() {
    // Debug: Tampilkan data position yang diterima
    print('DEBUG: Building accessible roles list');
    print('DEBUG: Position data: $position');
    print('DEBUG: position_role_trans: ${position['position_role_trans']}');

    // Ambil data role yang sebenarnya dari position
    final List<Map<String, dynamic>> accessibleRoles = [];

    if (position['position_role_trans'] != null) {
      final roleTrans = position['position_role_trans'] as List;
      print('DEBUG: Found ${roleTrans.length} role transactions');

      for (int i = 0; i < roleTrans.length; i++) {
        final trans = roleTrans[i];
        print('DEBUG: Role trans $i: $trans');

        if (trans['role'] != null && trans['is_allowed'] == 1) {
          final roleData = trans['role'] as Map<String, dynamic>;
          print('DEBUG: Role $i data: $roleData');

          accessibleRoles.add({
            'name': roleData['role_name'] ?? roleData['name'] ?? 'Unknown Role',
            'description': roleData['description'] ?? 'Role untuk akses sistem',
            'permissions': _getRolePermissions(roleData['role_id'] ?? ''),
            'isActive': true,
            'roleId': roleData['role_id'] ?? roleData['id'] ?? '',
          });

          print(
            'DEBUG: Added role: ${roleData['role_name'] ?? roleData['name']}',
          );
        } else {
          print(
            'DEBUG: Skipping role $i - role: ${trans['role']}, is_allowed: ${trans['is_allowed']}',
          );
        }
      }
    }

    print('DEBUG: Total accessible roles: ${accessibleRoles.length}');

    // Jika tidak ada role yang dapat diakses, tampilkan pesan
    if (accessibleRoles.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Column(
          children: [
            Icon(Icons.info_outline, size: 32, color: Colors.grey[400]),
            const SizedBox(height: 12),
            Text(
              'Tidak ada role yang dapat diakses',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Position ini belum memiliki role yang diaktifkan',
              style: TextStyle(fontSize: 12, color: Colors.grey[500]),
            ),
          ],
        ),
      );
    }

    return Column(
      children: accessibleRoles.map((role) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Color(0xFF10B981),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      role['name']?.toString() ?? '',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF111827),
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE0F2FE),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      role['roleId']?.toString() ?? '',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF0284C7),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                role['description']?.toString() ?? '',
                style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                children: (role['permissions'] as List<String>).map((
                  permission,
                ) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0FDF4),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      permission.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF10B981),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  // Helper method untuk mendapatkan permissions berdasarkan role ID
  List<String> _getRolePermissions(String roleId) {
    // Mapping permissions berdasarkan role ID
    switch (roleId.toLowerCase()) {
      case 'admin':
        return ['view', 'create', 'edit', 'delete', 'manage', 'approve'];
      case 'manager':
        return ['view', 'create', 'edit', 'approve'];
      case 'staff':
        return ['view', 'create', 'edit'];
      case 'viewer':
        return ['view', 'read'];
      default:
        return ['view', 'read'];
    }
  }

  String _formatDate(dynamic date) {
    if (date == null) return '-';

    try {
      if (date is String) {
        final parsedDate = DateTime.parse(date);
        return '${parsedDate.day}/${parsedDate.month}/${parsedDate.year} ${parsedDate.hour}:${parsedDate.minute}';
      } else if (date is DateTime) {
        return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute}';
      }
    } catch (e) {
      // Handle parsing error
    }

    return date.toString();
  }
}
