import 'package:flutter/material.dart';
import '../../widgets/dashboard/sidebar.dart';
import '../../widgets/dashboard/task_card.dart';
import '../../widgets/dashboard/item_list.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final TextEditingController _searchController = TextEditingController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  
  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        bool isDesktop = constraints.maxWidth > 1024;
        bool isMobile = constraints.maxWidth <= 768;
        bool showSidebar = isDesktop;

        return Scaffold(
          key: _scaffoldKey,
          backgroundColor: const Color(0xFFF5F5F5),
          drawer: !showSidebar ? const Sidebar() : null,
          body: SafeArea(
            child: Row(
              children: [
                // Sidebar - only show on desktop
                if (showSidebar) const Sidebar(),

                // Main Content
                Expanded(
                  child: Column(
                    children: [
                      // Top Navigation Bar
                      _buildTopNavBar(!showSidebar),

                      // Dashboard Content
                      Expanded(
                        child: SingleChildScrollView(
                          padding: EdgeInsets.all(isMobile ? 16 : 24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Dashboard Title
                              const Text(
                                'Dashboard',
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF333333),
                                ),
                              ),
                              const SizedBox(height: 24),

                              // For mobile, stack the sections vertically
                              if (isMobile) ...[
                                _buildTasksSection(),
                                const SizedBox(height: 24),
                                _buildStatsCardsMobile(),
                              ] else ...[
                                // For tablet and desktop, use side-by-side layout
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Tasks Section (wider)
                                    Expanded(
                                      flex: 3, // Takes 3/5 of the available width
                                      child: _buildTasksSection(),
                                    ),
                                    const SizedBox(width: 24),

                                    // Stats Cards (vertical layout)
                                    Expanded(
                                      flex: 2, // Takes 2/5 of the available width
                                      child: _buildStatsCardsVertical(),
                                    ),
                                  ],
                                ),
                              ],
                              
                              const SizedBox(height: 32),

                              // Open Item List - Use responsive version
                              _buildResponsiveItemList(isMobile),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }
    );
  }

  // New method to handle responsive item list
  Widget _buildResponsiveItemList(bool isMobile) {
    if (isMobile) {
      return _buildMobileItemList();
    } else {
      return const ItemListSection();
    }
  }

  // Mobile-friendly item list using cards instead of a table
  Widget _buildMobileItemList() {
    // Sample data - in a real app, this would come from your data source
    final items = [
      {
        'id': 'PO-2024-0125',
        'date': '12/03/2024',
        'supplier': 'PT. Karya Anugerah',
        'amount': 'Rp 5,000,000',
        'status': 'Pending'
      },
      {
        'id': 'PO-2024-0126',
        'date': '13/03/2024',
        'supplier': 'PT. Maju Jaya',
        'amount': 'Rp 3,500,000',
        'status': 'Approved'
      },
      {
        'id': 'PO-2024-0127',
        'date': '14/03/2024',
        'supplier': 'PT. Sentosa',
        'amount': 'Rp 7,200,000',
        'status': 'Pending'
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section title
        const Padding(
          padding: EdgeInsets.only(bottom: 16),
          child: Text(
            'Open Items',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        
        // Item cards
        ...items.map((item) => _buildItemCard(item)).toList(),
        
        // View more button
        Padding(
          padding: const EdgeInsets.only(top: 16),
          child: Center(
            child: TextButton.icon(
              onPressed: () {},
              icon: const Text('View More'),
              label: const Icon(Icons.arrow_forward, size: 16),
              style: TextButton.styleFrom(foregroundColor: Colors.grey[600]),
            ),
          ),
        ),
      ],
    );
  }

  // Individual item card for mobile view
  Widget _buildItemCard(Map<String, dynamic> item) {
    Color statusColor;
    if (item['status'] == 'Approved') {
      statusColor = Colors.green;
    } else if (item['status'] == 'Pending') {
      statusColor = Colors.orange;
    } else {
      statusColor = Colors.red;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  item['id'],
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    item['status'],
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.w500,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildInfoRow('Date', item['date']),
            _buildInfoRow('Supplier', item['supplier']),
            _buildInfoRow('Amount', item['amount']),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () {},
                  child: const Text('Details'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD23F8D),
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Process'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Helper method for item card info rows
  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopNavBar(bool isMobile) {
    return Container(
      height: 64,
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Hamburger menu for mobile and tablet
          if (isMobile)
            IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () {
                _scaffoldKey.currentState?.openDrawer();
              },
            ),

          // Search Bar - Simplified for mobile
          Expanded(
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE0E0E0)),
              ),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: isMobile ? 'Search' : 'Search transactions',
                  hintStyle: TextStyle(color: Colors.grey[400]),
                  prefixIcon: Icon(Icons.search, color: Colors.grey[400]),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),

          // Notification Icon
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_outlined, size: 24),
                onPressed: () {},
              ),
              Positioned(
                right: 8,
                top: 8,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Text(
                      '1',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          // Message Icon - Hide on very small screens
          if (!isMobile || MediaQuery.of(context).size.width > 360)
            Stack(
              children: [
                IconButton(
                  icon: const Icon(Icons.email_outlined, size: 24),
                  onPressed: () {},
                ),
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: Text(
                        '1',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),

          const SizedBox(width: 16),

          // User Profile - simplified for mobile
          if (isMobile)
            CircleAvatar(
              radius: 18,
              backgroundColor: Theme.of(context).primaryColor,
              child: const Text(
                'ND',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            )
          else
            Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: Theme.of(context).primaryColor,
                  child: const Text(
                    'ND',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Text('ndap', style: TextStyle(fontWeight: FontWeight.w500)),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildTasksSection() {
    return Container(
      padding: const EdgeInsets.all(20),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Tasks',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              TextButton.icon(
                onPressed: () {},
                icon: const Text('Show All'),
                label: const Icon(Icons.arrow_forward, size: 16),
                style: TextButton.styleFrom(foregroundColor: Colors.grey[600]),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Task Cards
          const TaskCard(
            priority: 'High Priority',
            title: 'Stock Opname has not been performed',
            date: '12/03/2025 09:41',
            status: 'Needs Attention',
            statusColor: Colors.red,
            icon: Icons.error_outline,
            iconColor: Colors.red,
          ),
          const Divider(height: 24),
          const TaskCard(
            priority: 'Medium Priority',
            title: 'PO-2024-0125 awaiting acceptance from PT. K...',
            date: '12/03/2025 09:41',
            status: 'Waiting for Action',
            statusColor: Colors.orange,
            icon: Icons.warning_amber_outlined,
            iconColor: Colors.orange,
          ),
          const Divider(height: 24),
          const TaskCard(
            priority: 'High Priority',
            title: 'PO-2025-0222 awaiting acceptance from PT. K...',
            date: '12/03/2025 09:41',
            status: 'Needs Attention',
            statusColor: Colors.red,
            icon: Icons.error_outline,
            iconColor: Colors.red,
          ),
        ],
      ),
    );
  }

  // Stats cards for mobile view - vertical layout with action buttons
  Widget _buildStatsCardsMobile() {
    return Column(
      children: [
        // Outstanding PO
        _buildMobileStatsCard(
          title: 'Outstanding PO',
          value: '3',
          onPressed: () {
            _navigateToPOPage();
          },
        ),
        const SizedBox(height: 16),

        // Outstanding Direct Purchase
        _buildMobileStatsCard(
          title: 'Outstanding Direct Purchase',
          value: '5',
          onPressed: () {
            _navigateToDirectPurchasePage();
          },
        ),
        const SizedBox(height: 16),

        // Outstanding Transfer Out
        _buildMobileStatsCard(
          title: 'Outstanding Transfer Out',
          value: '8',
          onPressed: () {
            _navigateToTransferOutPage();
          },
        ),
      ],
    );
  }

  // Mobile stats card with action button
  Widget _buildMobileStatsCard({
    required String title,
    required String value,
    required VoidCallback onPressed,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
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
          Text(
            title,
            style: TextStyle(fontSize: 14, color: Colors.grey[700]),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFD23F8D),
                ),
              ),
              ElevatedButton(
                onPressed: onPressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD23F8D),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text('View'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Vertical stats cards for desktop/tablet
  Widget _buildStatsCardsVertical() {
    return Column(
      children: [
        // First row - 2 cards
        Row(
          children: [
            // Outstanding PO
            Expanded(
              child: _buildStatsCardWithAction(
                title: 'Outstanding PO',
                value: '3',
                onPressed: _navigateToPOPage,
              ),
            ),
            const SizedBox(width: 16),

            // Outstanding Direct Purchase
            Expanded(
              child: _buildStatsCardWithAction(
                title: 'Outstanding Direct Purchase',
                value: '5',
                onPressed: _navigateToDirectPurchasePage,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Second row - 1 card
        _buildStatsCardWithAction(
          title: 'Outstanding Transfer Out',
          value: '8',
          onPressed: _navigateToTransferOutPage,
        ),
      ],
    );
  }

  // Stats card with action button for desktop/tablet
  Widget _buildStatsCardWithAction({
    required String title,
    required String value,
    required VoidCallback onPressed,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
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
          Text(
            title,
            style: TextStyle(fontSize: 14, color: Colors.grey[700]),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFD23F8D),
                ),
              ),
              ElevatedButton(
                onPressed: onPressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD23F8D),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text('View'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Navigation functions for the buttons
  void _navigateToPOPage() {
    // Navigate to PO page
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Navigating to Purchase Orders')),
    );
    // In a real app, you would use Navigator to navigate to the PO page
    // Navigator.push(context, MaterialPageRoute(builder: (context) => POPage()));
  }

  void _navigateToDirectPurchasePage() {
    // Navigate to Direct Purchase page
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Navigating to Direct Purchase')),
    );
    // In a real app, you would use Navigator to navigate to the Direct Purchase page
    // Navigator.push(context, MaterialPageRoute(builder: (context) => DirectPurchasePage()));
  }

  void _navigateToTransferOutPage() {
    // Navigate to Transfer Out page
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Navigating to Transfer Out')),
    );
    // In a real app, you would use Navigator to navigate to the Transfer Out page
    // Navigator.push(context, MaterialPageRoute(builder: (context) => TransferOutPage()));
  }
}