import 'package:flutter/material.dart';

class ItemListSection extends StatefulWidget {
  const ItemListSection({super.key});

  @override
  State<ItemListSection> createState() => _ItemListSectionState();
}

class _ItemListSectionState extends State<ItemListSection>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _currentPage = 1;
  final int _totalPages = 13;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with Filter
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Open Item List',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.filter_list, size: 18),
                  label: const Text('Filter'),
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.black54,
                    backgroundColor: Colors.white,
                    elevation: 0,
                    side: BorderSide(color: Colors.grey[300]!),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Tab Bar
          Container(
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
            ),
            child: TabBar(
              controller: _tabController,
              labelColor: const Color(0xFFE91E63), // Also updated this to match
              unselectedLabelColor: Colors.grey[600],
              indicatorColor: const Color(0xFFE91E63),
              indicatorWeight: 3,
              tabs: const [
                Tab(text: 'PO'),
                Tab(text: 'Direct Purchase'),
                Tab(text: 'Transfer Out'),
              ],
            ),
          ),

          // Table Header
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
            ),
            child: Row(
              children: [
                Expanded(flex: 2, child: _buildTableHeader('PO Number')),
                Expanded(flex: 1, child: _buildTableHeader('Date')),
                Expanded(flex: 2, child: _buildTableHeader('Supplier')),
                Expanded(flex: 1, child: _buildTableHeader('Status')),
                Expanded(
                  flex: 1,
                  child: _buildTableHeader('Action', isLast: true),
                ),
              ],
            ),
          ),

          // Table Rows
          _buildTableRow('PO-2024-0125', '15/03/2024', 'PT Karuna Alam'),
          _buildTableRow('PO-2024-0125', '15/03/2024', 'PT Kurnia Abadi'),
          _buildTableRow('PO-2024-0125', '15/03/2024', 'PT Boba Supply'),
          _buildTableRow('PO-2024-0125', '15/03/2024', 'PT Kemasan Prima'),

          // Pagination
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Page Info
                Text(
                  '1 - 10 of $_totalPages Pages',
                  style: TextStyle(color: Colors.grey[600], fontSize: 14),
                ),

                // Pagination Controls
                Row(
                  children: [
                    Text(
                      'Page on',
                      style: TextStyle(color: Colors.grey[600], fontSize: 14),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey[300]!),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Row(
                        children: [
                          Text(
                            '$_currentPage',
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.arrow_drop_down, size: 18),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.chevron_left),
                      onPressed: _currentPage > 1
                          ? () {
                              setState(() {
                                _currentPage--;
                              });
                            }
                          : null,
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white,
                        side: BorderSide(color: Colors.grey[300]!),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.chevron_right),
                      onPressed: _currentPage < _totalPages
                          ? () {
                              setState(() {
                                _currentPage++;
                              });
                            }
                          : null,
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white,
                        side: BorderSide(color: Colors.grey[300]!),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableHeader(String title, {bool isLast = false}) {
    return Row(
      children: [
        Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
        ),
        if (!isLast) const Icon(Icons.unfold_more, size: 16),
      ],
    );
  }

  Widget _buildTableRow(String poNumber, String date, String supplier) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
      ),
      child: Row(
        children: [
          // PO Number
          Expanded(
            flex: 2,
            child: Text(
              poNumber,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),

          // Date
          Expanded(flex: 1, child: Text(date)),

          // Supplier
          Expanded(flex: 2, child: Text(supplier)),

          // Status
          Expanded(
            flex: 1,
            child: Align(
              alignment: const Alignment(
                -1.3, // Nilai negatif pada x akan menggeser ke kiri
                0,
              ), // Nilai positif pada x akan menggeser ke kanan
              child: Container(
                width: 80, // Lebar tetap dalam piksel
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.yellow[100],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Open',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.amber,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),

          // Action Button
          Expanded(
            flex: 1,
            child: Align(
              alignment: const Alignment(
                -1.25,
                0,
              ), // Nilai positif pada x akan menggeser ke kanan
              child: SizedBox(
                width: 90,
                height: 32,
                child: ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFFD23F8D),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Detail',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
