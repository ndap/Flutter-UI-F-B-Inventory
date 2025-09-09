import 'package:flutter/material.dart';
import 'package:haus/screen/dashboard/material_request/widgets/index.dart'
    as widgets;
import '../../../services/material_request_service.dart';
import '../../../services/authService/auth_service.dart';

class MaterialRequestDetailDialog extends StatefulWidget {
  final Map<String, dynamic> request;

  const MaterialRequestDetailDialog({super.key, required this.request});

  @override
  State<MaterialRequestDetailDialog> createState() =>
      _MaterialRequestDetailDialogState();
}

class _MaterialRequestDetailDialogState
    extends State<MaterialRequestDetailDialog> {
  bool _isProcessing = false;
  bool _canApprove = false;
  bool _canReject = false;

  String get _status =>
      (widget.request['status']?.toString() ?? '').toLowerCase();
  String get _id => widget.request['id']?.toString() ?? '';

  @override
  void initState() {
    super.initState();
    _checkUserPermissions();
  }

  Future<void> _checkUserPermissions() async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) return;

      // Get current user info
      final userData = await AuthService.getTokenAndUserData();
      if (userData.isEmpty) return;

      // Check user role/permissions
      final userRole = userData['role']?.toString().toLowerCase() ?? '';
      final userPermissions = userData['permissions'] as List<dynamic>? ?? [];

      // Define roles that can approve/reject material requests
      final canApproveRoles = [
        'area_manager',
        'manager',
        'admin',
        'super_admin',
        'scm_manager',
        'purchasing_manager',
      ];

      // Define permissions that allow approve/reject
      final canApprovePermissions = [
        'material_request.approve',
        'material_request.manage',
        'material_request.admin',
        'approve.material_request',
        'manage.material_request',
      ];

      // Check if user has role or permission to approve/reject
      final hasRoleAccess = canApproveRoles.contains(userRole);
      final hasPermissionAccess = userPermissions.any(
        (permission) =>
            canApprovePermissions.contains(permission.toString().toLowerCase()),
      );

      if (mounted) {
        setState(() {
          _canApprove = hasRoleAccess || hasPermissionAccess;
          _canReject = hasRoleAccess || hasPermissionAccess;
        });
      }
    } catch (e) {
      // If error checking permissions, default to no access
      if (mounted) {
        setState(() {
          _canApprove = false;
          _canReject = false;
        });
      }
    }
  }

  Future<void> _approve() async {
    if (_id.isEmpty) return;
    setState(() => _isProcessing = true);
    try {
      final token = await AuthService.getValidToken();
      if (token == null) throw Exception('Token tidak valid');
      final service = MaterialRequestService(token);
      await service.approveAreaManager(_id);
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Material request approved'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal approve: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Future<void> _reject() async {
    if (_id.isEmpty) return;
    final reason = await _promptRejectReason();
    if (reason == null || reason.trim().isEmpty) return;
    setState(() => _isProcessing = true);
    try {
      final token = await AuthService.getValidToken();
      if (token == null) throw Exception('Token tidak valid');
      final service = MaterialRequestService(token);
      await service.reject(_id, rejectedReason: reason.trim());
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Material request rejected'),
          backgroundColor: Colors.orange,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal reject: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Future<String?> _promptRejectReason() async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          width: 400,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEF4444).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.cancel_outlined,
                      color: Color(0xFFEF4444),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Reject Material Request',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF111827),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              // Content
              const Text(
                'Please provide a reason for rejecting this material request:',
                style: TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'Enter rejection reason...',
                  hintStyle: const TextStyle(color: Color(0xFF9CA3AF)),
                  filled: true,
                  fillColor: const Color(0xFFF9FAFB),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(
                      color: Color(0xFFEF4444),
                      width: 2,
                    ),
                  ),
                  contentPadding: const EdgeInsets.all(12),
                ),
              ),
              const SizedBox(height: 24),
              // Actions
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFF6B7280),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                    ),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    height: 36,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFEF4444), Color(0xFFDC2626)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(6),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFEF4444).withOpacity(0.3),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(ctx).pop(controller.text),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        foregroundColor: Colors.white,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                      ),
                      child: const Text(
                        'Reject Request',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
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
    controller.dispose();
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final request = widget.request;
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        width: 800,
        height: 600,
        margin: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            // Header
            widgets.MaterialRequestDialogHeader(
              title: 'Material Request Detail',
              subtitle: request['docNum'] ?? 'MR-000000',
              icon: Icons.inventory_2,
              onClose: () => Navigator.of(context).pop(),
            ),
            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Request Info Section
                    widgets.MaterialRequestInfoSection(
                      title: 'Request Information',
                      icon: Icons.info_outline,
                      children: [
                        widgets.MaterialRequestInfoRow(
                          label: 'Request Number',
                          value: request['docNum'] ?? 'MR-000000',
                        ),
                        widgets.MaterialRequestInfoRow(
                          label: 'Request Date',
                          value: request['date'] ?? 'N/A',
                        ),
                        widgets.MaterialRequestInfoRow(
                          label: 'Due Date',
                          value: request['dueDate'] ?? 'N/A',
                        ),
                        widgets.MaterialRequestInfoRow(
                          label: 'Outlet/Store',
                          value: request['outlet'] ?? 'Unknown Outlet',
                        ),
                        widgets.MaterialRequestInfoRow(
                          label: 'Status',
                          value: request['status'] ?? 'Pending',
                          isStatus: true,
                          status: request['status'] ?? 'Pending',
                        ),
                        if (request['notes']?.toString().isNotEmpty ?? false)
                          widgets.MaterialRequestInfoRow(
                            label: 'Notes',
                            value: request['notes'] ?? '',
                          ),
                      ],
                    ),
                    // Items Section
                    widgets.MaterialRequestInfoSection(
                      title: 'Requested Items',
                      icon: Icons.list_alt,
                      children: [
                        if (request['items'] != null) ...[
                          ...(request['items'] as List).asMap().entries.map((
                            entry,
                          ) {
                            int index = entry.key;
                            Map<String, dynamic> item = entry.value;
                            return Container(
                              padding: const EdgeInsets.all(12),
                              margin: const EdgeInsets.only(bottom: 8),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                border: Border.all(
                                  color: const Color(0xFFE5E7EB),
                                  width: 1,
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      color: const Color(
                                        0xFFE91E63,
                                      ).withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Center(
                                      child: Text(
                                        '${index + 1}',
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFFE91E63),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item['itemName'] ?? 'Unknown Item',
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFF111827),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Code: ${item['itemCode'] ?? 'N/A'}',
                                          style: const TextStyle(
                                            fontSize: 14,
                                            color: Color(0xFF6B7280),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        '${item['qty'] ?? '0'} ${item['uom'] ?? 'PCS'}',
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF111827),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      const Text(
                                        'Quantity',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFF6B7280),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          }),
                        ] else ...[
                          const Padding(
                            padding: EdgeInsets.all(16),
                            child: Text(
                              'No items found',
                              style: TextStyle(
                                fontSize: 16,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    // User Info Section
                    widgets.MaterialRequestInfoSection(
                      title: 'User Information',
                      icon: Icons.person_outline,
                      children: [
                        widgets.MaterialRequestInfoRow(
                          label: 'Created By',
                          value: request['createdBy'] ?? 'Unknown User',
                        ),
                        widgets.MaterialRequestInfoRow(
                          label: 'Created Date',
                          value: request['createdAt'] ?? 'N/A',
                        ),
                        if (request['approvedBy'] != null)
                          widgets.MaterialRequestInfoRow(
                            label: 'Approved By',
                            value: request['approvedBy'] ?? 'N/A',
                          ),
                        if (request['approvedAt'] != null)
                          widgets.MaterialRequestInfoRow(
                            label: 'Approved Date',
                            value: request['approvedAt'] ?? 'N/A',
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            // Actions
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: _isProcessing
                        ? null
                        : () => Navigator.of(context).pop(),
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFF6B7280),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                    ),
                    child: const Text(
                      'Close',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      if (_status == 'pending' &&
                          (_canApprove || _canReject)) ...[
                        // Approve Button
                        if (_canApprove)
                          Container(
                            height: 40,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF10B981), Color(0xFF059669)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(
                                    0xFF10B981,
                                  ).withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: ElevatedButton(
                              onPressed: _isProcessing ? null : _approve,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                foregroundColor: Colors.white,
                                shadowColor: Colors.transparent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 8,
                                ),
                              ),
                              child: _isProcessing
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.check_circle_outline,
                                          size: 18,
                                          color: Colors.white,
                                        ),
                                        const SizedBox(width: 6),
                                        const Text(
                                          'Approve',
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                        if (_canApprove && _canReject)
                          const SizedBox(width: 12),
                        // Reject Button
                        if (_canReject)
                          Container(
                            height: 40,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFEF4444), Color(0xFFDC2626)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(
                                    0xFFEF4444,
                                  ).withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: ElevatedButton(
                              onPressed: _isProcessing ? null : _reject,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                foregroundColor: Colors.white,
                                shadowColor: Colors.transparent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 8,
                                ),
                              ),
                              child: _isProcessing
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.cancel_outlined,
                                          size: 18,
                                          color: Colors.white,
                                        ),
                                        const SizedBox(width: 6),
                                        const Text(
                                          'Reject',
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                      ] else if (_status == 'pending' &&
                          !(_canApprove || _canReject)) ...[
                        // Show message for users without access
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3F4F6),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFE5E7EB)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.info_outline,
                                size: 16,
                                color: const Color(0xFF6B7280),
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'You don\'t have permission to approve/reject this request',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF6B7280),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
