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

  String get _status =>
      (widget.request['status']?.toString() ?? '').toLowerCase();
  String get _id => widget.request['id']?.toString() ?? '';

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

  Future<void> _delete() async {
    if (_id.isEmpty) return;
    final confirmed = await _confirmDelete();
    if (confirmed != true) return;
    setState(() => _isProcessing = true);
    try {
      final token = await AuthService.getValidToken();
      if (token == null) throw Exception('Token tidak valid');
      final service = MaterialRequestService(token);
      await service.delete(_id);
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Material request deleted'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal delete: ${e.toString()}'),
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
      builder: (ctx) => AlertDialog(
        title: const Text('Reject Reason'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Masukkan alasan penolakan',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text),
            child: const Text('Kirim'),
          ),
        ],
      ),
    );
    controller.dispose();
    return result;
  }

  Future<bool?> _confirmDelete() {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Material Request'),
        content: const Text('Yakin ingin menghapus material request ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Hapus'),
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
                    child: const Text('Close'),
                  ),
                  Row(
                    children: [
                      if (_status == 'pending') ...[
                        ElevatedButton(
                          onPressed: _isProcessing ? null : _approve,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF10B981),
                            foregroundColor: Colors.white,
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
                              : const Text('Approve'),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton(
                          onPressed: _isProcessing ? null : _reject,
                          child: _isProcessing
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text('Reject'),
                        ),
                        const SizedBox(width: 8),
                        TextButton(
                          onPressed: _isProcessing ? null : _delete,
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFFEF4444),
                          ),
                          child: _isProcessing
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text('Delete'),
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
