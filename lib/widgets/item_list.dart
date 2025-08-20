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
  int _selectedTabIndex = 0;

  // Data untuk setiap tab
  final Map<int, List<Map<String, String>>> _tabData = {
    0: [
      // PO data
      {
        'number': 'PO-2024-0125',
        'date': '15/03/2024',
        'supplier': 'PT Karuna Alam',
        'status': 'Open',
      },
      {
        'number': 'PO-2024-0126',
        'date': '16/03/2024',
        'supplier': 'PT Kurnia Abadi',
        'status': 'Pending',
      },
      {
        'number': 'PO-2024-0127',
        'date': '17/03/2024',
        'supplier': 'PT Boba Supply',
        'status': 'Open',
      },
      {
        'number': 'PO-2024-0128',
        'date': '18/03/2024',
        'supplier': 'PT Kemasan Prima',
        'status': 'Approved',
      },
    ],
    1: [
      // Direct Purchase data
      {
        'number': 'DP-2024-0001',
        'date': '14/03/2024',
        'supplier': 'CV Maju Jaya',
        'status': 'Processing',
      },
      {
        'number': 'DP-2024-0002',
        'date': '15/03/2024',
        'supplier': 'PT Sentosa Makmur',
        'status': 'Open',
      },
      {
        'number': 'DP-2024-0003',
        'date': '16/03/2024',
        'supplier': 'UD Berkah Jaya',
        'status': 'Completed',
      },
      {
        'number': 'DP-2024-0004',
        'date': '17/03/2024',
        'supplier': 'PT Global Supply',
        'status': 'Open',
      },
    ],
    2: [
      // Transfer Out data
      {
        'number': 'TO-2024-0001',
        'date': '13/03/2024',
        'supplier': 'Warehouse B',
        'status': 'In Transit',
      },
      {
        'number': 'TO-2024-0002',
        'date': '14/03/2024',
        'supplier': 'Warehouse C',
        'status': 'Pending',
      },
      {
        'number': 'TO-2024-0003',
        'date': '15/03/2024',
        'supplier': 'Warehouse D',
        'status': 'Completed',
      },
      {
        'number': 'TO-2024-0004',
        'date': '16/03/2024',
        'supplier': 'Warehouse E',
        'status': 'In Transit',
      },
    ],
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) {
        setState(() {
          _selectedTabIndex = _tabController.index;
          _currentPage = 1; // Reset ke halaman pertama saat ganti tab
        });
      }
    });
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
              labelColor: const Color(0xFFE91E63),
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

          // Animated Table Content
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (Widget child, Animation<double> animation) {
              return SlideTransition(
                position:
                    Tween<Offset>(
                      begin: const Offset(1.0, 0.0),
                      end: Offset.zero,
                    ).animate(
                      CurvedAnimation(
                        parent: animation,
                        curve: Curves.easeInOut,
                      ),
                    ),
                child: child,
              );
            },
            child: Container(
              key: ValueKey(_selectedTabIndex),
              child: Column(
                children: [
                  // Table Header
                  Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 20,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      border: Border(
                        bottom: BorderSide(color: Colors.grey[200]!),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: _buildTableHeader(_getHeaderTitle()),
                        ),
                        Expanded(flex: 1, child: _buildTableHeader('Date')),
                        Expanded(
                          flex: 2,
                          child: _buildTableHeader(_getSupplierHeaderTitle()),
                        ),
                        Expanded(flex: 1, child: _buildTableHeader('Status')),
                        Expanded(
                          flex: 1,
                          child: _buildTableHeader('Action', isLast: true),
                        ),
                      ],
                    ),
                  ),

                  // Table Rows - Dynamic based on selected tab
                  ..._buildTableRows(),
                ],
              ),
            ),
          ),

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

  // Method untuk mendapatkan judul header berdasarkan tab yang dipilih
  String _getHeaderTitle() {
    switch (_selectedTabIndex) {
      case 0:
        return 'PO Number';
      case 1:
        return 'DP Number';
      case 2:
        return 'TO Number';
      default:
        return 'Number';
    }
  }

  // Method untuk mendapatkan judul supplier header berdasarkan tab yang dipilih
  String _getSupplierHeaderTitle() {
    switch (_selectedTabIndex) {
      case 0:
      case 1:
        return 'Supplier';
      case 2:
        return 'Destination';
      default:
        return 'Supplier';
    }
  }

  // Method untuk membangun baris tabel berdasarkan tab yang dipilih
  List<Widget> _buildTableRows() {
    final currentData = _tabData[_selectedTabIndex] ?? [];
    return currentData
        .map(
          (item) => _buildTableRow(
            item['number']!,
            item['date']!,
            item['supplier']!,
            item['status']!,
          ),
        )
        .toList();
  }

  // Method untuk mendapatkan warna status
  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'open':
        return Colors.yellow[100]!;
      case 'pending':
        return Colors.orange[100]!;
      case 'approved':
      case 'completed':
        return Colors.green[100]!;
      case 'processing':
      case 'in transit':
        return Colors.blue[100]!;
      default:
        return Colors.grey[100]!;
    }
  }

  // Method untuk mendapatkan warna teks status
  Color _getStatusTextColor(String status) {
    switch (status.toLowerCase()) {
      case 'open':
        return Colors.amber;
      case 'pending':
        return Colors.orange;
      case 'approved':
      case 'completed':
        return Colors.green;
      case 'processing':
      case 'in transit':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  Widget _buildTableRow(
    String number,
    String date,
    String supplier,
    String status,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
      ),
      child: Row(
        children: [
          // Number (PO/DP/TO)
          Expanded(
            flex: 2,
            child: Text(
              number,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),

          // Date
          Expanded(flex: 1, child: Text(date)),

          // Supplier/Destination
          Expanded(flex: 2, child: Text(supplier)),

          // Status
          Expanded(
            flex: 1,
            child: Align(
              alignment: const Alignment(-1.3, 0),
              child: Container(
                width: 80,
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                decoration: BoxDecoration(
                  color: _getStatusColor(status),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    fontSize: 12,
                    color: _getStatusTextColor(status),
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
              alignment: const Alignment(-1.25, 0),
              child: SizedBox(
                width: 90,
                height: 32,
                child: ElevatedButton(
                  onPressed: () {
                    // Handle detail action berdasarkan tab
                    _handleDetailAction(number);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD23F8D),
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

  // Method untuk handle action detail berdasarkan tab
  void _handleDetailAction(String number) {
    String message;
    switch (_selectedTabIndex) {
      case 0:
        message = 'Opening PO details for $number';
        break;
      case 1:
        message = 'Opening Direct Purchase details for $number';
        break;
      case 2:
        message = 'Opening Transfer Out details for $number';
        break;
      default:
        message = 'Opening details for $number';
    }

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}
