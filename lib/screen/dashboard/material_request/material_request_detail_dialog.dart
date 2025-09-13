import 'package:flutter/material.dart';
import 'package:haus/screen/dashboard/material_request/widgets/index.dart'
    as widgets;
import '../../../widgets/components/snackbar_helper.dart';
import '../../../services/generalService/material_request_service.dart';
import '../../../services/user/auth_service.dart';
import 'material_request_form_dialog.dart';
import 'user_position_utils.dart';
import 'dialog_utils.dart';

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
      final result = await UserPositionUtils.fetchUserPosition();
      if (mounted) {
        setState(() {
          _currentUserPosition = result['positionName'].toLowerCase();
        });
      }
    } catch (e) {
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
      context.showSuccessSnackBar('Material request approved');
    } catch (e) {
      if (!mounted) return;
      context.showErrorSnackBar('Gagal approve: ${e.toString()}');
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
      context.showWarningSnackBar('Material request rejected');
    } catch (e) {
      if (!mounted) return;
      context.showErrorSnackBar('Gagal reject: ${e.toString()}');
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
    if (status == 'pending') {
      return _currentUserPosition == 'area manager';
    }
    return false;
  }

  bool _canReject() {
    final status = _status;
    if (status == 'approved area manager' || status == 'rejected') {
      return false;
    }
    return _currentUserPosition == 'area manager';
  }

  bool _canEdit() {
    final status = _status;
    return status == 'pending';
  }

  Future<void> _showEditDialog() async {
    if (_id.isEmpty) return;

    final result = await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) =>
          MaterialRequestFormDialog(materialRequest: widget.request),
    );

    if (result == true) {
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
              if (canEdit) ...[
                DialogUtils.buildEditButton(
                  onPressed: _isProcessing ? null : _showEditDialog,
                  isLoading: _isProcessing,
                ),
                const SizedBox(width: 12),
              ],
              if (status == 'pending' && (canApprove || canReject)) ...[
                if (canApprove)
                  DialogUtils.buildApproveButton(
                    onPressed: _isProcessing ? null : _approve,
                    isLoading: _isProcessing,
                  ),
                if (canApprove && canReject) const SizedBox(width: 12),
                if (canReject)
                  DialogUtils.buildRejectButton(
                    onPressed: _isProcessing ? null : _reject,
                    isLoading: _isProcessing,
                  ),
              ] else if (status == 'pending' && !(canApprove || canReject)) ...[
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
            widgets.MaterialRequestDialogHeader(
              title: 'Material Request Detail',
              subtitle: request['docNum'] ?? 'MR-000000',
              icon: Icons.inventory_2,
              onClose: () => Navigator.of(context).pop(),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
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
            _buildBottomActionButtons(context),
          ],
        ),
      ),
    );
  }
}
