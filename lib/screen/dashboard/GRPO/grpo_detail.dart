import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../models/grpo.dart';
import 'widgets/index.dart' as widgets;

class GRPODetailDialog extends StatefulWidget {
  final PurchaseOrder purchaseOrder;
  const GRPODetailDialog({super.key, required this.purchaseOrder});

  @override
  State<GRPODetailDialog> createState() => _GRPODetailDialogState();
}

class _GRPODetailDialogState extends State<GRPODetailDialog> {
  final bool _loading = false;
  String? _error;
  final String _currentUserPosition =
      'area manager'; // Ganti dengan posisi user dari session jika ada
  final bool _isUpdatingStatus = false;

  @override
  Widget build(BuildContext context) {
    final bool isMobile = MediaQuery.of(context).size.width < 768;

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
                  : SingleChildScrollView(
                      padding: EdgeInsets.all(isMobile ? 20 : 32),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Purchase Order Info Section
                          _buildPurchaseOrderInfo(isMobile),
                          const SizedBox(height: 24),

                          // Items Section
                          _buildItemsList(isMobile),
                        ],
                      ),
                    ),
            ),
            _buildActionButtons(context, isMobile),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isMobile) {
    return widgets.GRPODialogHeader(
      title: 'GRPO Details',
      subtitle:
          'PO-${DateTime.now().year}-${widget.purchaseOrder.id.toString().padLeft(4, '0')}',
      icon: Icons.inventory,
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
              onPressed: () {},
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

  Widget _buildPurchaseOrderInfo(bool isMobile) {
    final po = widget.purchaseOrder;

    return widgets.GRPOInfoSection(
      title: 'Purchase Order Information',
      icon: Icons.info_outline,
      isMobile: isMobile,
      children: [
        if (isMobile)
          Column(
            children: [
              widgets.GRPOInfoRow(
                label: 'No. Purchase Order',
                value: po.noPo,
                isMobile: isMobile,
              ),
              widgets.GRPOInfoRow(
                label: 'Supplier',
                value: po.supplier,
                isMobile: isMobile,
              ),
              widgets.GRPOInfoRow(
                label: 'Tanggal',
                value: DateFormat(
                  'dd MMMM yyyy',
                ).format(DateTime.parse(po.date)),
                isMobile: isMobile,
              ),
              widgets.GRPOInfoRow(
                label: 'Status',
                value: '',
                isStatus: true,
                status: po.status,
                isMobile: isMobile,
              ),
              if (po.shipper != null && po.shipper!.isNotEmpty)
                widgets.GRPOInfoRow(
                  label: 'Shipper',
                  value: po.shipper!,
                  isMobile: isMobile,
                ),
            ],
          )
        else
          Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: widgets.GRPOInfoRow(
                      label: 'No. Purchase Order',
                      value: po.noPo,
                      isMobile: isMobile,
                    ),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    child: widgets.GRPOInfoRow(
                      label: 'Tanggal',
                      value: DateFormat(
                        'dd MMMM yyyy',
                      ).format(DateTime.parse(po.date)),
                      isMobile: isMobile,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: widgets.GRPOInfoRow(
                      label: 'Supplier',
                      value: po.supplier,
                      isMobile: isMobile,
                    ),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    child: widgets.GRPOInfoRow(
                      label: 'Status',
                      value: '',
                      isStatus: true,
                      status: po.status,
                      isMobile: isMobile,
                    ),
                  ),
                ],
              ),
              if (po.shipper != null && po.shipper!.isNotEmpty) ...[
                const SizedBox(height: 16),
                widgets.GRPOInfoRow(
                  label: 'Shipper',
                  value: po.shipper!,
                  isMobile: isMobile,
                ),
              ],
            ],
          ),
      ],
    );
  }

  Widget _buildItemsList(bool isMobile) {
    final po = widget.purchaseOrder;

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
                  'Items (${po.items.length})',
                  style: TextStyle(
                    fontSize: isMobile ? 16 : 18,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1E293B),
                  ),
                ),
              ],
            ),
          ),
          ...po.items.asMap().entries.map((entry) {
            int index = entry.key;
            var item = entry.value;
            return _buildEnhancedItemCard(item, index, isMobile);
          }),
        ],
      ),
    );
  }

  Widget _buildEnhancedItemCard(POItem item, int index, bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: index == widget.purchaseOrder.items.length - 1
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
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Qty: ${item.qty}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF10B981),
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
                  color: const Color(0xFF3B82F6).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Kode: ${item.itemCode}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF3B82F6),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, bool isMobile) {
    final po = widget.purchaseOrder;
    final isPending = po.status.toLowerCase() == 'pending';
    final canApprove =
        (_currentUserPosition == 'area manager' ||
        _currentUserPosition == 'accounting');

    return widgets.GRPODialogActions(
      onClose: () => Navigator.of(context).pop(),
      onReject: isPending && canApprove ? () {} : null,
      onApprove: isPending && canApprove ? () {} : null,
      isUpdatingStatus: _isUpdatingStatus,
      showActionButtons: isPending && canApprove,
      isMobile: isMobile,
    );
  }

  // Build status badge
  Widget _buildStatusBadge(String status) {
    return widgets.StatusBadge(status: status);
  }
}
