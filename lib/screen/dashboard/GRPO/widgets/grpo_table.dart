import 'package:flutter/material.dart';
import 'table_components.dart' as table;
import 'status_badge.dart';

class GRPOTable extends StatelessWidget {
  final List<Map<String, dynamic>> requests;
  final bool isMobile;
  final bool isTablet;
  final VoidCallback? onItemTap;

  const GRPOTable({
    super.key,
    required this.requests,
    required this.isMobile,
    required this.isTablet,
    this.onItemTap,
  });

  @override
  Widget build(BuildContext context) {
    if (requests.isEmpty) {
      return const Center(child: Text('No data'));
    }

    if (isMobile) {
      return ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        itemCount: requests.length,
        itemBuilder: (context, index) =>
            _buildMobileCard(context, requests[index]),
      );
    } else {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: SingleChildScrollView(
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFE5E7EB)),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Table header
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: const BoxDecoration(
                    color: Color(0xFFF8F9FA),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(8),
                      topRight: Radius.circular(8),
                    ),
                  ),
                  child: Row(
                    children: [
                      table.TableHeader(text: 'GRPO ID', flex: 2),
                      table.TableHeader(text: 'Supplier', flex: 3),
                      table.TableHeader(text: 'Date', flex: 2),
                      table.TableHeader(text: 'Status', flex: 2),
                      table.TableHeader(text: 'Action', flex: 1),
                    ],
                  ),
                ),
                // Rows
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: isTablet ? 400 : 500),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: requests.length,
                    itemBuilder: (context, index) {
                      final req = requests[index];
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: index == requests.length - 1
                                  ? Colors.transparent
                                  : const Color(0xFFE5E7EB),
                            ),
                          ),
                        ),
                        child: Row(
                          children: [
                            table.TableCell(text: req['no'] ?? '', flex: 2),
                            table.TableCell(
                              text: req['supplier'] ?? '',
                              flex: 3,
                            ),
                            table.TableCell(text: req['date'] ?? '', flex: 2),
                            table.StatusCell(
                              status: req['status'] ?? '',
                              flex: 2,
                            ),
                            Expanded(
                              flex: 1,
                              child: ElevatedButton(
                                onPressed: onItemTap ?? () {},
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFE91E63),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  elevation: 0,
                                ),
                                child: const Text('Detail'),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
  }

  Widget _buildMobileCard(BuildContext context, Map<String, dynamic> req) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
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
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onItemTap ?? () {},
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            req['no'] ?? '',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Color(0xFF1F2937),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            req['supplier'] ?? '-',
                            style: const TextStyle(
                              color: Color(0xFF6B7280),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    CompactStatusBadge(status: req['status'] ?? ''),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      _buildInfoColumn(
                        'Date',
                        req['date'] ?? '-',
                        Icons.calendar_today_rounded,
                      ),
                      const SizedBox(width: 20),
                      _buildInfoColumn(
                        'Items',
                        req['items']?.toString() ?? '-',
                        Icons.inventory_2_rounded,
                      ),
                      const Spacer(),
                      _buildInfoColumn(
                        'Total',
                        req['total']?.toString() ?? '-',
                        Icons.payments_rounded,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoColumn(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 20, color: const Color(0xFF6B7280)),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1F2937),
          ),
        ),
      ],
    );
  }
}
