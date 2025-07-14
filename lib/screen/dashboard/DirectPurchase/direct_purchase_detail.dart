import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../../models/direct_purchase.dart';
import '../../../services/direct_purchase_service.dart';
import 'edit_direct_purchase_dialog.dart';

class DirectPurchaseDetailDialog extends StatefulWidget {
  final int purchaseId;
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
      // Jika struktur userData ada field user, ambil dari situ
      final user = userData['user'] ?? userData;
      setState(() {
        _currentUserPosition = (user['position'] ?? '').toLowerCase();
      });
    }
  }

  Future<void> _fetchDetail() async {
    try {
      final detail = await DirectPurchaseService.getDirectPurchaseDetail(
        widget.purchaseId,
      );
      if (mounted) {
        setState(() {
          _detail = detail;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _loading = false;
        });
      }
    }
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
      // Tampilkan dialog konfirmasi tanpa input remarks
      final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          title: const Text(
            'Konfirmasi Reject',
            style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF111827)),
          ),
          content: const Text('Apakah Anda yakin ingin menolak (reject) Direct Purchase ini? Data akan berpindah ke tab Rejected.'),
          actions: [
            OutlinedButton(
              onPressed: () => Navigator.pop(context, false),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF6B7280),
                side: const BorderSide(color: Color(0xFFE5E7EB)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('Reject'),
            ),
          ],
        ),
      );
      if (confirm != true) return;
    }

    if (!mounted) return;

    setState(() {
      _isUpdatingStatus = true;
    });

    try {
      final result = await DirectPurchaseService.updateStatus(
        id: widget.purchaseId,
        status: status,
        remarks: null, // Tidak perlu remarks untuk reject
      );

      if (!mounted) return;

      setState(() {
        _isUpdatingStatus = false;
      });

      if (result['success'] == true) {
        // Data tetap ada, hanya status berubah menjadi rejected
        setState(() {
          _detail = DirectPurchase.fromJson(result['data']);
        });
        _showSuccessMessage('Status updated: ${result['data']['status']}');
        Navigator.of(context).pop(true); // Tutup dialog, trigger refresh list
      } else {
        _showErrorMessage(result['message'] ?? 'Failed to update status');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isUpdatingStatus = false;
        });
        _showErrorMessage('Error: ${e.toString()}');
      }
    }
  }

  Future<void> _handleRevision() async {
    final remarks = await _showRemarksDialog(required: true);
    if (remarks == null || remarks.trim().isEmpty) {
      _showErrorMessage('Remarks wajib diisi untuk revisi.');
      return;
    }

    setState(() {
      _isUpdatingStatus = true;
    });

    try {
      final result = await DirectPurchaseService.revision(
        id: widget.purchaseId,
        remarks: remarks,
      );

      if (mounted) {
        setState(() {
          _isUpdatingStatus = false;
        });
      }

      if (result['success'] == true) {
        if (mounted) {
          Navigator.of(context).pop(true); // Tutup dialog, trigger refresh
        }
      } else {
        _showErrorMessage(result['message'] ?? 'Failed to move to revision');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isUpdatingStatus = false;
        });
        _showErrorMessage('Error: ${e.toString()}');
      }
    }
  }

  Future<String?> _showRemarksDialog({bool required = false}) async {
    return showDialog<String>(
      context: context,
      builder: (context) {
        final controller = TextEditingController();
        final formKey = GlobalKey<FormState>();
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: const Text(
            'Tambahkan Catatan',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Color(0xFF111827),
            ),
          ),
          content: Form(
            key: formKey,
            child: TextFormField(
              controller: controller,
              decoration: InputDecoration(
                hintText: 'Catatan${required ? " (wajib diisi)" : " (opsional)"}',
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
                  borderSide: const BorderSide(color: Color(0xFFE91E63)),
                ),
              ),
              maxLines: 3,
              validator: required
                  ? (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Remarks wajib diisi';
                      }
                      return null;
                    }
                  : null,
            ),
          ),
          actions: [
            OutlinedButton(
              onPressed: () => Navigator.pop(context, null),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF6B7280),
                side: const BorderSide(color: Color(0xFFE5E7EB)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                if (!required || formKey.currentState?.validate() == true) {
                  Navigator.pop(context, controller.text);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE91E63),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  void _showSuccessMessage(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white),
              const SizedBox(width: 8),
              Expanded(child: Text(message)),
            ],
          ),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
    }
  }

  void _showErrorMessage(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error_outline, color: Colors.white),
              const SizedBox(width: 8),
              Expanded(child: Text(message)),
            ],
          ),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
    }
  }

  // Tambahkan fungsi untuk membuka dialog edit
  Future<void> _showEditDialog() async {
    if (_detail == null) return;
    final result = await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => EditDirectPurchaseDialog(
        directPurchase: _detail!,
      ),
    );
    if (result == true) {
      // Refresh detail setelah edit
      _fetchDetail();
    }
  }

  Future<void> _handleForceDelete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text(
          'Hapus Permanen',
          style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF111827)),
        ),
        content: const Text('Data yang dihapus permanen tidak dapat dikembalikan. Lanjutkan?'),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(context, false),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF6B7280),
              side: const BorderSide(color: Color(0xFFE5E7EB)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Hapus Permanen'),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    setState(() {
      _isUpdatingStatus = true;
    });

    try {
      final result = await DirectPurchaseService.forceDelete(widget.purchaseId);

      setState(() {
        _isUpdatingStatus = false;
      });

      if (result['success'] == true) {
        Navigator.of(context).pop(true); // Tutup dialog, trigger refresh list
        _showSuccessMessage('Data berhasil dihapus permanen.');
      } else {
        _showErrorMessage(result['message'] ?? 'Gagal menghapus permanen');
      }
    } catch (e) {
      setState(() {
        _isUpdatingStatus = false;
      });
      _showErrorMessage('Error: ${e.toString()}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.of(context).size.height * 0.85;

    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight, maxWidth: 520),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: Colors.white,
            ),
            child: Column(
              children: [
                // Header
                _buildHeader(),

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

                // Footer
                if (_detail != null) _buildFooter(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFE5E7EB))),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFE91E63),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.receipt_long,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Detail Direct Purchase',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF111827),
              ),
            ),
          ),
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close, color: Color(0xFF6B7280)),
            style: IconButton.styleFrom(
              backgroundColor: const Color(0xFFF9FAFB),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Loading...', style: TextStyle(color: Color(0xFF6B7280))),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Color(0xFFEF4444)),
            const SizedBox(height: 16),
            Text(
              'Error: $_error',
              style: const TextStyle(color: Color(0xFFEF4444)),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _fetchDetail,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE91E63),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotFoundState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox_outlined, size: 64, color: Color(0xFFE5E7EB)),
          SizedBox(height: 16),
          Text(
            'Data tidak ditemukan',
            style: TextStyle(fontSize: 16, color: Color(0xFF6B7280)),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailContent() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return _buildErrorState();
    }
    if (_detail == null) {
      return _buildNotFoundState();
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // --- Tombol Edit untuk status draft ---
          if (_detail!.status.toLowerCase() == 'draft')
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: ElevatedButton.icon(
                icon: const Icon(Icons.edit, size: 18),
                label: const Text('Edit'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: _isUpdatingStatus ? null : _showEditDialog,
              ),
            ),

          // --- Tombol Revision untuk status pending ---
          if (_detail!.status.toLowerCase() == 'pending')
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: ElevatedButton.icon(
                icon: const Icon(Icons.edit, size: 18),
                label: const Text('Revision'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: _isUpdatingStatus
                    ? null
                    : () => _handleRevision(),
              ),
            ),

          // Basic Info
          _buildInfoCard(),

          const SizedBox(height: 20),

          // Items Section
          const Text(
            'Items',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 12),

          ..._detail!.items.map((item) => _buildItemCard(item)),

          // User Info
          if (_detail!.user != null) ...[
            const SizedBox(height: 16),
            _buildUserInfo(),
          ],

          // Tombol Hapus Permanen untuk status rejected
          if (_detail!.status.toLowerCase() == 'rejected' &&
              (_currentUserPosition == 'area manager' || _currentUserPosition == 'accounting'))
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: ElevatedButton.icon(
                icon: const Icon(Icons.delete_forever, size: 18),
                label: const Text('Hapus Permanen'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: _isUpdatingStatus ? null : _handleForceDelete,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildInfoCard() {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildInfoRow(
              'No. Direct Purchase',
              'DP-${DateTime.now().year}-${_detail!.id?.toString().padLeft(4, '0') ?? '0000'}',
            ),
            _buildInfoRow('Supplier', _detail!.supplier),
            _buildInfoRow(
              'Tanggal',
              DateFormat(
                'dd MMMM yyyy',
              ).format(DateTime.parse(_detail!.purchaseDate)),
            ),
            _buildInfoRow('Tipe', _detail!.expenseType),
            _buildInfoRow(
              'Status',
              _detail!.status.toLowerCase() == 'approved'
                  ? (_detail!.approvedByUser != null && _detail!.approvedByUser!['position'] != null
                      ? 'APPROVED by ${_detail!.approvedByUser!['position'].toString().replaceFirstMapped(RegExp(r'^\w'), (m) => m[0]!.toUpperCase())}'
                      : 'APPROVED')
                  : _detail!.status[0].toUpperCase() + _detail!.status.substring(1),
            ),
            if (_detail!.remarks != null && _detail!.remarks!.isNotEmpty)
              _buildInfoRow('Remarks', _detail!.remarks!),
            _buildInfoRow(
              'Total',
              NumberFormat.currency(
                locale: 'id_ID',
                symbol: 'Rp ',
              ).format(double.tryParse(_detail!.totalAmount) ?? 0),
            ),
            if (_detail!.notes != null && _detail!.notes!.isNotEmpty)
              _buildInfoRow('Catatan', _detail!.notes!),
          ],
        ),
      ),
    );
  }

  Widget _buildItemList(List<DirectPurchaseItem> items) {
  return ListView.builder(
    shrinkWrap: true,
    itemCount: items.length,
    itemBuilder: (context, index) {
      final item = items[index];
      return ListTile(
        title: Text(item.itemName),
        subtitle: Text('${item.quantity} ${item.unit}'),
        trailing: Text(NumberFormat.currency(
          locale: 'id_ID',
          symbol: 'Rp ',
          decimalDigits: 0,
        ).format(double.tryParse(item.unitPrice) ?? 0)),
      );
    },
  );
}

  Widget _buildItemCard(item) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Stack(
          children: [
            // Unit di pojok kanan atas
            Positioned(
              top: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE91E63),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  item.unit ?? '-',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    overflow: TextOverflow.ellipsis,
                  ),
                  maxLines: 1,
                ),
              ),
            ),
            // Konten utama
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 2), // beri jarak agar tidak ketumpuk unit
                Text(
                  item.itemName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    color: Color(0xFF111827),
                  ),
                ),
                if (item.description.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    item.description,
                    style: const TextStyle(color: Color(0xFF6B7280)),
                  ),
                ],
                const SizedBox(height: 8),
                Row(
                  children: [
                    _buildChip('Qty: ${item.quantity}'),
                    const SizedBox(width: 8),
                    _buildChip(
                      'Harga: ${NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ').format(double.tryParse(item.unitPrice) ?? 0)}',
                    ),
                  ],
                ),
                if (item.purchaseProof != null) ...[
                  const SizedBox(height: 12),
                  _buildProofButton(item.purchaseProof!),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProofButton(String purchaseProof) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () {
          final url = purchaseProof.startsWith('http')
              ? purchaseProof
              : 'http://192.168.1.20:8000/storage/$purchaseProof';
          _showImageDialog(url);
        },
        icon: const Icon(Icons.image, size: 18),
        label: const Text('Lihat Bukti'),
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFFE91E63),
          side: const BorderSide(color: Color(0xFFE91E63)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    );
  }

  Widget _buildUserInfo() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          const Icon(Icons.person, size: 18, color: Color(0xFF6B7280)),
          const SizedBox(width: 8),
          Text(
            'Created by: ${_detail!.user?['name'] ?? '-'}',
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              color: Color(0xFF374151),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    final isPending = _detail?.status.toLowerCase() == 'pending';
    final canApprove = _canApprove();
    final canReject = (_currentUserPosition == 'area manager' || _currentUserPosition == 'accounting');

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0xFFE5E7EB))),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(16),
          bottomRight: Radius.circular(16),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          // Jika bisa approve, urutan: Reject - Approve
          if (isPending && canApprove && canReject) ...[
            ElevatedButton(
              onPressed: _isUpdatingStatus
                  ? null
                  : () => _handleStatusUpdate('rejected'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: _isUpdatingStatus
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.close, size: 18),
                        SizedBox(width: 4),
                        Text('Reject'),
                      ],
                    ),
            ),
            const SizedBox(width: 12),
            ElevatedButton(
              onPressed: _isUpdatingStatus
                  ? null
                  : () => _handleStatusUpdate('approved'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: _isUpdatingStatus
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check, size: 18),
                        SizedBox(width: 4),
                        Text('Approve'),
                      ],
                    ),
            ),
          ]
          // Jika tidak bisa approve, hanya Reject (dan hanya jika area manager/accounting)
          else if (isPending && !canApprove && canReject) ...[
            ElevatedButton(
              onPressed: _isUpdatingStatus
                  ? null
                  : () => _handleStatusUpdate('rejected'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: _isUpdatingStatus
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.close, size: 18),
                        SizedBox(width: 4),
                        Text('Reject'),
                      ],
                    ),
            ),
          ]
          // Jika bukan pending, tidak ada tombol apapun
        ],
      ),
    );
  }

  bool _canApprove() {
    // Tambahkan pengecekan status draft
    if (_detail?.status.toLowerCase() == 'draft') {
      return false;
    }
    return (_currentUserPosition == 'area manager' ||
            _currentUserPosition == 'accounting') &&
        !_detail!.status.toLowerCase().contains('approved');
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: const TextStyle(
                color: Color(0xFF6B7280),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: Color(0xFF374151),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          color: Color(0xFF374151),
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
