import 'package:flutter/material.dart';
import '../../../../services/transfer_service.dart';
import '../../../../models/transfer.dart';
import '../../../../config/theme_config.dart';
import 'transfer_in_utils.dart';
import 'transfer_in_detail.dart';
import 'widgets/index.dart' as widgets;

class TransferInScreen extends StatefulWidget {
  final TabController? tabController;
  const TransferInScreen({super.key, this.tabController});

  @override
  State<TransferInScreen> createState() => _TransferInScreenState();
}

class _TransferInScreenState extends State<TransferInScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();

  List<Transfer> _transferInRequests = [];
  bool _loading = true;
  String? _error;
  String _selectedStatus = 'All Status';
  late TabController _statusTabController;

  @override
  void initState() {
    super.initState();
    _statusTabController = TabController(length: 3, vsync: this);
    _statusTabController.addListener(() {
      if (_statusTabController.indexIsChanging) return;
      switch (_statusTabController.index) {
        case 0:
          setState(() => _selectedStatus = 'Pending');
          break;
        case 1:
          setState(() => _selectedStatus = 'Approved');
          break;
        case 2:
          setState(() => _selectedStatus = 'Rejected');
          break;
      }
    });
    _loadTransferInData();
  }

  @override
  void dispose() {
    _statusTabController.dispose();
    super.dispose();
  }

  Future<void> _loadTransferInData() async {
    try {
      setState(() {
        _loading = true;
        _error = null;
      });

      final data = await TransferService.getTransferInData();

      if (mounted) {
        setState(() {
          _transferInRequests = data;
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

  @override
  Widget build(BuildContext context) {
    return _buildTransferInContent();
  }

  Widget _buildTransferInContent() {
    return Column(
      children: [
          // Header
          widgets.TransferInHeader(
            searchController: _searchController,
            onAddPressed: () => TransferInUtils.showAddTransferInDialog(context),
            onFilterPressed: _showFilterDialog,
            onRefreshPressed: _loadTransferInData,
            selectedStatus: _selectedStatus,
            onStatusChanged: (String? newValue) {
              setState(() {
                _selectedStatus = newValue ?? 'All Status';
              });
              // Handle filter change
            },
          ),

          // Status Tabs (Pending, Approved, Rejected)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Color(0xFFF1F5F9), width: 1),
              ),
            ),
            child: TabBar(
              controller: _statusTabController,
              labelColor: AppTheme.primaryColor,
              unselectedLabelColor: const Color(0xFF6B7280),
              indicatorColor: AppTheme.primaryColor,
              indicatorWeight: 3,
              tabs: const [
                Tab(text: 'Pending'),
                Tab(text: 'Approved'),
                Tab(text: 'Rejected'),
              ],
            ),
          ),

          // Tabs (dipindah ke bawah header)
          if (widget.tabController != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: Color(0xFFF1F5F9), width: 1),
                ),
              ),
              child: TabBar(
                controller: widget.tabController,
                labelColor: AppTheme.primaryColor,
                unselectedLabelColor: const Color(0xFF6B7280),
                indicatorColor: AppTheme.primaryColor,
                indicatorWeight: 3,
                tabs: const [
                  Tab(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.arrow_upward, size: 16),
                        SizedBox(width: 8),
                        Text('Transfer Out'),
                      ],
                    ),
                  ),
                  Tab(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.arrow_downward, size: 16),
                        SizedBox(width: 8),
                        Text('Transfer In'),
                      ],
                    ),
                  ),
                ],
              ),
            ),

          // Content
          Expanded(
            child: _loading
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(color: AppTheme.primaryColor),
                        SizedBox(height: 16),
                        Text('Loading transfer data...'),
                      ],
                    ),
                  )
                : _error != null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 64,
                          color: Colors.red[300],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Error loading data',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _error!,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _loadTransferInData,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  )
                : _getFilteredTransfers().isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.inbox_outlined,
                          size: 64,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'No transfer in requests found',
                          style: TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : _buildTransferTable(_getFilteredTransfers()),
          ),

          // Pagination removed as requested
      ],
    );
  }

  void _showFilterDialog() {
    // TODO: Implement filter dialog
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Filter functionality will be implemented soon'),
        backgroundColor: Colors.orange,
      ),
    );
  }

  List<Transfer> _getFilteredTransfers() {
    final status = _selectedStatus.toLowerCase();
    if (status == 'all status') return _transferInRequests;
    return _transferInRequests
        .where((t) => t.status.toLowerCase().contains(status))
        .toList();
  }

  Widget _buildTransferTable(List<Transfer> transfers) {
    return SingleChildScrollView(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 24),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFE5E7EB)),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            // Table Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: const BoxDecoration(
                color: Color(0xFFF8F9FA),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(8),
                  topRight: Radius.circular(8),
                ),
              ),
              child: Row(
                children: [
                  _buildHeaderCell('No. Transfer In', flex: 2),
                  _buildHeaderCell('Transfer Date', flex: 2),
                  _buildHeaderCell('From Outlet', flex: 2),
                  _buildHeaderCell('To Outlet', flex: 2),
                  _buildHeaderCell('Qty', flex: 1),
                  _buildHeaderCell('Status', flex: 2),
                  _buildHeaderCell('Action', flex: 1),
                ],
              ),
            ),
            // Table Rows
            ...transfers.asMap().entries.map((entry) {
              int index = entry.key;
              Transfer transfer = entry.value;
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: const Color(0xFFF1F5F9),
                      width: index == 0 ? 0 : 1,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    _buildDataCell(transfer.transferNumber, flex: 2),
                    _buildDataCell(transfer.transferDate, flex: 2),
                    _buildDataCell(transfer.fromOutlet, flex: 2),
                    _buildDataCell(transfer.toOutlet, flex: 2),
                    _buildDataCell(transfer.totalItems.toString(), flex: 1),
                    _buildStatusCell(transfer.status, flex: 2),
                    _buildActionCell(context, transfer.id, flex: 1),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCell(String text, {required int flex}) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 14,
          color: Color(0xFF374151),
        ),
      ),
    );
  }

  Widget _buildDataCell(String text, {required int flex}) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        style: const TextStyle(fontSize: 14, color: Color(0xFF111827)),
      ),
    );
  }

  Widget _buildStatusCell(String status, {required int flex}) {
    Color backgroundColor;
    Color textColor;
    String displayStatus;

    switch (status.toLowerCase()) {
      case 'draft':
        backgroundColor = const Color(0xFFFEF3C7);
        textColor = const Color(0xFF92400E);
        displayStatus = 'Draft';
        break;
      case 'pending':
        backgroundColor = const Color(0xFFDBEAFE);
        textColor = const Color(0xFF1E40AF);
        displayStatus = 'Pending';
        break;
      case 'approved':
        backgroundColor = const Color(0xFFD1FAE5);
        textColor = const Color(0xFF065F46);
        displayStatus = 'Approved';
        break;
      case 'rejected':
        backgroundColor = const Color(0xFFFEE2E2);
        textColor = const Color(0xFF991B1B);
        displayStatus = 'Rejected';
        break;
      case 'received':
        backgroundColor = const Color(0xFFD1FAE5);
        textColor = const Color(0xFF065F46);
        displayStatus = 'Received';
        break;
      default:
        backgroundColor = const Color(0xFFF3F4F6);
        textColor = const Color(0xFF374151);
        displayStatus = status;
    }

    return Expanded(
      flex: flex,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: textColor.withOpacity(0.2)),
        ),
        child: Text(
          displayStatus,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildActionCell(
    BuildContext context,
    int transferId, {
    required int flex,
  }) {
    return Expanded(
      flex: flex,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) =>
                    TransferInDetailDialog(transferId: transferId),
              );
            },
            icon: Icon(Icons.visibility, color: AppTheme.primaryColor),
            tooltip: 'View Details',
          ),
        ],
      ),
    );
  }
}
