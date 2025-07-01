import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../../models/direct_purchase.dart';
import '../../../services/direct_purchase_service.dart';
import 'package:intl/date_symbol_data_local.dart';

class DirectPurchaseDetailDialog extends StatefulWidget {
  final int purchaseId;
  const DirectPurchaseDetailDialog({Key? key, required this.purchaseId}) : super(key: key);

  @override
  State<DirectPurchaseDetailDialog> createState() => _DirectPurchaseDetailDialogState();
}

class _DirectPurchaseDetailDialogState extends State<DirectPurchaseDetailDialog> {
  DirectPurchase? _detail;
  bool _loading = true;
  String? _error;
  String? _currentUserPosition; // Tambahkan ini

  @override
  void initState() {
    super.initState();
    fetchDetail();
    _getCurrentUserPosition();
  }

  Future<void> _getCurrentUserPosition() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString('user');
    if (userJson != null) {
      final userMap = Map<String, dynamic>.from(jsonDecode(userJson));
      setState(() {
        _currentUserPosition = userMap['position']?.toString().toLowerCase().trim();
      });
    }
  }

  Future<void> fetchDetail() async {
    try {
      final detail = await DirectPurchaseService.getDirectPurchaseDetail(widget.purchaseId);
      setState(() {
        _detail = detail;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  void _showImageDialog(String imageUrl) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.black,
        child: InteractiveViewer(
          child: Image.network(
            imageUrl,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) => const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Gagal memuat gambar', style: TextStyle(color: Colors.white)),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleStatusUpdate(String status) async {
    String? remarks;
    // Optional: Tampilkan dialog input remarks jika ingin
    if (status == 'approved') {
      remarks = await showDialog<String>(
        context: context,
        builder: (context) {
          final controller = TextEditingController();
          return AlertDialog(
            title: Text('Tambahkan Catatan'),
            content: TextField(
              controller: controller,
              decoration: const InputDecoration(hintText: 'Catatan (opsional)'),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, null),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, controller.text),
                child: const Text('OK'),
              ),
            ],
          );
        },
      );
    }

    final result = await DirectPurchaseService.updateStatus(
      id: widget.purchaseId,
      status: status,
      remarks: remarks,
    );

    if (result['success'] == true) {
      setState(() {
        _detail = DirectPurchase.fromJson(result['data']);
        if (status == 'approved') {
          final pos = _currentUserPosition ?? '';
          _detail = _detail!.copyWith(
            status: '${status.toUpperCase()} by $pos',
          );
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Status updated: ${result['data']['status']}')),
      );
      // Tutup dialog dan kirim sinyal refresh
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'] ?? 'Failed to update status'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.of(context).size.height * 0.85;
    final theme = Theme.of(context);

    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight, maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? Text(_error!, style: const TextStyle(color: Colors.red))
                    : _detail == null
                        ? const Text('Data tidak ditemukan')
                        : SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Header
                                Row(
                                  children: [
                                    Icon(Icons.receipt_long, color: theme.primaryColor, size: 28),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        'Detail Direct Purchase',
                                        style: theme.textTheme.titleMedium?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: theme.primaryColor,
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete, color: Colors.red),
                                      tooltip: 'Delete',
                                      onPressed: () async {
                                        final confirm = await showDialog<bool>(
                                          context: context,
                                          builder: (context) => AlertDialog(
                                            title: const Text('Konfirmasi Hapus'),
                                            content: const Text('Apakah Anda yakin ingin menghapus Direct Purchase ini?'),
                                            actions: [
                                              TextButton(
                                                onPressed: () => Navigator.pop(context, false),
                                                child: const Text('Batal'),
                                              ),
                                              ElevatedButton(
                                                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                                                onPressed: () => Navigator.pop(context, true),
                                                child: const Text('Hapus'),
                                              ),
                                            ],
                                          ),
                                        );
                                        if (confirm == true) {
                                          final success = await DirectPurchaseService.deleteDirectPurchase(_detail!.id!);
                                          if (success) {
                                            if (mounted) {
                                              Navigator.of(context).pop(true); // Tutup dialog & trigger refresh
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                const SnackBar(content: Text('Direct Purchase berhasil dihapus')),
                                              );
                                            }
                                          } else {
                                            if (mounted) {
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                const SnackBar(content: Text('Gagal menghapus Direct Purchase'), backgroundColor: Colors.red),
                                              );
                                            }
                                          }
                                        }
                                      },
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 20),
                                // Info
                                _buildInfoRow('No Direct Purchase', _detail!.no ?? '-'),
                                _buildInfoRow('Supplier', _detail!.supplier),
                                _buildInfoRow(
                                  'Tanggal',
                                  DateFormat('dd MMMM yyyy').format(DateTime.parse(_detail!.purchaseDate)),
                                ),
                                _buildInfoRow('Tipe', _detail!.expenseType),
                                _buildInfoRow(
                                  'Status',
                                  _detail!.status.toLowerCase() == 'approved' && _detail!.user?['position'] != null
                                    ? 'APPROVED by ${_detail!.user?['position']}'
                                    : _detail!.status[0].toUpperCase() + _detail!.status.substring(1),
                                ),
                                if (_detail!.remarks != null && _detail!.remarks!.isNotEmpty)
                                  _buildInfoRow('Remarks', _detail!.remarks!),
                                _buildInfoRow(
                                  'Total',
                                  NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ').format(double.tryParse(_detail!.totalAmount) ?? 0),
                                ),
                                if (_detail!.notes != null && _detail!.notes!.isNotEmpty)
                                  _buildInfoRow('Catatan', _detail!.notes!),
                                const SizedBox(height: 16),
                                Divider(color: Colors.grey[300]),
                                const SizedBox(height: 8),
                                Text('Items', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                                const SizedBox(height: 8),
                                ..._detail!.items.map((item) => Card(
                                      margin: const EdgeInsets.only(bottom: 12),
                                      elevation: 1,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(item.itemName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                                            const SizedBox(height: 2),
                                            Text(item.description, style: const TextStyle(color: Color(0xFF6B7280))),
                                            const SizedBox(height: 6),
                                            Row(
                                              children: [
                                                _buildChip('Qty: ${item.quantity}'),
                                                const SizedBox(width: 8),
                                                _buildChip('Harga: ${NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ').format(double.tryParse(item.unitPrice) ?? 0)}'),
                                              ],
                                            ),
                                            if (item.purchaseProof != null)
                                              Padding(
                                                padding: const EdgeInsets.only(top: 8),
                                                child: TextButton.icon(
                                                  icon: const Icon(Icons.image, size: 18),
                                                  style: TextButton.styleFrom(
                                                    foregroundColor: theme.primaryColor,
                                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                  ),
                                                  onPressed: () {
                                                    final url = item.purchaseProof!.startsWith('http')
                                                        ? item.purchaseProof!
                                                        : 'http://192.168.1.19:8000/storage/${item.purchaseProof}';
                                                    _showImageDialog(url);
                                                  },
                                                  label: const Text('Lihat Bukti'),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    )),
                                Divider(color: Colors.grey[300]),
                                if (_detail!.user != null)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.person, size: 18, color: Color(0xFF6B7280)),
                                        const SizedBox(width: 6),
                                        Text('User: ${_detail!.user?['name'] ?? '-'}', style: const TextStyle(fontWeight: FontWeight.w500)),
                                      ],
                                    ),
                                  ),
                                const SizedBox(height: 20),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      ElevatedButton.icon(
                                        icon: const Icon(Icons.close, size: 18),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: theme.primaryColor,
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                        ),
                                        onPressed: () => Navigator.of(context).pop(),
                                        label: const Text('Tutup'),
                                      ),
                                      if ((_currentUserPosition == 'area manager' || _currentUserPosition == 'accounting') &&
                                          !_detail!.status.toLowerCase().contains('approved'))
                                        ...[
                                          const SizedBox(width: 12),
                                          ElevatedButton.icon(
                                            icon: const Icon(Icons.check, size: 18),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.green,
                                              foregroundColor: Colors.white,
                                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                            ),
                                            onPressed: () => _handleStatusUpdate('approved'),
                                            label: const Text('Approve'),
                                          ),
                                        ]
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: const TextStyle(color: Color(0xFF6B7280), fontSize: 14),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 14,
                color: Color(0xFF374151),
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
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
        style: const TextStyle(fontSize: 12, color: Color(0xFF374151)),
      ),
    );
  }
}