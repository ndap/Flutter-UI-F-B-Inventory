import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../../models/direct_purchase.dart';
import '../../../models/item.dart';
import '../../../services/direct_purchase_service.dart';
import '../../../widgets/loading_widgets.dart';
import 'direct_purchase_form_dialog.dart';
import 'widgets/status_badge.dart';
import 'widgets/index.dart' as widgets;

class DirectPurchaseDetailDialog extends StatefulWidget {
  final String purchaseId;
  const DirectPurchaseDetailDialog({super.key, required this.purchaseId});

  @override
  State<DirectPurchaseDetailDialog> createState() =>
      _DirectPurchaseDetailDialogState();
}

class _DirectPurchaseDetailDialogState
    extends State<DirectPurchaseDetailDialog> {
  DirectPurchase? _detail;
  bool _loading = true;
  String? _error;
  String _currentUserPosition = '';
  bool _isUpdatingStatus = false;

  // Constants untuk styling yang konsisten
  static const _primaryColor = Color(0xFFE91E63);
  static const _borderRadius = 12.0;
  static const _primaryTextColor = Color(0xFF1E293B);
  static const _secondaryTextColor = Color(0xFF64748B);
  static const _backgroundColor = Color(0xFFF8FAFC);
  static const _borderColor = Color(0xFFE2E8F0);

  @override
  void initState() {
    super.initState();
    _fetchUserPosition();
    _fetchDetail();
  }

  Future<void> _fetchUserPosition() async {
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
      setState(() {
        _currentUserPosition = pos.toLowerCase();
      });
    }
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
            _useDummyData();
          }
        });
      }
    } catch (e) {
      if (mounted) {
        _useDummyData();
      }
    }
  }

  void _useDummyData() {
    final statuses = [
      'pending',
      'approved',
      'rejected',
      'approved_am',
      'approved_scm',
    ];
    // Dummy handler tidak digunakan lagi untuk string id; tandai error saja

    setState(() {
      _detail = null;
      _loading = false;
      _error = 'Data tidak ditemukan';
    });
  }

  void _showImageDialog(String imageUrl) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.black,
        child: Stack(
          children: [
            InteractiveViewer(
              child: Image.network(
                imageUrl,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.error_outline,
                          color: Colors.white,
                          size: 48,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'Gagal memuat gambar',
                          style: TextStyle(color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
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
          ],
        ),
      ),
    );
  }

  Future<void> _handleStatusUpdate(String status) async {
    if (status == 'rejected') {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_borderRadius),
          ),
          title: const Text(
            'Konfirmasi Reject',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: const Text(
            'Apakah Anda yakin ingin menolak (reject) Direct Purchase ini?',
          ),
          actions: [
            _buildButton(
              'Batal',
              () => Navigator.pop(context, false),
              isOutlined: true,
            ),
            _buildButton(
              'Reject',
              () => Navigator.pop(context, true),
              color: Colors.red,
            ),
          ],
        ),
      );
      if (confirm != true) return;
    }

    if (!mounted) return;

    setState(() => _isUpdatingStatus = true);

    try {
      final result = status == 'approved'
          ? await _doApproveFlow()
          : await _doRejectFlow();

      if (!mounted) return;

      setState(() => _isUpdatingStatus = false);

      if (result?.success == true) {
        setState(() => _detail = result!.data);
        _showMessage(
          'Status updated: ${_detail?.status ?? status}',
          isSuccess: true,
        );
        Navigator.of(context).pop(true);
      } else {
        _showMessage(
          result?.message ?? 'Failed to update status',
          isSuccess: false,
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isUpdatingStatus = false);
        _showMessage('Error: ${e.toString()}', isSuccess: false);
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

  Future<ApiResult<DirectPurchase?>?> _doRejectFlow() async {
    if (_detail == null) return null;
    return DirectPurchaseService.reject(
      _detail!.directPurchaseId!,
      reason: 'Rejected via UI',
    );
  }

  Widget _buildButton(
    String text,
    VoidCallback? onPressed, {
    bool isOutlined = false,
    Color? color,
    bool isLoading = false,
    IconData? icon,
  }) {
    final buttonColor = color ?? _primaryColor;

    if (isOutlined) {
      return OutlinedButton(
        onPressed: isLoading ? null : onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: _secondaryTextColor,
          side: const BorderSide(color: _borderColor),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_borderRadius),
          ),
        ),
        child: isLoading
            ? SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(
                    _secondaryTextColor,
                  ),
                  strokeWidth: 2.0,
                ),
              )
            : Text(text),
      );
    }

    return ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: buttonColor,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_borderRadius),
        ),
      ),
      child: isLoading
          ? SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                strokeWidth: 2.0,
              ),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 18),
                  const SizedBox(width: 8),
                ],
                Text(text),
              ],
            ),
    );
  }

  void _showMessage(String message, {bool isSuccess = true}) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(
                isSuccess ? Icons.check_circle : Icons.error_outline,
                color: Colors.white,
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(message)),
            ],
          ),
          backgroundColor: isSuccess ? Colors.green : Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_borderRadius),
          ),
        ),
      );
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

  Future<void> _handleForceDelete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_borderRadius),
        ),
        title: const Text(
          'Hapus Permanen',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Data yang dihapus permanen tidak dapat dikembalikan. Lanjutkan?',
        ),
        actions: [
          _buildButton(
            'Batal',
            () => Navigator.pop(context, false),
            isOutlined: true,
          ),
          _buildButton(
            'Hapus Permanen',
            () => Navigator.pop(context, true),
            color: Colors.red,
          ),
        ],
      ),
    );
    if (confirm != true) return;

    setState(() => _isUpdatingStatus = true);

    try {
      final result = await DirectPurchaseService.deleteDirectPurchase(
        widget.purchaseId.toString(),
      );
      setState(() => _isUpdatingStatus = false);

      if (result.success) {
        Navigator.of(context).pop(true);
        _showMessage('Data berhasil dihapus permanen.', isSuccess: true);
      } else {
        _showMessage(
          result.message ?? 'Gagal menghapus permanen',
          isSuccess: false,
        );
      }
    } catch (e) {
      setState(() => _isUpdatingStatus = false);
      _showMessage('Error: ${e.toString()}', isSuccess: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(40),
      child: LoadingWidgets.loadingOverlay(
        isLoading: _isUpdatingStatus,
        loadingMessage: 'Memproses permintaan...',
        overlayColor: Colors.white.withOpacity(0.8),
        child: Container(
          width: 800,
          constraints: const BoxConstraints(maxHeight: 800, maxWidth: 800),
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
            children: [
              _buildHeader(context),
              Flexible(
                child: _loading
                    ? _buildLoadingState()
                    : _error != null
                    ? _buildErrorState()
                    : _detail == null
                    ? _buildNotFoundState()
                    : _buildDetailContent(),
              ),
              if (_detail != null) _buildBottomActionButtons(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildActionButtons(),
          _buildPurchaseInfo(),
          const SizedBox(height: 24),
          if (_detail?.attachment != null) _buildAttachmentSection(),
          if (_detail?.attachment != null) const SizedBox(height: 24),
          _buildItemsList(),
          if (_detail!.createdBy != null) ...[
            const SizedBox(height: 24),
            _buildUserInfo(),
          ],
          _buildDeleteButton(),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    if (_detail == null) return const SizedBox.shrink();

    final status = _detail!.status.toLowerCase();
    final canEdit = status == 'pending';

    if (!canEdit) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: _buildButton(
        'Edit',
        _showEditDialog,
        color: Colors.blue,
        isLoading: _isUpdatingStatus,
        icon: Icons.edit,
      ),
    );
  }

  Widget _buildDeleteButton() {
    if (_detail == null) return const SizedBox.shrink();

    final status = _detail!.status.toLowerCase();
    final canDelete =
        status == 'rejected' &&
        (_currentUserPosition == 'area manager' ||
            _currentUserPosition == 'accounting');

    if (!canDelete) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: SizedBox(
        width: double.infinity,
        child: _buildButton(
          'Hapus Permanen',
          _handleForceDelete,
          color: Colors.red,
          isLoading: _isUpdatingStatus,
          icon: Icons.delete_forever,
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(_borderRadius),
          topRight: Radius.circular(_borderRadius),
        ),
        border: const Border(bottom: BorderSide(color: _borderColor, width: 1)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(_borderRadius),
            ),
            child: Icon(Icons.receipt_long, color: _primaryColor, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Direct Purchase Detail',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: _primaryTextColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _detail?.directPurchaseId ?? widget.purchaseId,
                  style: const TextStyle(
                    fontSize: 16,
                    color: _secondaryTextColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(
              Icons.close_rounded,
              color: _secondaryTextColor,
              size: 24,
            ),
            style: IconButton.styleFrom(
              backgroundColor: _backgroundColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(_borderRadius),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return LoadingWidgets.loadingState(
      message: 'Memuat detail Direct Purchase...',
      indicatorSize: 56.0,
      showBackground: false,
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Error: $_error',
              style: const TextStyle(color: Colors.red),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            _buildButton('Coba Lagi', _fetchDetail),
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
            Icon(Icons.inbox_outlined, size: 64, color: _borderColor),
            SizedBox(height: 16),
            Text(
              'Data tidak ditemukan',
              style: TextStyle(fontSize: 16, color: _secondaryTextColor),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPurchaseInfo() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _backgroundColor,
        borderRadius: BorderRadius.circular(_borderRadius),
        border: Border.all(color: _borderColor, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Purchase Information', Icons.info_outline),
          const SizedBox(height: 16),
          _buildDesktopInfoLayout(),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: _primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(_borderRadius),
          ),
          child: Icon(icon, color: _primaryColor, size: 20),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: _primaryTextColor,
          ),
        ),
      ],
    );
  }

  Widget _buildDesktopInfoLayout() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildInfoItem(
                'No. Direct Purchase',
                _detail!.directPurchaseId ?? 'N/A',
              ),
            ),
            const SizedBox(width: 24),
            Expanded(
              child: _buildInfoItem(
                'Tanggal',
                _formatDate(_detail!.purchaseDate),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildInfoItem('Supplier', _detail!.purchaseStoreName),
            ),
            const SizedBox(width: 24),
            Expanded(
              child: _buildInfoItem(
                'Tipe',
                _detail!.expense?.expenseName ?? 'N/A',
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: _buildInfoItem('Status', '', isStatus: true)),
            const SizedBox(width: 24),
            Expanded(
              child: _buildInfoItem(
                'Total',
                _detail!.getFormattedTotalAmount(),
              ),
            ),
          ],
        ),
        if (_detail!.notes?.isNotEmpty == true) ...[
          const SizedBox(height: 16),
          _buildInfoItem('Catatan', _detail!.notes!),
        ],
      ],
    );
  }

  String _formatDate(String dateString) {
    try {
      return DateFormat('dd MMMM yyyy').format(DateTime.parse(dateString));
    } catch (e) {
      return dateString;
    }
  }

  // Attachment (Purchase Proof)
  Widget _buildAttachmentSection() {
    final attachment = _detail!.attachment!;
    final url = _resolveAttachmentUrl(attachment.attachmentUrl);
    final fileName = attachment.attachmentName ?? url.split('/').last;
    final isImage = _isImageUrl(url);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _backgroundColor,
        borderRadius: BorderRadius.circular(_borderRadius),
        border: Border.all(color: _borderColor, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Purchase Proof', Icons.attachment_outlined),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.insert_drive_file_outlined,
                color: _secondaryTextColor,
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  fileName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: _primaryTextColor,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 12),
              OutlinedButton.icon(
                onPressed: () => _handleOpenAttachment(url, isImage),
                icon: Icon(
                  isImage ? Icons.image_outlined : Icons.link,
                  size: 18,
                ),
                label: Text(isImage ? 'Lihat' : 'Salin URL'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _primaryColor,
                  side: const BorderSide(color: _primaryColor),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(_borderRadius),
                  ),
                ),
              ),
            ],
          ),
          if (isImage) ...[
            const SizedBox(height: 12),
            GestureDetector(
              onTap: () => _handleOpenAttachment(url, isImage),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  url,
                  height: 160,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: 160,
                    color: Colors.white,
                    alignment: Alignment.center,
                    child: const Text('Gagal memuat preview'),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _resolveAttachmentUrl(String? raw) {
    if (raw == null || raw.isEmpty) return '';
    if (raw.startsWith('http://') || raw.startsWith('https://')) return raw;
    // fallback ke storage lokal default (sesuaikan base URL backend jika perlu)
    return 'http://192.168.1.10:8000/storage/$raw';
  }

  bool _isImageUrl(String url) {
    final lower = url.toLowerCase();
    return lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg') ||
        lower.endsWith('.png') ||
        lower.contains('=image');
  }

  Future<void> _handleOpenAttachment(String url, bool isImage) async {
    if (url.isEmpty) return;
    if (isImage) {
      _showImageDialog(url);
      return;
    }
    await Clipboard.setData(ClipboardData(text: url));
    _showMessage('URL purchase proof disalin ke clipboard');
  }

  Widget _buildInfoItem(String label, String value, {bool isStatus = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: _secondaryTextColor,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          if (isStatus)
            _buildStatusBadge(_detail!.status)
          else
            Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: _primaryTextColor,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    if (status.toLowerCase() == 'approved' &&
        (_detail!.hasAreaManagerApproval ||
            _detail!.hasSCMApproval ||
            _detail!.hasAccountingApproval)) {
      String approver =
          _detail!.approvedAmBy ??
          _detail!.approvedScmBy ??
          _detail!.approvedAccBy ??
          'Unknown';
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFFF0FDF4),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.check_circle_rounded,
              color: Color(0xFF16A34A),
              size: 16,
            ),
            const SizedBox(height: 6),
            Text(
              'APPROVED by $approver',
              style: const TextStyle(
                color: Color(0xFF16A34A),
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ],
        ),
      );
    }
    return DirectPurchaseStatusBadge(status: status);
  }

  Widget _buildItemsList() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(_borderRadius),
        border: Border.all(color: _borderColor, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: _backgroundColor,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(_borderRadius),
                topRight: Radius.circular(_borderRadius),
              ),
            ),
            child: _buildSectionHeader(
              'Items Purchased (${_detail!.details.length})',
              Icons.inventory_2_outlined,
            ),
          ),
          if (_loading)
            Padding(
              padding: const EdgeInsets.all(20),
              child: LoadingWidgets.shimmerLoading(
                itemCount: 2,
                itemHeight: 100.0,
              ),
            )
          else
            ..._detail!.details.asMap().entries.map(
              (entry) => _buildItemCard(entry.value, entry.key),
            ),
        ],
      ),
    );
  }

  Widget _buildItemCard(item, int index) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: index == _detail!.details.length - 1
                ? Colors.transparent
                : _borderColor,
            width: 1,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  item.getItemName(),
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    color: _primaryTextColor,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _primaryColor,
                  borderRadius: BorderRadius.circular(_borderRadius),
                ),
                child: Text(
                  item.getItemUnitForDirectPurchase().isNotEmpty
                      ? item.getItemUnitForDirectPurchase()
                      : 'Unit',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          if (item.getItemDescription().isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              item.getItemDescription(),
              style: const TextStyle(color: _secondaryTextColor, fontSize: 14),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              _buildInfoChip('Qty: ${item.quantity}', const Color(0xFF10B981)),
              const SizedBox(width: 12),
              _buildInfoChip(
                item.getFormattedItemPrice(),
                const Color(0xFF3B82F6),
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
                  final url = raw.startsWith('http')
                      ? raw
                      : 'http://192.168.1.10:8000/storage/$raw';
                  final isImage = _isImageUrl(url);
                  _handleOpenAttachment(url, isImage);
                },
                icon: const Icon(Icons.image_outlined, size: 18),
                label: const Text('Lihat Bukti Pembelian'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _primaryColor,
                  side: const BorderSide(color: _primaryColor),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(_borderRadius),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoChip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(_borderRadius),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildUserInfo() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(_borderRadius),
        border: Border.all(color: const Color(0xFFFDE68A), width: 1),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFD97706).withOpacity(0.1),
              borderRadius: BorderRadius.circular(_borderRadius),
            ),
            child: const Icon(
              Icons.person_outline,
              color: Color(0xFFD97706),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Created By',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF92400E),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _detail!.createdBy ?? '-',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF92400E),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActionButtons(BuildContext context) {
    final canApprove = _canApprove();
    final canReject = _canReject();

    return widgets.DetailActionButtons(
      status: _detail!.status,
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
    if (status == 'approved') return false;
    return _currentUserPosition == 'area manager' ||
        _currentUserPosition == 'accounting' ||
        _currentUserPosition == 'scm' ||
        _currentUserPosition == 'supply chain' ||
        _currentUserPosition == 'supply chain management';
  }
}
