import 'package:flutter/material.dart';
import '../../widgets/dashboard/sidebar.dart';

class TransferOutPage extends StatefulWidget {
  const TransferOutPage({super.key});

  @override
  State<TransferOutPage> createState() => _TransferOutPageState();
}

class _TransferOutPageState extends State<TransferOutPage> {
  // Tab selection state
  bool _isTransferOutSelected = true;
  
  // Search controllers
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _mainSearchController = TextEditingController();
  
  // Pagination state
  int _currentPage = 1;
  final int _totalPages = 13;
  
  // Sample data for transfer out
  final List<Map<String, dynamic>> _transferOutData = [
    {
      'no': 'TO-2024-0125',
      'date': '15/03/2024',
      'destination': 'HAUS Tangerang',
      'qty': 100,
      'status': 'Shipping',
    },
    {
      'no': 'TO-2024-0125',
      'date': '15/03/2024',
      'destination': 'HAUS Senopati',
      'qty': 50,
      'status': 'Completed',
    },
    {
      'no': 'TO-2024-0125',
      'date': '15/03/2024',
      'destination': 'HAUS Kemang',
      'qty': 100,
      'status': 'Completed',
    },
  ];

  // Sample data for transfer in
  final List<Map<String, dynamic>> _transferInData = [
    {
      'no': 'TI-2024-0130',
      'date': '18/03/2024',
      'source': 'HAUS Senopati',
      'qty': 75,
      'status': 'Received',
    },
    {
      'no': 'TI-2024-0131',
      'date': '19/03/2024',
      'source': 'HAUS Kemang', 
      'qty': 25,
      'status': 'Pending',
    },
    {
      'no': 'TI-2024-0132',
      'date': '20/03/2024',
      'source': 'HAUS Tangerang',
      'qty': 150,
      'status': 'Received',
    },
  ];

  @override
  void dispose() {
    _searchController.dispose();
    _mainSearchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: LayoutBuilder(
        builder: (context, constraints) {
          bool isDesktop = constraints.maxWidth > 1024;
          bool isTablet = constraints.maxWidth > 768 && constraints.maxWidth <= 1024;
          bool isMobile = constraints.maxWidth <= 768;

          return Row(
            children: [
              // Sidebar - hide on mobile
              if (isDesktop) const Sidebar(),
              
              // Main Content
              Expanded(
                child: Column(
                  children: [
                    // Top Navigation Bar
                    _buildTopNavBar(isMobile, isTablet),

                    // Main Content Area
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.all(isMobile ? 16 : 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Page Title
                            Text(
                              'Transfer Out',
                              style: TextStyle(
                                fontSize: isMobile ? 24 : 28,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF333333),
                              ),
                            ),
                            SizedBox(height: isMobile ? 16 : 24),

                            // Transfer Content Card
                            _buildTransferCard(isMobile, isTablet),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTopNavBar(bool isMobile, bool isTablet) {
    return Container(
      height: 70,
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Menu button for mobile
          if (isMobile)
            IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () {
                // Add drawer functionality
              },
            ),
          
          // Logo and Title
          Image.asset('assets/haus.jpg', width: 32, height: 32),
          const SizedBox(width: 8),
          if (!isMobile || isTablet)
            const Text(
              'Inventory',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          const SizedBox(width: 24),
          
          // Search Bar - hide on mobile
          if (!isMobile)
            Expanded(
              child: Container(
                height: 40,
                constraints: const BoxConstraints(maxWidth: 400),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: TextField(
                  controller: _mainSearchController,
                  decoration: InputDecoration(
                    hintText: 'Search transactions',
                    hintStyle: TextStyle(color: Colors.grey[400]),
                    prefixIcon: Icon(Icons.search, color: Colors.grey[400]),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
            ),
          
          const Spacer(),
          
          // Notification Icons
          if (!isMobile) ...[
            _buildNotificationIcon(Icons.notifications_outlined, '2'),
            _buildNotificationIcon(Icons.mail_outline, '1'),
            const SizedBox(width: 16),
          ],
          
          // User Profile
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: isMobile ? 8 : 12, 
              vertical: 6
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: Colors.grey[100],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: Colors.pink[400],
                  child: const Text(
                    'JD',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                if (!isMobile) ...[
                  const SizedBox(width: 8),
                  const Text(
                    'John Doe',
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationIcon(IconData icon, String count) {
    return Stack(
      children: [
        IconButton(
          icon: Icon(icon),
          onPressed: () {},
        ),
        Positioned(
          right: 8,
          top: 8,
          child: Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: Colors.red,
              borderRadius: BorderRadius.circular(6),
            ),
            constraints: const BoxConstraints(
              minWidth: 14,
              minHeight: 14,
            ),
            child: Text(
              count,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 8,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTransferCard(bool isMobile, bool isTablet) {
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
          // Search and Filter Row
          Padding(
            padding: EdgeInsets.all(isMobile ? 12 : 16),
            child: isMobile 
              ? Column(
                  children: [
                    // Search Field
                    Container(
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: 'Search',
                          hintStyle: TextStyle(color: Colors.grey[400]),
                          prefixIcon: Icon(Icons.search, color: Colors.grey[400]),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    
                    // Buttons Row
                    Row(
                      children: [
                        // Filter Button
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {},
                            icon: const Icon(Icons.filter_list),
                            label: const Text('Filter'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.grey[700],
                              side: BorderSide(color: Colors.grey.shade300),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        
                        // Add Button
                        Expanded(
                          flex: 2,
                          child: ElevatedButton.icon(
                            onPressed: () {},
                            icon: const Icon(Icons.add),
                            label: Text(_isTransferOutSelected ? 'Add Transfer Out' : 'Add Transfer In'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.pink[400],
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                )
              : Row(
                  children: [
                    // Search Field
                    Expanded(
                      child: Container(
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: TextField(
                          controller: _searchController,
                          decoration: InputDecoration(
                            hintText: 'Search',
                            hintStyle: TextStyle(color: Colors.grey[400]),
                            prefixIcon: Icon(Icons.search, color: Colors.grey[400]),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(vertical: 10),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    
                    // Filter Button
                    OutlinedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.filter_list),
                      label: const Text('Filter'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.grey[700],
                        side: BorderSide(color: Colors.grey.shade300),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                    ),
                    const SizedBox(width: 16),
                    
                    // Add Button
                    ElevatedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.add),
                      label: Text(_isTransferOutSelected ? 'Add New Transfer Out' : 'Add New Transfer In'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.pink[400],
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                    ),
                  ],
                ),
          ),
          
          // Tab Buttons
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () {
                    setState(() {
                      _isTransferOutSelected = true;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: _isTransferOutSelected ? Colors.pink[50] : Colors.transparent,
                      border: Border(
                        bottom: BorderSide(
                          color: _isTransferOutSelected ? Colors.pink[400]! : Colors.transparent,
                          width: 2,
                        ),
                      ),
                    ),
                    child: Center(
                      child: Text(
                        'Transfer Out',
                        style: TextStyle(
                          color: _isTransferOutSelected ? Colors.pink[400] : Colors.grey[700],
                          fontWeight: _isTransferOutSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: InkWell(
                  onTap: () {
                    setState(() {
                      _isTransferOutSelected = false;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: !_isTransferOutSelected ? Colors.pink[50] : Colors.transparent,
                      border: Border(
                        bottom: BorderSide(
                          color: !_isTransferOutSelected ? Colors.pink[400]! : Colors.transparent,
                          width: 2,
                        ),
                      ),
                    ),
                    child: Center(
                      child: Text(
                        'Transfer In',
                        style: TextStyle(
                          color: !_isTransferOutSelected ? Colors.pink[400] : Colors.grey[700],
                          fontWeight: !_isTransferOutSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          
          // Table Content
          if (isMobile)
            _buildMobileTable()
          else
            _buildDesktopTable(isTablet),
          
          // Pagination
          _buildPagination(isMobile),
        ],
      ),
    );
  }

  Widget _buildDesktopTable(bool isTablet) {
    final data = _isTransferOutSelected ? _transferOutData : _transferInData;
    
    return Column(
      children: [
        // Table Header
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
          child: Row(
            children: [
              _buildTableHeader(_isTransferOutSelected ? 'No. Transfer' : 'No. Transfer', flex: 2),
              _buildTableHeader('Transfer Date', flex: 2),
              _buildTableHeader(_isTransferOutSelected ? 'Destination Outlet' : 'Source Outlet', flex: 2),
              _buildTableHeader('Qty', flex: 1),
              _buildTableHeader('Status', flex: 2),
              _buildTableHeader('Action', flex: 1),
            ],
          ),
        ),
        
        // Table Rows
        ...data.map((item) => _buildTableRow(
          no: item['no'],
          date: item['date'],
          location: _isTransferOutSelected ? item['destination'] : item['source'],
          qty: item['qty'],
          status: item['status'],
          isTablet: isTablet,
        )).toList(),
      ],
    );
  }

  Widget _buildMobileTable() {
    final data = _isTransferOutSelected ? _transferOutData : _transferInData;
    
    return Column(
      children: data.map((item) => _buildMobileCard(
        no: item['no'],
        date: item['date'],
        location: _isTransferOutSelected ? item['destination'] : item['source'],
        qty: item['qty'],
        status: item['status'],
      )).toList(),
    );
  }

  Widget _buildMobileCard({
    required String no,
    required String date,
    required String location,
    required int qty,
    required String status,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                no,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              _buildStatusChip(status),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.calendar_today, size: 16, color: Colors.grey[600]),
              const SizedBox(width: 4),
              Text(
                date,
                style: TextStyle(color: Colors.grey[600]),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(Icons.location_on, size: 16, color: Colors.grey[600]),
              const SizedBox(width: 4),
              Text(
                location,
                style: TextStyle(color: Colors.grey[600]),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(Icons.inventory, size: 16, color: Colors.grey[600]),
              const SizedBox(width: 4),
              Text(
                'Qty: $qty',
                style: TextStyle(color: Colors.grey[600]),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.pink[400],
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: const Text('Detail'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableHeader(String title, {required int flex}) {
    return Expanded(
      flex: flex,
      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: Color(0xFF555555),
            ),
          ),
          const SizedBox(width: 4),
          Icon(
            Icons.unfold_more,
            size: 16,
            color: Colors.grey[500],
          ),
        ],
      ),
    );
  }

  Widget _buildTableRow({
    required String no,
    required String date,
    required String location,
    required int qty,
    required String status,
    required bool isTablet,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(
        vertical: 16, 
        horizontal: isTablet ? 12 : 16
      ),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: Colors.grey.shade200),
        ),
      ),
      child: Row(
        children: [
          // No. Transfer
          Expanded(
            flex: 2,
            child: Text(
              no,
              style: TextStyle(
                fontSize: isTablet ? 12 : 14,
                color: const Color(0xFF555555),
              ),
            ),
          ),
          
          // Transfer Date
          Expanded(
            flex: 2,
            child: Text(
              date,
              style: TextStyle(
                fontSize: isTablet ? 12 : 14,
                color: const Color(0xFF555555),
              ),
            ),
          ),
          
          // Location
          Expanded(
            flex: 2,
            child: Text(
              location,
              style: TextStyle(
                fontSize: isTablet ? 12 : 14,
                color: const Color(0xFF555555),
              ),
            ),
          ),
          
          // Qty
          Expanded(
            flex: 1,
            child: Text(
              qty.toString(),
              style: TextStyle(
                fontSize: isTablet ? 12 : 14,
                color: const Color(0xFF555555),
              ),
            ),
          ),
          
          // Status
          Expanded(
            flex: 2,
            child: _buildStatusChip(status),
          ),
          
          // Action
          Expanded(
            flex: 1,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.pink[400],
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: EdgeInsets.symmetric(
                  vertical: isTablet ? 8 : 12,
                  horizontal: isTablet ? 8 : 12,
                ),
              ),
              child: Text(
                'Detail',
                style: TextStyle(fontSize: isTablet ? 12 : 14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color backgroundColor;
    Color textColor;
    
    switch (status.toLowerCase()) {
      case 'shipping':
        backgroundColor = Colors.purple[100]!;
        textColor = Colors.purple[700]!;
        break;
      case 'completed':
      case 'received':
        backgroundColor = Colors.green[100]!;
        textColor = Colors.green[700]!;
        break;
      case 'pending':
        backgroundColor = Colors.orange[100]!;
        textColor = Colors.orange[700]!;
        break;
      default:
        backgroundColor = Colors.grey[100]!;
        textColor = Colors.grey[700]!;
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: 14,
          color: textColor,
          fontWeight: FontWeight.w500,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildPagination(bool isMobile) {
    return Padding(
      padding: EdgeInsets.all(isMobile ? 12 : 16),
      child: isMobile
        ? Column(
            children: [
              Text(
                '1 - 10 of 13 Pages',
                style: TextStyle(
                  color: Colors.grey[700],
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Page ',
                    style: TextStyle(
                      color: Colors.grey[700],
                      fontSize: 14,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$_currentPage',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.arrow_drop_down, size: 18),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Row(
                    children: [
                      IconButton(
                        onPressed: _currentPage > 1 
                            ? () {
                                setState(() {
                                  _currentPage--;
                                });
                              } 
                            : null,
                        icon: Icon(
                          Icons.chevron_left,
                          color: _currentPage > 1 ? Colors.grey[700] : Colors.grey[400],
                        ),
                        style: IconButton.styleFrom(
                          side: BorderSide(color: Colors.grey.shade300),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        onPressed: _currentPage < _totalPages 
                            ? () {
                                setState(() {
                                  _currentPage++;
                                });
                              } 
                            : null,
                        icon: Icon(
                          Icons.chevron_right,
                          color: _currentPage < _totalPages ? Colors.grey[700] : Colors.grey[400],
                        ),
                        style: IconButton.styleFrom(
                          side: BorderSide(color: Colors.grey.shade300),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          )
        : Row(
            children: [
              // Page info
              Text(
                '1 - 10 of 13 Pages',
                style: TextStyle(
                  color: Colors.grey[700],
                  fontSize: 14,
                ),
              ),
              const Spacer(),
              
              // Page navigation
              Text(
                'Page on',
                style: TextStyle(
                  color: Colors.grey[700],
                  fontSize: 14,
                ),
              ),
              const SizedBox(width: 8),
              
              // Page dropdown
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  children: [
                    Text(
                      '$_currentPage',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.arrow_drop_down, size: 18),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              
              // Previous page button
              IconButton(
                onPressed: _currentPage > 1 
                    ? () {
                        setState(() {
                          _currentPage--;
                        });
                      } 
                    : null,
                icon: Icon(
                  Icons.chevron_left,
                  color: _currentPage > 1 ? Colors.grey[700] : Colors.grey[400],
                ),
                style: IconButton.styleFrom(
                  side: BorderSide(color: Colors.grey.shade300),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              
              // Next page button
              IconButton(
                onPressed: _currentPage < _totalPages 
                    ? () {
                        setState(() {
                          _currentPage++;
                        });
                      } 
                    : null,
                icon: Icon(
                  Icons.chevron_right,
                  color: _currentPage < _totalPages ? Colors.grey[700] : Colors.grey[400],
                ),
                style: IconButton.styleFrom(
                  side: BorderSide(color: Colors.grey.shade300),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ],
          ),
    );
  }
} 