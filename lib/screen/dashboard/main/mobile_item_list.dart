import 'package:flutter/material.dart';

class MobileItemList extends StatefulWidget {
  final List<Map<String, dynamic>> directPurchaseItems;
  final bool isLoading;
  final Function(Map<String, dynamic>) onShowItemDetails;

  const MobileItemList({
    super.key,
    required this.directPurchaseItems,
    required this.isLoading,
    required this.onShowItemDetails,
  });

  @override
  State<MobileItemList> createState() => _MobileItemListState();
}

class _MobileItemListState extends State<MobileItemList> {
  String _selectedCategory = 'All Items';

  @override
  Widget build(BuildContext context) {
    return _buildMobileItemListContent();
  }

  Widget _buildMobileItemListContent() {
    // Convert DirectPurchase data to display format
    final directPurchaseItems = widget.directPurchaseItems.map((dp) {
      Color statusColor;
      IconData statusIcon;

      switch (dp['status']?.toLowerCase()) {
        case 'approved':
          statusColor = Colors.green;
          statusIcon = Icons.check_circle;
          break;
        case 'rejected':
          statusColor = Colors.red;
          statusIcon = Icons.cancel;
          break;
        case 'pending':
          statusColor = Colors.orange;
          statusIcon = Icons.pending_actions;
          break;
        default:
          statusColor = Colors.blue;
          statusIcon = Icons.info;
      }

      return {
        'id': dp['id'] ?? 'DP-${dp['id']}',
        'date': dp['date'] ?? 'N/A',
        'supplier': dp['supplier'] ?? 'N/A',
        'amount': dp['amount'] ?? 'N/A',
        'status': dp['status'] ?? 'Unknown',
        'icon': statusIcon,
        'color': statusColor,
        'type': 'Direct Purchase',
      };
    }).toList();

    // Sample data for other types (PO and Transfer Out)
    final otherItems = [
      {
        'id': 'PO-2024-0125',
        'date': '12/03/2024',
        'supplier': 'PT. Karya Anugerah',
        'amount': 'Rp 5,000,000',
        'status': 'Pending',
        'icon': Icons.pending_actions,
        'color': Colors.orange,
        'type': 'Purchase Order',
      },
      {
        'id': 'TO-2024-0127',
        'date': '14/03/2024',
        'supplier': 'PT. Sentosa',
        'amount': 'Rp 7,200,000',
        'status': 'Pending',
        'icon': Icons.pending_actions,
        'color': Colors.orange,
        'type': 'Transfer Out',
      },
    ];

    // Combine all items
    final items = [...directPurchaseItems, ...otherItems];

    // Category filter options
    final categories = [
      {'name': 'All Items', 'icon': Icons.list_alt_rounded},
      {'name': 'Purchase Order', 'icon': Icons.shopping_cart_outlined},
      {'name': 'Direct Purchase', 'icon': Icons.local_mall_outlined},
      {'name': 'Transfer Out', 'icon': Icons.swap_horiz_outlined},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Enhanced section header with stats
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFE91E63).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.list_alt_rounded,
                  color: Color(0xFFE91E63),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Open Items',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE91E63).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${items.where((item) => _selectedCategory == 'All Items' || item['type'] == _selectedCategory).length} items',
                  style: const TextStyle(
                    color: Color(0xFFE91E63),
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),

        // Category filter buttons
        Container(
          height: 48,
          margin: const EdgeInsets.only(bottom: 24),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              final isSelected = category['name'] == _selectedCategory;

              return Container(
                margin: EdgeInsets.only(
                  left: index == 0 ? 4 : 8,
                  right: index == categories.length - 1 ? 4 : 0,
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        _selectedCategory =
                            category['name'] as String? ?? 'Unknown';
                      });
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFFE91E63)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? const Color(0xFFE91E63)
                              : const Color(0xFFE2E8F0),
                          width: 1,
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: const Color(
                                    0xFFE91E63,
                                  ).withOpacity(0.08),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ]
                            : null,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            category['icon'] as IconData,
                            size: 18,
                            color: isSelected
                                ? Colors.white
                                : const Color(0xFF64748B),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            category['name'] as String? ?? 'Unknown',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: isSelected
                                  ? Colors.white
                                  : const Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),

        // Show loading indicator or filter and display items
        if (widget.isLoading)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 40),
            alignment: Alignment.center,
            child: Column(
              children: [
                const CircularProgressIndicator(color: Color(0xFFE91E63)),
                const SizedBox(height: 16),
                Text(
                  'Loading direct purchases...',
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                ),
              ],
            ),
          )
        else
          // Filter and display items based on selected category
          ...items
              .where((item) {
                if (_selectedCategory == 'All Items') return true;
                return item['type'] == _selectedCategory;
              })
              .toList()
              .asMap()
              .entries
              .map((entry) {
                final index = entry.key;
                final item = entry.value;
                return AnimatedContainer(
                  duration: Duration(milliseconds: 200 + (index * 100)),
                  child: _buildEnhancedItemCard(item),
                );
              }),

        // Show empty state if no items match the filter
        if (items
            .where(
              (item) =>
                  _selectedCategory == 'All Items' ||
                  item['type'] == _selectedCategory,
            )
            .isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 32),
            alignment: Alignment.center,
            child: Column(
              children: [
                Icon(Icons.inbox_outlined, size: 48, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text(
                  'No items found for $_selectedCategory',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Try selecting a different category',
                  style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                ),
              ],
            ),
          ),

        // Enhanced view more button
        Container(
          margin: const EdgeInsets.only(top: 20),
          width: double.infinity,
          height: 56,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color(0xFFE91E63).withOpacity(0.1),
                const Color(0xFFD23F8D).withOpacity(0.1),
              ],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: const Color(0xFFE91E63).withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {},
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.visibility_outlined,
                    color: Color(0xFFE91E63),
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'View All Items',
                    style: TextStyle(
                      color: Color(0xFFE91E63),
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(
                    Icons.arrow_forward_ios,
                    color: Color(0xFFE91E63),
                    size: 16,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Enhanced individual item card for mobile view
  Widget _buildEnhancedItemCard(Map<String, dynamic> item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => widget.onShowItemDetails(item),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header row with ID and status
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE91E63).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Icon(
                              item['icon'] as IconData,
                              color: const Color(0xFFE91E63),
                              size: 14,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              item['id'],
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: (item['color'] as Color).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        item['status'],
                        style: TextStyle(
                          color: item['color'] as Color,
                          fontWeight: FontWeight.w600,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Info rows with enhanced styling
                _buildEnhancedInfoRow(
                  Icons.calendar_today_outlined,
                  'Date',
                  item['date'],
                ),
                const SizedBox(height: 8),
                _buildEnhancedInfoRow(
                  Icons.business_outlined,
                  'Supplier',
                  item['supplier'],
                ),
                const SizedBox(height: 8),
                _buildEnhancedInfoRow(
                  Icons.payments_outlined,
                  'Amount',
                  item['amount'],
                ),

                const SizedBox(height: 12),

                // Enhanced Details button
                Container(
                  height: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => widget.onShowItemDetails(item),
                      child: const Center(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.visibility_outlined,
                              size: 16,
                              color: Color(0xFF64748B),
                            ),
                            SizedBox(width: 6),
                            Text(
                              'View Details',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Enhanced helper method for item card info rows
  Widget _buildEnhancedInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 14, color: const Color(0xFF64748B)),
        const SizedBox(width: 8),
        SizedBox(
          width: 70,
          child: Text(
            label,
            style: const TextStyle(
              color: Color(0xFF64748B),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1E293B),
            ),
          ),
        ),
      ],
    );
  }
}
