import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../api.dart';
import '../../../models/direct_purchase.dart';
import '../../../services/direct_purchase_service.dart';
import '../../../widgets/snackbar_helper.dart';
import 'direct_purchase_form_dialog.dart';
import 'widgets/index.dart' as widgets;

// Constants
const List<String> _imageExtensions = ['.jpg', '.jpeg', '.png'];
const double _dialogWidth = 800;
const double _dialogHeight = 600;
const double _dialogMargin = 24;
const double _contentPadding = 24;
const double _borderRadius = 16;
const double _smallBorderRadius = 8;
const double _rejectDialogWidth = 400;
const double _iconSize = 18;
const double _smallIconSize = 20;
const double _largeIconSize = 64;

class DirectPurchaseDetailDialog extends StatefulWidget {
  final String purchaseId;
  const DirectPurchaseDetailDialog({super.key, required this.purchaseId});

  @override
  State<DirectPurchaseDetailDialog> createState() =>
      _DirectPurchaseDetailDialogState();
}

class _DirectPurchaseDetailDialogState
    extends State<DirectPurchaseDetailDialog> {
  // State variables
  DirectPurchase? _detail;
  bool _loading = true;
  String? _error;
  String _currentUserPosition = '';
  bool _isUpdatingStatus = false;

  @override
  void initState() {
    super.initState();
    _fetchUserPosition();
    _fetchDetail();
  }

  Future<void> _fetchUserPosition() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userString = prefs.getString('user');
      if (userString != null) {
        final userData = json.decode(userString);
        final user = userData['user'] ?? userData;
        final position = _extractUserPosition(user['position']);

        if (mounted) {
          setState(() {
            _currentUserPosition = position.toLowerCase();
          });
        }
      }
    } catch (e) {
      // Ignore error, use default empty position
    }
  }

  String _extractUserPosition(dynamic positionField) {
    if (positionField is Map) {
      return (positionField['position_name'] ?? '').toString();
    } else if (positionField is String) {
      return positionField;
    }
    return '';
  }

  Future<void> _fetchDetail() async {
    try {
      final response = await DirectPurchaseService.getDirectPurchaseDetail(
        widget.purchaseId,
      );

      if (mounted) {
        setState(() {
          if (response.success) {
            _detail = response.data;
            _loading = false;
          } else {
            _detail = null;
            _loading = false;
            _error = response.message ?? 'Data tidak ditemukan';
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _detail = null;
          _loading = false;
          _error = 'Error loading data: ${e.toString()}';
        });
      }
    }
  }

  void _showImageDialog(String imageUrl) {
    showDialog(
      context: context,
      builder: (context) => _ImageDialog(imageUrl: imageUrl),
    );
  }

  Future<void> _handleStatusUpdate(String status) async {
    String? reason;
    if (status == 'rejected') {
      reason = await _promptRejectReason();
      if (reason == null || reason.trim().isEmpty) return;
    }

    if (!mounted) return;

    setState(() => _isUpdatingStatus = true);

    try {
      final result = status == 'rejected'
          ? await _doRejectFlow(reason)
          : await _doApproveFlow();

      if (!mounted) return;

      setState(() => _isUpdatingStatus = false);

      if (result?.success == true) {
        setState(() => _detail = result!.data);
        context.showSuccessSnackBar(
          'Status updated: ${_detail?.status ?? status}',
        );
        Navigator.of(context).pop(true);
      } else {
        context.showErrorSnackBar(result?.message ?? 'Failed to update status');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isUpdatingStatus = false);
        context.showErrorSnackBar('Error: ${e.toString()}');
      }
    }
  }

  Future<ApiResult<DirectPurchase?>?> _doApproveFlow() async {
    if (_detail == null) return null;
    final status = _detail!.status;
    if (status == 'pending') {
      return DirectPurchaseService.approveAM(_detail!.directPurchaseId!);
    } else if (status == 'approved_am') {
      return DirectPurchaseService.approveSCM(_detail!.directPurchaseId!);
    } else if (status == 'approved_scm') {
      return DirectPurchaseService.approveACC(_detail!.directPurchaseId!);
    }
    return null;
  }

  Future<ApiResult<DirectPurchase?>?> _doRejectFlow([String? reason]) async {
    if (_detail == null) return null;
    return DirectPurchaseService.reject(
      _detail!.directPurchaseId!,
      reason: reason ?? 'Rejected via UI',
    );
  }

  Future<String?> _promptRejectReason() async {
    try {
      final controller = TextEditingController();
      final result = await showDialog<String>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            width: _rejectDialogWidth,
            padding: const EdgeInsets.all(_contentPadding),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(_borderRadius),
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
                        borderRadius: BorderRadius.circular(_smallBorderRadius),
                      ),
                      child: const Icon(
                        Icons.cancel_outlined,
                        color: Color(0xFFEF4444),
                        size: _smallIconSize,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Reject Direct Purchase',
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
                  'Please provide a reason for rejecting this direct purchase:',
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
                      borderRadius: BorderRadius.circular(_smallBorderRadius),
                      borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(_smallBorderRadius),
                      borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(_smallBorderRadius),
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
                          'Reject Purchase',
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
    } catch (e) {
      return null;
    }
  }

  Future<void> _showEditDialog() async {
    if (_detail == null) return;
    final result = await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => DirectPurchaseFormDialog(directPurchase: _detail!),
    );
    if (result == true) {
      _fetchDetail();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        width: _dialogWidth,
        height: _dialogHeight,
        margin: const EdgeInsets.all(_dialogMargin),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(_borderRadius),
        ),
        child: Column(
          children: [
            // Header
            widgets.DirectPurchaseDialogHeader(
              title: 'Direct Purchase Detail',
              subtitle: _detail?.directPurchaseId ?? widget.purchaseId,
              icon: Icons.receipt_long,
              onClose: () => Navigator.of(context).pop(),
            ),
            // Content
            Expanded(
              child: _loading
                  ? _buildLoadingState()
                  : _error != null
                  ? _buildErrorState()
                  : _detail == null
                  ? _buildNotFoundState()
                  : _buildDetailContent(),
            ),
            // Actions
            if (_detail != null) _buildBottomActionButtons(context),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(_contentPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Purchase Info Section
          widgets.DirectPurchaseInfoSection(
            title: 'Purchase Information',
            icon: Icons.info_outline,
            children: [
              widgets.DirectPurchaseInfoRow(
                label: 'Purchase Number',
                value: _detail!.directPurchaseId ?? 'N/A',
              ),
              widgets.DirectPurchaseInfoRow(
                label: 'Purchase Date',
                value: _formatDate(_detail!.purchaseDate),
              ),
              widgets.DirectPurchaseInfoRow(
                label: 'Supplier',
                value: _detail!.purchaseStoreName,
              ),
              widgets.DirectPurchaseInfoRow(
                label: 'Type',
                value: _detail!.expense?.expenseName ?? 'N/A',
              ),
              widgets.DirectPurchaseInfoRow(
                label: 'Status',
                value: _detail!.status,
                isStatus: true,
                status: _detail!.status,
              ),
              widgets.DirectPurchaseInfoRow(
                label: 'Total Amount',
                value: _detail!.getFormattedTotalAmount(),
              ),
              if (_detail!.notes?.isNotEmpty == true)
                widgets.DirectPurchaseInfoRow(
                  label: 'Notes',
                  value: _detail!.notes!,
                ),
            ],
          ),
          // Attachments Section
          if (_detail!.attachments.isNotEmpty)
            widgets.DirectPurchaseInfoSection(
              title: 'Purchase Proofs (${_detail!.attachments.length})',
              icon: Icons.attachment_outlined,
              children: [
                ..._detail!.attachments.map(
                  (attachment) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(
                        color: const Color(0xFFE5E7EB),
                        width: 1,
                      ),
                      borderRadius: BorderRadius.circular(_smallBorderRadius),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _isImageUrl(
                                _resolveAttachmentUrl(attachment.attachmentUrl),
                              )
                              ? Icons.image_outlined
                              : Icons.insert_drive_file_outlined,
                          color:
                              _isImageUrl(
                                _resolveAttachmentUrl(attachment.attachmentUrl),
                              )
                              ? Colors.blue[600]
                              : const Color(0xFF6B7280),
                          size: _iconSize,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                attachment.attachmentName ?? 'Attachment',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF111827),
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (_isImageUrl(
                                _resolveAttachmentUrl(attachment.attachmentUrl),
                              ))
                                const Text(
                                  'Image file',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF6B7280),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        _buildAttachmentButton(attachment.attachmentUrl),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          // Items Section
          widgets.DirectPurchaseInfoSection(
            title: 'Purchased Items',
            icon: Icons.list_alt,
            children: [
              if (_detail!.details.isNotEmpty) ...[
                ..._detail!.details.asMap().entries.map((entry) {
                  int index = entry.key;
                  var item = entry.value;
                  return Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(
                        color: const Color(0xFFE5E7EB),
                        width: 1,
                      ),
                      borderRadius: BorderRadius.circular(_smallBorderRadius),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: const Color(0xFFE91E63).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(
                                  _smallBorderRadius,
                                ),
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
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.getItemName(),
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF111827),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Code: ${item.item?.itemId ?? 'N/A'}',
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
                                  '${item.quantity} ${item.getItemUnitForDirectPurchase()}',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF111827),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  item.getFormattedItemPrice(),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF6B7280),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        if (item.getPurchaseProof() != null) ...[
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: () {
                                final raw = item.getPurchaseProof()!;
                                final url = Api.getAttachmentUrl(raw);
                                final isImage = _isImageUrl(url);
                                _handleOpenAttachment(url, isImage);
                              },
                              icon: const Icon(Icons.image_outlined, size: 18),
                              label: const Text('Lihat Bukti Pembelian'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFFE91E63),
                                side: const BorderSide(
                                  color: Color(0xFFE91E63),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    _smallBorderRadius,
                                  ),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                }),
              ] else ...[
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'No items found',
                    style: TextStyle(fontSize: 16, color: Color(0xFF6B7280)),
                  ),
                ),
              ],
            ],
          ),
          // User Info Section
          if (_detail!.createdBy != null)
            widgets.DirectPurchaseInfoSection(
              title: 'User Information',
              icon: Icons.person_outline,
              children: [
                widgets.DirectPurchaseInfoRow(
                  label: 'Created By',
                  value: _detail!.createdBy ?? 'Unknown User',
                ),
                widgets.DirectPurchaseInfoRow(
                  label: 'Created Date',
                  value: _formatDate(_detail!.purchaseDate),
                ),
              ],
            ),
          // Rejection Info Section - Only show if status is reject/rejected
          if (_detail!.isRejected &&
              (_detail!.rejectedById != null ||
                  _detail!.rejectedAt != null ||
                  _detail!.rejectedReason != null))
            widgets.DirectPurchaseInfoSection(
              title: 'Rejection Information',
              icon: Icons.cancel_outlined,
              children: [
                if (_detail!.rejectedByName != null)
                  widgets.DirectPurchaseInfoRow(
                    label: 'Rejected By',
                    value: _detail!.rejectedByName!,
                  ),
                if (_detail!.rejectedAt != null)
                  widgets.DirectPurchaseInfoRow(
                    label: 'Rejected At',
                    value: _formatDate(_detail!.rejectedAt!),
                  ),
                if (_detail!.rejectedReason != null)
                  Container(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 100,
                              child: Text(
                                'Reason:',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: const Color(0xFF6B7280),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Flexible(
                              child: Container(
                                constraints: const BoxConstraints(
                                  minWidth: 200,
                                  maxWidth: 400,
                                ),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFEE2E2),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: const Color(
                                      0xFFEF4444,
                                    ).withOpacity(0.3),
                                  ),
                                ),
                                child: Text(
                                  _detail!.rejectedReason!,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFFEF4444),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFE91E63)),
            ),
            SizedBox(height: 16),
            Text(
              'Memuat detail Direct Purchase...',
              style: TextStyle(fontSize: 16, color: Color(0xFF6B7280)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: _largeIconSize,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            Text(
              'Error: $_error',
              style: const TextStyle(color: Colors.red),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _fetchDetail,
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotFoundState() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inbox_outlined,
              size: _largeIconSize,
              color: Color(0xFFE2E8F0),
            ),
            SizedBox(height: 16),
            Text(
              'Data tidak ditemukan',
              style: TextStyle(fontSize: 16, color: Color(0xFF64748B)),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(String dateString) {
    try {
      return DateFormat('dd MMMM yyyy').format(DateTime.parse(dateString));
    } catch (e) {
      return dateString;
    }
  }

  String _resolveAttachmentUrl(String? raw) {
    return Api.getAttachmentUrl(raw);
  }

  bool _isImageUrl(String url) {
    final lower = url.toLowerCase();
    return _imageExtensions.any((ext) => lower.endsWith(ext)) ||
        lower.contains('=image');
  }

  Widget _buildAttachmentButton(String? attachmentUrl) {
    final url = _resolveAttachmentUrl(attachmentUrl);
    final isImage = _isImageUrl(url);

    return OutlinedButton.icon(
      onPressed: () => _handleOpenAttachment(url, isImage),
      icon: Icon(isImage ? Icons.image_outlined : Icons.link, size: 18),
      label: Text(isImage ? 'Lihat' : 'Salin URL'),
      style: OutlinedButton.styleFrom(
        foregroundColor: const Color(0xFFE91E63),
        side: const BorderSide(color: Color(0xFFE91E63)),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_smallBorderRadius),
        ),
      ),
    );
  }

  Future<void> _handleOpenAttachment(String url, bool isImage) async {
    if (url.isEmpty) {
      context.showErrorSnackBar('URL attachment tidak valid');
      return;
    }

    if (isImage) {
      _showImageDialog(url);
      return;
    }

    try {
      await Clipboard.setData(ClipboardData(text: url));
      context.showInfoSnackBar('URL purchase proof disalin ke clipboard');
    } catch (e) {
      context.showErrorSnackBar('Gagal menyalin URL: ${e.toString()}');
    }
  }

  Widget _buildBottomActionButtons(BuildContext context) {
    final canApprove = _canApprove();
    final canReject = _canReject();
    final status = _detail!.status.toLowerCase();

    return widgets.DirectPurchaseActionButtons(
      status: status,
      canApprove: canApprove,
      canReject: canReject,
      isLoading: _isUpdatingStatus,
      onClose: () => Navigator.of(context).pop(),
      onApprove: () => _handleStatusUpdate('approved'),
      onReject: () => _handleStatusUpdate('rejected'),
    );
  }

  bool _canApprove() {
    if (_detail == null) return false;
    final status = _detail!.status.toLowerCase();
    if (status == 'pending') {
      return _currentUserPosition == 'area manager';
    }
    if (status == 'approved_am') {
      return _currentUserPosition == 'scm' ||
          _currentUserPosition == 'supply chain' ||
          _currentUserPosition == 'supply chain management';
    }
    if (status == 'approved_scm') {
      return _currentUserPosition == 'accounting' ||
          _currentUserPosition == 'acc';
    }
    return false;
  }

  bool _canReject() {
    if (_detail == null) return false;
    final status = _detail!.status.toLowerCase();
    // Cannot reject if already approved or already rejected
    if (status == 'approved' || status == 'reject' || status == 'rejected') {
      return false;
    }
    return _currentUserPosition == 'area manager' ||
        _currentUserPosition == 'accounting' ||
        _currentUserPosition == 'scm' ||
        _currentUserPosition == 'supply chain' ||
        _currentUserPosition == 'supply chain management';
  }
}

class _ImageDialog extends StatefulWidget {
  final String imageUrl;

  const _ImageDialog({required this.imageUrl});

  @override
  State<_ImageDialog> createState() => _ImageDialogState();
}

class _ImageDialogState extends State<_ImageDialog> {
  bool _loading = true;
  String? _error;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.black,
      child: Stack(
        children: [
          InteractiveViewer(child: _buildImageWidget()),
          Positioned(
            top: 16,
            right: 16,
            child: IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close, color: Colors.white),
              style: IconButton.styleFrom(
                backgroundColor: Colors.black54,
                shape: const CircleBorder(),
              ),
            ),
          ),
          Positioned(
            top: 16,
            left: 16,
            child: IconButton(
              onPressed: () async {
                try {
                  await Clipboard.setData(ClipboardData(text: widget.imageUrl));
                  if (context.mounted) {
                    context.showInfoSnackBar('URL gambar disalin ke clipboard');
                  }
                } catch (e) {
                  if (context.mounted) {
                    context.showErrorSnackBar('Gagal menyalin URL');
                  }
                }
              },
              icon: const Icon(Icons.copy, color: Colors.white),
              style: IconButton.styleFrom(
                backgroundColor: Colors.black54,
                shape: const CircleBorder(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageWidget() {
    if (_loading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Colors.white),
            SizedBox(height: 16),
            Text('Memuat gambar...', style: TextStyle(color: Colors.white)),
          ],
        ),
      );
    }

    if (_error != null) {
      return _buildErrorWidget();
    }

    return Image.network(
      widget.imageUrl,
      fit: BoxFit.contain,
      headers: const {'Accept': 'image/*', 'User-Agent': 'Flutter App'},
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) {
          setState(() => _loading = false);
          return child;
        }
        return const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: Colors.white),
              SizedBox(height: 16),
              Text('Memuat gambar...', style: TextStyle(color: Colors.white)),
            ],
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        setState(() {
          _loading = false;
          _error = error.toString();
        });
        return _buildErrorWidget();
      },
    );
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: Colors.white, size: 48),
            const SizedBox(height: 16),
            const Text(
              'Gagal memuat gambar',
              style: TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 8),
            Text(
              'URL: ${widget.imageUrl.length > 50 ? '${widget.imageUrl.substring(0, 50)}...' : widget.imageUrl}',
              style: const TextStyle(color: Colors.white70, fontSize: 12),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: () {
                    setState(() {
                      _loading = true;
                      _error = null;
                    });
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Coba Lagi'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () async {
                    try {
                      await Clipboard.setData(
                        ClipboardData(text: widget.imageUrl),
                      );
                      if (context.mounted) {
                        context.showInfoSnackBar(
                          'URL disalin ke clipboard. Buka di browser untuk melihat gambar.',
                        );
                      }
                    } catch (e) {
                      if (context.mounted) {
                        context.showErrorSnackBar('Gagal menyalin URL');
                      }
                    }
                  },
                  icon: const Icon(Icons.open_in_browser),
                  label: const Text('Buka di Browser'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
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
