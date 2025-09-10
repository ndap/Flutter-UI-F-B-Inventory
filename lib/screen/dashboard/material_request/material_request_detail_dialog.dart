import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:haus/screen/dashboard/material_request/widgets/index.dart'
    as widgets;
import '../../../services/material_request_service.dart';
import '../../../services/authService/auth_service.dart';
import 'material_request_form_dialog.dart';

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
  String _currentUserPosition = '';

  String get _status =>
      (widget.request['status']?.toString() ?? '').toLowerCase().trim();
  String get _id => widget.request['id']?.toString() ?? '';

  @override
  void initState() {
    super.initState();
    _fetchUserPosition();
  }

  Future<void> _fetchUserPosition() async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) {
        print('DEBUG: No valid token found');
        return;
      }

      // Get current user info
      final userData = await AuthService.getTokenAndUserData();
      print('DEBUG: User data from AuthService: $userData');

      if (userData.isEmpty) {
        print('DEBUG: User data is empty');
        return;
      }

      // Extract user from the response
      final user = userData['user'];
      print('DEBUG: User object: $user');

      // Try multiple ways to get position data
      String positionName = '';

      // Method 1: user['position']['position_name']
      final position = user?['position'] as Map<String, dynamic>?;
      print('DEBUG: Position data (method 1): $position');
      if (position != null) {
        positionName = position['position_name']?.toString() ?? '';
      }

      // Method 2: user['position_name'] (direct)
      if (positionName.isEmpty) {
        positionName = user?['position_name']?.toString() ?? '';
        print('DEBUG: Position name (method 2): "$positionName"');
      }

      // Method 3: user['position'] as string
      if (positionName.isEmpty) {
        positionName = user?['position']?.toString() ?? '';
        print('DEBUG: Position name (method 3): "$positionName"');
      }

      print('DEBUG: Final position name: "$positionName"');

      // Fallback to SharedPreferences if position is still empty
      if (positionName.isEmpty) {
        print('DEBUG: Position is empty, trying SharedPreferences fallback');
        try {
          final prefs = await SharedPreferences.getInstance();
          final userString = prefs.getString('user');
          if (userString != null) {
            final userData = json.decode(userString);
            final user = userData['user'] ?? userData;
            String pos = '';
            final dynamic positionField = user['position'];
            if (positionField is Map) {
              pos = (positionField['position_name'] ?? '').toString();
            } else if (positionField is String) {
              pos = positionField;
            }
            if (pos.isNotEmpty) {
              positionName = pos;
              print(
                'DEBUG: Got position from SharedPreferences: "$positionName"',
              );
            }
          }
        } catch (e) {
          print('DEBUG: Error getting position from SharedPreferences: $e');
        }
      }

      if (mounted) {
        setState(() {
          _currentUserPosition = positionName.toLowerCase();
        });
        print('DEBUG: Set _currentUserPosition to: "$_currentUserPosition"');
      }
    } catch (e) {
      print('DEBUG: Error fetching user position: $e');
      // If error, default to empty position
      if (mounted) {
        setState(() {
          _currentUserPosition = '';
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
      Navigator.of(context).pop(true); // Return true to trigger refresh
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
      Navigator.of(context).pop(true); // Return true to trigger refresh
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

  bool _canApprove() {
    final status = _status;
    print(
      'DEBUG: _canApprove() - status: "$status", position: "$_currentUserPosition"',
    );
    if (status == 'pending') {
      final canApprove = _currentUserPosition == 'area manager';
      print('DEBUG: _canApprove() - canApprove: $canApprove');
      return canApprove;
    }
    return false;
  }

  bool _canReject() {
    final status = _status;
    print(
      'DEBUG: _canReject() - status: "$status", position: "$_currentUserPosition"',
    );
    // Cannot reject if already approved or already rejected
    if (status == 'approved area manager' || status == 'rejected') {
      print('DEBUG: _canReject() - cannot reject, status is approved/rejected');
      return false;
    }
    final canReject = _currentUserPosition == 'area manager';
    print('DEBUG: _canReject() - canReject: $canReject');
    return canReject;
  }

  bool _canEdit() {
    final status = _status;
    // Only allow edit if status is pending
    return status == 'pending';
  }

  Future<void> _showEditDialog() async {
    if (_id.isEmpty) return;

    // Import the form dialog
    final result = await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) =>
          MaterialRequestFormDialog(materialRequest: widget.request),
    );

    if (result == true) {
      // Close this dialog and refresh the parent
      Navigator.of(context).pop(true);
    }
  }

  Widget _buildBottomActionButtons(BuildContext context) {
    final canApprove = _canApprove();
    final canReject = _canReject();
    final canEdit = _canEdit();
    final status = _status;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          TextButton(
            onPressed: _isProcessing ? null : () => Navigator.of(context).pop(),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF6B7280),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            ),
            child: const Text(
              'Close',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ),
          Row(
            children: [
              // Edit button (only for pending requests)
              if (canEdit) ...[
                Container(
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF3B82F6), Color(0xFF2563EB)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF3B82F6).withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: _isProcessing ? null : _showEditDialog,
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
                                Icons.edit_outlined,
                                size: 18,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 6),
                              const Text(
                                'Edit',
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
                const SizedBox(width: 12),
              ],
              if (status == 'pending' && (canApprove || canReject)) ...[
                // Approve Button
                if (canApprove)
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
                          color: const Color(0xFF10B981).withOpacity(0.3),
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
                if (canApprove && canReject) const SizedBox(width: 12),
                // Reject Button
                if (canReject)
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
                          color: const Color(0xFFEF4444).withOpacity(0.3),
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
              ] else if (status == 'pending' && !(canApprove || canReject)) ...[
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
              ] else if (status == 'approved area manager') ...[
                // Show approved status
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFF10B981)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.check_circle,
                        size: 16,
                        color: Color(0xFF10B981),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Request has been approved',
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF10B981),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ] else if (status == 'rejected') ...[
                // Show rejected status
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEF4444).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFEF4444)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.cancel,
                        size: 16,
                        color: Color(0xFFEF4444),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Request has been rejected',
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFFEF4444),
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
    );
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
                          value: request['storeLocation'] != null
                              ? (request['storeLocation']['store_name'] ??
                                    'Unknown Store')
                              : (request['area'] != null
                                    ? (request['area']['area_name'] ??
                                          'Unknown Area')
                                    : (request['outlet'] ?? 'Unknown Outlet')),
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
                          value: request['createdByUser'] != null
                              ? (request['createdByUser']['fullName'] ??
                                    request['createdByUser']['full_name'] ??
                                    'Unknown User')
                              : (request['createdBy'] ?? 'Unknown User'),
                        ),
                        widgets.MaterialRequestInfoRow(
                          label: 'Created Date',
                          value: request['createdAt'] ?? 'N/A',
                        ),
                        if (request['storeLocation'] != null)
                          widgets.MaterialRequestInfoRow(
                            label: 'Store Location',
                            value:
                                request['storeLocation']['store_name'] ??
                                'Unknown Store',
                          ),
                        if (request['area'] != null)
                          widgets.MaterialRequestInfoRow(
                            label: 'Area',
                            value:
                                request['area']['area_name'] ?? 'Unknown Area',
                          ),
                        if (request['createdByUser'] != null &&
                            request['createdByUser']['position'] != null)
                          widgets.MaterialRequestInfoRow(
                            label: 'Position',
                            value:
                                request['createdByUser']['position']['position_name'] ??
                                'Unknown Position',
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
            _buildBottomActionButtons(context),
          ],
        ),
      ),
    );
  }
}
