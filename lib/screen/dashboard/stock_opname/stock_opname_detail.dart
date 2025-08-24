import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../../models/stock_opname.dart';
import '../../../services/stock_opname_service.dart';
import '../../../utils/responsive.dart';
import '../../../utils/number_utils.dart';
import 'widgets/index.dart' as widgets;

class StockOpnameDetailDialog extends StatefulWidget {
  final int opnameId;
  const StockOpnameDetailDialog({super.key, required this.opnameId});

  @override
  State<StockOpnameDetailDialog> createState() =>
      _StockOpnameDetailDialogState();
}

class _StockOpnameDetailDialogState extends State<StockOpnameDetailDialog> {
  StockOpname? _detail;
  bool _loading = true;
  String? _error;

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
      setState(() {});
    }
  }

  Future<void> _fetchDetail() async {
    try {
      final detail = await StockOpnameService.getStockOpnameDetail(
        widget.opnameId,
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

  @override
  Widget build(BuildContext context) {
    final bool isMobile = Responsive.isMobile(context);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.all(isMobile ? 16 : 40),
      child: Container(
        width: isMobile ? double.infinity : 800,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.9,
          maxWidth: isMobile ? double.infinity : 800,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(isMobile ? 16 : 20),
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
            _buildHeader(context, isMobile),
            Flexible(
              child: _loading
                  ? _buildLoadingState()
                  : _error != null
                  ? _buildErrorState()
                  : _detail == null
                  ? _buildNotFoundState()
                  : SingleChildScrollView(
                      padding: EdgeInsets.all(isMobile ? 20 : 32),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildOpnameInfo(isMobile),
                          const SizedBox(height: 24),
                          _buildItemsList(isMobile),
                          const SizedBox(height: 24),
                          _buildUserInfo(isMobile),
                        ],
                      ),
                    ),
            ),
            if (_detail != null) _buildActionButtons(context, isMobile),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isMobile) {
    return widgets.StockOpnameDialogHeader(
      title: 'Stock Opname Detail',
      subtitle: _detail != null
          ? _detail!.opnameNumber
          : 'SO-${widget.opnameId.toString().padLeft(6, '0')}',
      icon: Icons.inventory_2,
      onClose: () => Navigator.of(context).pop(),
      isMobile: isMobile,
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
              'Memuat detail...',
              style: TextStyle(color: Color(0xFF6B7280), fontSize: 14),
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
            Icon(Icons.inbox_outlined, size: 64, color: Color(0xFFE5E7EB)),
            SizedBox(height: 16),
            Text(
              'Data tidak ditemukan',
              style: TextStyle(fontSize: 16, color: Color(0xFF6B7280)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOpnameInfo(bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          widgets.StockOpnameInfoSection(
            title: 'Opname Information',
            icon: Icons.info_outline,
            isMobile: isMobile,
            children: [
              widgets.StockOpnameInfoRow(
                label: 'No. Opname',
                value: _detail!.opnameNumber,
                isMobile: isMobile,
              ),
              widgets.StockOpnameInfoRow(
                label: 'Outlet',
                value: _detail!.outletName,
                isMobile: isMobile,
              ),
              widgets.StockOpnameInfoRow(
                label: 'Tanggal',
                value: DateFormat(
                  'dd MMMM yyyy',
                ).format(DateTime.parse(_detail!.opnameDate)),
                isMobile: isMobile,
              ),
              widgets.StockOpnameInfoRow(
                label: 'Status',
                value: '',
                isStatus: true,
                status: _detail!.status,
                isMobile: isMobile,
              ),
              widgets.StockOpnameInfoRow(
                label: 'Total Items',
                value: _detail!.totalItems.toString(),
                isMobile: isMobile,
              ),
              widgets.StockOpnameInfoRow(
                label: 'Total Variance',
                value: _detail!.totalVariance.toString(),
                isMobile: isMobile,
              ),
              widgets.StockOpnameInfoRow(
                label: 'Total Variance Amount',
                value: NumberUtils.formatCurrency(_detail!.totalVarianceAmount),
                isMobile: isMobile,
              ),
              if (_detail!.notes.isNotEmpty)
                widgets.StockOpnameInfoRow(
                  label: 'Catatan',
                  value: _detail!.notes,
                  isMobile: isMobile,
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    String displayText =
        status.toLowerCase() == 'approved' && _detail!.approvedBy != null
        ? 'APPROVED by ${_detail!.approvedBy}'
        : status[0].toUpperCase() + status.substring(1);

    return widgets.StockOpnameStatusBadge(
      status: displayText,
      isCompact: false,
    );
  }

  Widget _buildItemsList(bool isMobile) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(isMobile ? 16 : 20),
            decoration: const BoxDecoration(
              color: Color(0xFFF8FAFC),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE91E63).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.inventory_2_outlined,
                    color: Color(0xFFE91E63),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Items Opname (${_detail!.items.length})',
                  style: TextStyle(
                    fontSize: isMobile ? 16 : 18,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1E293B),
                  ),
                ),
              ],
            ),
          ),
          ..._detail!.items.asMap().entries.map((entry) {
            int index = entry.key;
            var item = entry.value;
            return _buildItemCard(item, index, isMobile);
          }),
        ],
      ),
    );
  }

  Widget _buildItemCard(StockOpnameItem item, int index, bool isMobile) {
    final varianceColor = item.varianceQty > 0
        ? const Color(0xFF10B981)
        : item.varianceQty < 0
        ? const Color(0xFFEF4444)
        : const Color(0xFF6B7280);

    final varianceIcon = item.varianceQty > 0
        ? Icons.trending_up
        : item.varianceQty < 0
        ? Icons.trending_down
        : Icons.remove;

    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: index == _detail!.items.length - 1
                ? Colors.transparent
                : const Color(0xFFE2E8F0),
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
                  item.itemName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE91E63),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  item.unit,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Code: ${item.itemCode}',
            style: const TextStyle(color: Color(0xFF64748B), fontSize: 14),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    Text(
                      'System Qty',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF64748B),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.systemQty.toString(),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF3B82F6),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      'Actual Qty',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF64748B),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.actualQty.toString(),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF8B5CF6),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      'Variance',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF64748B),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ...[
                        Icon(varianceIcon, color: varianceColor, size: 16),
                        const SizedBox(width: 4),
                      ],
                        Text(
                          '${item.varianceQty > 0 ? '+' : ''}${item.varianceQty}',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: varianceColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF3B82F6).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  NumberUtils.formatCurrency(item.unitPrice),
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF3B82F6),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: varianceColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  NumberUtils.formatCurrency(item.varianceAmount),
                  style: TextStyle(
                    fontSize: 12,
                    color: varianceColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          if (item.notes.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFFDE68A)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.note_outlined,
                    color: Color(0xFFD97706),
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item.notes,
                      style: const TextStyle(
                        color: Color(0xFF92400E),
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildUserInfo(bool isMobile) {
    return widgets.StockOpnameInfoSection(
      title: 'User Information',
      icon: Icons.person_outline,
      isMobile: isMobile,
      children: [
        widgets.StockOpnameInfoRow(
          label: 'Created By',
          value: _detail!.createdBy,
          isMobile: isMobile,
        ),
        if (_detail!.approvedBy != null)
          widgets.StockOpnameInfoRow(
            label: 'Approved By',
            value: _detail!.approvedBy!,
            isMobile: isMobile,
          ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context, bool isMobile) {
    return widgets.StockOpnameDialogActions(
      onClose: () => Navigator.of(context).pop(),
      onSave: null,
      onCancel: null,
      isSaving: false,
      showActionButtons: false,
      isMobile: isMobile,
    );
  }
}
