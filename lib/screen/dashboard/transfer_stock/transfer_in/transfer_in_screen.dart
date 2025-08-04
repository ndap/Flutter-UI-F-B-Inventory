import 'package:flutter/material.dart';

import '../../../../utils/responsive.dart';
import 'transfer_in_utils.dart';

class TransferInScreen extends StatefulWidget {
  const TransferInScreen({super.key});

  @override
  State<TransferInScreen> createState() => _TransferInScreenState();
}

class _TransferInScreenState extends State<TransferInScreen> {
  final TextEditingController _searchController = TextEditingController();

  // Sample data for transfer in requests
  late List<Map<String, dynamic>> _transferInRequests;

  @override
  void initState() {
    super.initState();

    // Sample data for transfer in
    _transferInRequests = [
      {
        'docNum': 'TI-2024-0123',
        'date': '12/03/2024',
        'outlet': 'HAUS Senopati',
        'qty': 85,
        'status': 'Received',
      },
      {
        'docNum': 'TI-2024-0124',
        'date': '13/03/2024',
        'outlet': 'HAUS Kemang',
        'qty': 65,
        'status': 'Pending',
      },
    ];
  }

  @override
  Widget build(BuildContext context) {
    final bool isMobile = Responsive.isMobile(context);
    final bool isTablet = Responsive.isTablet(context);

    return _buildTransferInContent(isMobile, isTablet);
  }

  Widget _buildTransferInContent(bool isMobile, bool isTablet) {
    return Container(
      margin: EdgeInsets.all(isMobile ? 12 : 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: EdgeInsets.all(isMobile ? 16 : 24),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Color(0xFFF1F5F9), width: 1),
              ),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Transfer In',
                          style: TextStyle(
                            fontSize: isMobile ? 20 : 24,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF111827),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Manage inbound stock transfers',
                          style: TextStyle(
                            fontSize: isMobile ? 14 : 16,
                            color: const Color(0xFF6B7280),
                          ),
                        ),
                      ],
                    ),
                    ElevatedButton.icon(
                      onPressed: () =>
                          TransferInUtils.showAddTransferInDialog(context),
                      icon: const Icon(Icons.add, size: 20),
                      label: Text(isMobile ? 'Add' : 'Add Transfer In'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE91E63),
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(
                          horizontal: isMobile ? 16 : 24,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ],
                ),
                if (!isMobile) ...[
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 48,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8F9FA),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFE5E7EB)),
                          ),
                          child: TextField(
                            controller: _searchController,
                            decoration: const InputDecoration(
                              hintText: 'Search transfer in requests...',
                              hintStyle: TextStyle(color: Color(0xFF9CA3AF)),
                              prefixIcon: Icon(
                                Icons.search,
                                color: Color(0xFF6B7280),
                              ),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        height: 48,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFE5E7EB)),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: 'All Status',
                            items:
                                [
                                  'All Status',
                                  'Pending',
                                  'Received',
                                  'Completed',
                                ].map((String value) {
                                  return DropdownMenuItem<String>(
                                    value: value,
                                    child: Text(value),
                                  );
                                }).toList(),
                            onChanged: (String? newValue) {
                              // Handle filter change
                            },
                            icon: const Icon(
                              Icons.expand_more,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),

          // Content
          Expanded(
            child: _transferInRequests.isEmpty
                ? const Center(child: Text('No transfer in requests'))
                : TransferInUtils.buildRequestTable(
                    context,
                    _transferInRequests,
                    isMobile,
                    isTablet,
                  ),
          ),

          // Pagination
          TransferInUtils.buildPagination(isMobile),
        ],
      ),
    );
  }
}
