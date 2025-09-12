import 'package:flutter/material.dart';
import '../../../../config/theme_config.dart';
import '../../../../models/transfer.dart';
import '../../../../services/transfer_out_service.dart';
import 'transfer_out_utils.dart';
import 'widgets/index.dart' as widgets;

class TransferOutScreen extends StatefulWidget {
  final TabController? tabController;
  const TransferOutScreen({super.key, this.tabController});

  @override
  State<TransferOutScreen> createState() => _TransferOutScreenState();
}

class _TransferOutScreenState extends State<TransferOutScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();

  List<Transfer> _transferOutRequests = [];
  bool _loading = false;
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
          _loadTransferOutData();
          break;
        case 1:
          setState(() => _selectedStatus = 'Approved');
          _loadTransferOutData();
          break;
        case 2:
          setState(() => _selectedStatus = 'Rejected');
          _loadTransferOutData();
          break;
      }
    });
    _loadTransferOutData();
  }

  @override
  Widget build(BuildContext context) {
    return _buildTransferOutContent();
  }

  Widget _buildTransferOutContent() {
    return Column(
        children: [
          // Header
          widgets.TransferOutHeader(
            searchController: _searchController,
            onAddPressed: () => TransferOutUtils.showAddTransferOutDialog(
              context,
              onCreated: _loadTransferOutData,
            ),
            onFilterPressed: _showFilterDialog,
            onRefreshPressed: _loadTransferOutData,
            selectedStatus: _selectedStatus,
            onStatusChanged: (String? newValue) {
              setState(() {
                _selectedStatus = newValue ?? 'All Status';
              });
              _loadTransferOutData();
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
                    child: CircularProgressIndicator(color: AppTheme.primaryColor),
                  )
                : _error != null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline, size: 48, color: Colors.red[300]),
                        const SizedBox(height: 8),
                        Text(_error!, textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: _loadTransferOutData,
                          child: const Text('Retry'),
                        )
                      ],
                    ),
                  )
                : TransferOutUtils.buildRequestTableFromModel(
                    context,
                    _getFilteredRequests(),
                  ),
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

  Future<void> _loadTransferOutData() async {
    try {
      setState(() {
        _loading = true;
        _error = null;
      });

      final service = TransferOutService();
      final approval = _mapSelectedStatusToApproval(_selectedStatus);
      final res = await service.getList(
        search: _searchController.text.trim().isEmpty
            ? null
            : _searchController.text.trim(),
        approvalStatus: approval,
        perPage: 50,
      );
      if (mounted) {
        setState(() {
          _transferOutRequests = res.data;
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

  List<Transfer> _getFilteredRequests() {
    final q = _searchController.text.trim().toLowerCase();
    if (q.isEmpty) return _transferOutRequests;
    return _transferOutRequests.where((t) {
      return t.transferNumber.toLowerCase().contains(q) ||
          t.toOutlet.toLowerCase().contains(q) ||
          t.fromOutlet.toLowerCase().contains(q) ||
          t.status.toLowerCase().contains(q);
    }).toList();
  }

  String? _mapSelectedStatusToApproval(String sel) {
    switch (sel.toLowerCase()) {
      case 'pending':
        return 'pending';
      case 'approved':
        return 'approved';
      case 'rejected':
        return 'rejected';
      default:
        return null; // all
    }
  }
}
