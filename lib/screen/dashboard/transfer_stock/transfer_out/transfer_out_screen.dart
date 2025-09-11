import 'package:flutter/material.dart';
import '../../../../config/theme_config.dart';
import 'transfer_out_utils.dart';
import 'widgets/index.dart' as widgets;

class TransferOutScreen extends StatefulWidget {
  final TabController? tabController;
  const TransferOutScreen({super.key, this.tabController});

  @override
  State<TransferOutScreen> createState() => _TransferOutScreenState();
}

class _TransferOutScreenState extends State<TransferOutScreen> {
  final TextEditingController _searchController = TextEditingController();

  // Sample data for transfer out requests
  late List<Map<String, dynamic>> _transferOutRequests;
  String _selectedStatus = 'All Status';

  @override
  void initState() {
    super.initState();

    // Sample data for transfer out
    _transferOutRequests = [
      {
        'docNum': 'TO-2024-0125',
        'date': '15/03/2024',
        'outlet': 'HAUS Senopati',
        'qty': 75,
        'status': 'Shipping',
      },
      {
        'docNum': 'TO-2024-0126',
        'date': '16/03/2024',
        'outlet': 'HAUS Kemang',
        'qty': 50,
        'status': 'Pending',
      },
      {
        'docNum': 'TO-2024-0127',
        'date': '17/03/2024',
        'outlet': 'HAUS Tangerang',
        'qty': 120,
        'status': 'Completed',
      },
    ];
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
            onAddPressed: () => TransferOutUtils.showAddTransferOutDialog(context),
            onFilterPressed: _showFilterDialog,
            selectedStatus: _selectedStatus,
            onStatusChanged: (String? newValue) {
              setState(() {
                _selectedStatus = newValue ?? 'All Status';
              });
                            // Handle filter change
                          },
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
            child: _transferOutRequests.isEmpty
                ? const Center(child: Text('No transfer out requests'))
                : TransferOutUtils.buildRequestTable(
                    context,
                    _transferOutRequests,
                  ),
          ),

          // Pagination
          TransferOutUtils.buildPagination(),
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
}
