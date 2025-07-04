import 'package:flutter/material.dart';
import '../../../utils/number_utils.dart';

class GRPOUtils {
  static Widget buildHeader(
    BuildContext context, {
    required bool isMobile,
    required TextEditingController searchController,
    required VoidCallback onAdd,
  }) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 12 : 24),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF1F5F9), width: 1)),
      ),
      child: isMobile
          ? Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: searchController,
                        decoration: InputDecoration(
                          hintText: 'Search...',
                          prefixIcon: const Icon(Icons.search),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: Color(0xFFE5E7EB),
                            ),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 0,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    buildFilterButton(),
                  ],
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton.icon(
                    onPressed: onAdd,
                    icon: const Icon(Icons.add, size: 20),
                    label: const Text('Add New'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE91E63),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      elevation: 0,
                    ),
                  ),
                ),
              ],
            )
          : Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: searchController,
                    decoration: InputDecoration(
                      hintText: 'Search...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 0,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                buildFilterButton(),
                const SizedBox(width: 16),
                ElevatedButton.icon(
                  onPressed: onAdd,
                  icon: const Icon(Icons.add, size: 20),
                  label: const Text('Add New GRPO'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE91E63),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    elevation: 0,
                  ),
                ),
              ],
            ),
    );
  }

  static Widget buildTabs(
    TabController tabController, {
    required bool isMobile,
    required int pendingCount,
    required int receivedCount,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 24),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF1F5F9), width: 1)),
      ),
      child: TabBar(
        controller: tabController,
        labelColor: const Color(0xFFE91E63),
        unselectedLabelColor: const Color(0xFF6B7280),
        indicatorColor: const Color(0xFFE91E63),
        indicatorWeight: 3,
        tabs: [
          Tab(text: 'Pending ($pendingCount)'),
          Tab(text: 'Received ($receivedCount)'),
        ],
      ),
    );
  }

  // ======== Helpers for desktop table ========

  static Widget _buildHeaderCell(String text, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 12,
          color: Color(0xFF374151),
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  static Widget _buildDataCell(String text, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  static Widget _buildStatusCell(String status, {int flex = 1}) {
    final lower = status.toLowerCase();
    final bool isReceived = lower == 'received' || lower == 'approved';
    return Expanded(
      flex: flex,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: isReceived ? const Color(0xFFF0FDF4) : const Color(0xFFFEF3C7),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          isReceived ? 'Received' : 'Pending',
          style: TextStyle(
            fontSize: 12,
            color: isReceived
                ? const Color(0xFF16A34A)
                : const Color(0xFFD97706),
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  static Widget _buildActionCell(
    BuildContext context,
    Map<String, dynamic> req, {
    int flex = 1,
  }) {
    return Expanded(
      flex: flex,
      child: ElevatedButton(
        onPressed: () {
          showDialog(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text('GRPO Detail'),
              content: Text('Detail for ${req['no'] ?? ''}'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ],
            ),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFE91E63),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          elevation: 0,
        ),
        child: const Text('Detail'),
      ),
    );
  }

  // ======== Helpers for mobile card ========

  static Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF374151),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _buildMobileRequestCard(
    BuildContext context,
    Map<String, dynamic> req,
  ) {
    final String status = req['status'] ?? '';
    final bool isReceived = status.toLowerCase() == 'received';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with number and status
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 8,
              runSpacing: 8,
              children: [
                Text(
                  req['no'] ?? '',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Color(0xFF374151),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: isReceived
                        ? const Color(0xFFF0FDF4)
                        : const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    isReceived ? 'Received' : 'Pending',
                    style: TextStyle(
                      fontSize: 12,
                      color: isReceived
                          ? const Color(0xFF16A34A)
                          : const Color(0xFFD97706),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildInfoRow('Supplier', req['supplier'] ?? '-'),
            _buildInfoRow('Date', req['date'] ?? '-'),
            _buildInfoRow(
              'Quantity',
              req['items'] != null
                  ? '${req['items'] is List ? (req['items'] as List).length : req['items']} items'
                  : '-',
            ),
            _buildInfoRow(
              'Total',
              req['total'] != null
                  ? NumberUtils.formatCurrency(req['total'])
                  : '-',
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text('GRPO Detail'),
                      content: Text('Detail for ${req['no'] ?? ''}'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Close'),
                        ),
                      ],
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE91E63),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 0,
                ),
                child: const Text('Detail'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ======== Main function to build table or card ========

  static Widget buildRequestTable(
    BuildContext context,
    List<Map<String, dynamic>> requests,
    bool isMobile,
    bool isTablet,
  ) {
    if (requests.isEmpty) {
      return const Center(child: Text('No data'));
    }

    if (isMobile) {
      return ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        itemCount: requests.length,
        itemBuilder: (context, index) =>
            _buildMobileRequestCard(context, requests[index]),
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
                      _buildHeaderCell('GRPO ID', flex: 2),
                      _buildHeaderCell('Supplier', flex: 3),
                      _buildHeaderCell('Date', flex: 2),
                      _buildHeaderCell('Status', flex: 2),
                      _buildHeaderCell('Action', flex: 1),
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
                            _buildDataCell(req['no'] ?? '', flex: 2),
                            _buildDataCell(req['supplier'] ?? '', flex: 3),
                            _buildDataCell(req['date'] ?? '', flex: 2),
                            _buildStatusCell(req['status'] ?? '', flex: 2),
                            _buildActionCell(context, req, flex: 1),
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

  static Widget buildPagination({required bool isMobile}) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 12 : 24),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0xFFF1F5F9), width: 1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          IconButton(icon: const Icon(Icons.chevron_left), onPressed: () {}),
          const Text('1'),
          IconButton(icon: const Icon(Icons.chevron_right), onPressed: () {}),
        ],
      ),
    );
  }

  static Widget buildFilterButton() {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.tune, color: Color(0xFF6B7280), size: 20),
          SizedBox(width: 8),
          Text('Filter', style: TextStyle(color: Color(0xFF6B7280))),
        ],
      ),
    );
  }
}
