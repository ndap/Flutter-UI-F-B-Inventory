import 'package:flutter/material.dart';
import '../../widgets/dashboard/sidebar.dart';
import '../../widgets/dashboard/mobile_drawer.dart';
import '../../widgets/dashboard/top_nav_bar.dart';
import '../../utils/responsive.dart';

class StockOPName extends StatefulWidget {
  const StockOPName({super.key});

  @override
  State<StockOPName> createState() => _StockOPName();
}

class _StockOPName extends State<StockOPName>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _topSearchController = TextEditingController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Sample data for pending requests
  late List<Map<String, dynamic>> _pendingRequests;

  // Sample data for approved requests
  late List<Map<String, dynamic>> _approvedRequests;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    // Sample data for pending requests
    _pendingRequests = [
      {
        'docNum': 'SO-2024-0125',
        'date': '15/03/2024',
        'outlet': 'HAUS Senopati',
        'qty': 75,
        'status': 'Pending',
      },
      {
        'docNum': 'SO-2024-0126',
        'date': '16/03/2024',
        'outlet': 'HAUS Kemang',
        'qty': 50,
        'status': 'Pending',
      },
      {
        'docNum': 'SO-2024-0127',
        'date': '17/03/2024',
        'outlet': 'HAUS Tangerang',
        'qty': 120,
        'status': 'Pending',
      },
    ];

    // Sample data for approved requests
    _approvedRequests = [
      {
        'docNum': 'SO-2024-0123',
        'date': '12/03/2024',
        'outlet': 'HAUS Senopati',
        'qty': 85,
        'status': 'Completed',
      },
      {
        'docNum': 'SO-2024-0124',
        'date': '13/03/2024',
        'outlet': 'HAUS Kemang',
        'qty': 65,
        'status': 'Completed',
      },
    ];
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    _topSearchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isMobile = Responsive.isMobile(context);
    final bool isTablet = Responsive.isTablet(context);

    return Scaffold(
      key: _scaffoldKey,
      drawer: isMobile || isTablet ? const MobileDrawer() : null,
      body: Responsive(
        mobile: _buildMobileLayout(),
        tablet: _buildTabletLayout(),
        desktop: _buildDesktopLayout(),
      ),
    );
  }

  Widget _buildMobileLayout() {
    return SafeArea(
      child: Column(
        children: [
          TopNavBar(
            isMobile: true,
            scaffoldKey: _scaffoldKey,
            showMenuButton: true, // Add this parameter
          ),
          Expanded(child: _buildMaterialRequestContent(true, false)),
        ],
      ),
    );
  }

  Widget _buildTabletLayout() {
    return SafeArea(
      child: Column(
        children: [
          TopNavBar(
            isMobile: false,
            scaffoldKey: _scaffoldKey,
            showMenuButton: true, // Add this parameter
          ),
          Expanded(child: _buildMaterialRequestContent(false, true)),
        ],
      ),
    );
  }

  Widget _buildDesktopLayout() {
    return SafeArea(
      child: Row(
        children: [
          const Sidebar(),
          Expanded(
            child: Column(
              children: [
                TopNavBar(
                  isMobile: false,
                  scaffoldKey: _scaffoldKey,
                  showMenuButton: false, // Desktop doesn't need menu button
                ),
                Expanded(child: _buildMaterialRequestContent(false, false)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMaterialRequestContent(bool isMobile, bool isTablet) {
    return Container(
      width: double.infinity,
      margin: isMobile ? const EdgeInsets.symmetric(horizontal: 4) : null,
      padding: EdgeInsets.all(isMobile ? 8 : 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Add Material Request Title
          Padding(
            padding: EdgeInsets.only(bottom: isMobile ? 12 : 24),
            child: Text(
              "Stock Opname",
              style: TextStyle(
                fontSize: isMobile ? 24 : 28,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF111827),
              ),
            ),
          ),

          // Header with Search and Actions
          Container(
            padding: EdgeInsets.all(isMobile ? 8 : 24),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Color(0xFFF1F5F9), width: 1),
              ),
            ),
            child: Column(
              children: [
                if (isMobile) ...[
                  // Mobile: Stack vertically
                  Container(
                    height: 48,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8F9FA),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                    ),
                    child: TextField(
                      controller: _searchController,
                      decoration: const InputDecoration(
                        hintText: 'Search',
                        hintStyle: TextStyle(color: Color(0xFF9CA3AF)),
                        prefixIcon: Icon(
                          Icons.search,
                          color: Color(0xFF9CA3AF),
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 15),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: _buildFilterButton()),
                      const SizedBox(width: 16),
                      Expanded(flex: 2, child: _buildAddButton(isMobile)),
                    ],
                  ),
                ] else ...[
                  // Desktop & Tablet: Single row
                  Row(
                    children: [
                      // Search Field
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
                              hintText: 'Search',
                              hintStyle: TextStyle(color: Color(0xFF9CA3AF)),
                              prefixIcon: Icon(
                                Icons.search,
                                color: Color(0xFF9CA3AF),
                              ),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(
                                vertical: 15,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),

                      // Filter Button
                      _buildFilterButton(),
                      const SizedBox(width: 16),

                      // Add New Material Request Button
                      _buildAddButton(isMobile),
                    ],
                  ),
                ],
              ],
            ),
          ),

          // Tabs
          Container(
            padding: EdgeInsets.symmetric(horizontal: isMobile ? 8 : 24),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Color(0xFFF1F5F9), width: 1),
              ),
            ),
            child: TabBar(
              controller: _tabController,
              labelColor: const Color(0xFFE91E63),
              unselectedLabelColor: const Color(0xFF6B7280),
              indicatorColor: const Color(0xFFE91E63),
              indicatorWeight: 3,
              tabs: const [
                Tab(text: 'Ongoing'),
                Tab(text: 'Completed'),
              ],
            ),
          ),

          // Tab Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // Pending Requests Tab
                _pendingRequests.isEmpty
                    ? const Center(child: Text('No pending requests'))
                    : _buildRequestTable(_pendingRequests, isMobile, isTablet),

                // Approved Requests Tab
                _approvedRequests.isEmpty
                    ? const Center(child: Text('No Received requests'))
                    : _buildRequestTable(_approvedRequests, isMobile, isTablet),
              ],
            ),
          ),

          // Pagination
          Container(
            padding: EdgeInsets.all(isMobile ? 8 : 24),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: Color(0xFFF1F5F9), width: 1),
              ),
            ),
            child: isMobile
                ? Column(
                    children: [
                      const Text(
                        '1 - 10 of 13 Pages',
                        style: TextStyle(
                          color: Color(0xFF6B7280),
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildPaginationButton(Icons.chevron_left),
                          _buildPaginationButton(Icons.chevron_right),
                        ],
                      ),
                    ],
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        '1 - 10 of 13 Pages',
                        style: TextStyle(
                          color: Color(0xFF6B7280),
                          fontSize: 14,
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildPaginationButton(Icons.chevron_left),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE91E63),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              '1',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: const Color(0xFFE5E7EB),
                              ),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              '2',
                              style: TextStyle(color: Color(0xFF6B7280)),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: const Color(0xFFE5E7EB),
                              ),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              '3',
                              style: TextStyle(color: Color(0xFF6B7280)),
                            ),
                          ),
                          const SizedBox(width: 8),
                          _buildPaginationButton(Icons.chevron_right),
                        ],
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterButton() {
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
          Text(
            'Filter',
            style: TextStyle(
              color: Color(0xFF6B7280),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddButton(bool isMobile) {
    return ElevatedButton.icon(
      onPressed: () {
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return const AddStockOpnameDialog();
          },
        );
      },
      icon: const Icon(Icons.add, size: 20),
      label: Text(isMobile ? 'Add New' : 'Add New Stock Opname'),
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFFE91E63),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        elevation: 0,
      ),
    );
  }

  Widget _buildRequestTable(
    List<Map<String, dynamic>> requests,
    bool isMobile,
    bool isTablet,
  ) {
    if (requests.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox_outlined, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No requests found',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    if (isMobile) {
      return ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        itemCount: requests.length,
        itemBuilder: (context, index) =>
            _buildMobileRequestCard(requests[index]),
      );
    } else {
      return SingleChildScrollView(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 24),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFE5E7EB)),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              // Table Header
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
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
                    _buildHeaderCell('DocNum', flex: 2),
                    _buildHeaderCell('Date', flex: 2),
                    _buildHeaderCell('Outlet', flex: 2),
                    _buildHeaderCell('Qty', flex: 1),
                    _buildHeaderCell('Status', flex: 2),
                    _buildHeaderCell('Action', flex: 1),
                  ],
                ),
              ),
              // Table Rows
              ...requests.asMap().entries.map((entry) {
                int index = entry.key;
                Map<String, dynamic> request = entry.value;
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: index == requests.length - 1
                            ? Colors.transparent
                            : const Color(0xFFE5E7EB),
                        width: 1,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      _buildDataCell(request['docNum'], flex: 2),
                      _buildDataCell(request['date'], flex: 2),
                      _buildDataCell(request['outlet'], flex: 2),
                      _buildDataCell(request['qty'].toString(), flex: 1),
                      _buildStatusCell(request['status'], flex: 2),
                      _buildActionCell(flex: 1),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      );
    }
  }

  Widget _buildHeaderCell(String text, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 13,
          color: Color(0xFF374151),
        ),
      ),
    );
  }

  Widget _buildDataCell(String text, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
      ),
    );
  }

  Widget _buildStatusCell(String status, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Align(
        alignment: Alignment.centerLeft, // Align the container to the left
        child: Container(
          width: 140, // Fixed width for the status container
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: status == 'Completed'
                ? const Color(0xFFF0FDF4)
                : const Color(0xFFFEF3C7),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            status,
            style: TextStyle(
              fontSize: 12,
              color: status == 'Completed'
                  ? const Color(0xFF16A34A)
                  : const Color(0xFFD97706),
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }

  Widget _buildActionCell({int flex = 1}) {
    return Expanded(
      flex: flex,
      child: ElevatedButton(
        onPressed: () {},
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFE91E63),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          elevation: 0,
        ),
        child: const Text('Detail', style: TextStyle(fontSize: 12)),
      ),
    );
  }

  Widget _buildMobileRequestCard(Map<String, dynamic> request) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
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
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.spaceBetween,
              children: [
                Text(
                  request['docNum'],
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
                    color: request['status'] == 'Completed'
                        ? const Color(0xFFF0FDF4)
                        : const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    request['status'],
                    style: TextStyle(
                      fontSize: 12,
                      color: request['status'] == 'Completed'
                          ? const Color(0xFF16A34A)
                          : const Color(0xFFD97706),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildInfoRow('Date', request['date']),
            _buildInfoRow('Outlet', request['outlet']),
            _buildInfoRow('Qty', request['qty'].toString()),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {},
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
              style: const TextStyle(color: Color(0xFF6B7280), fontSize: 14),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 14,
                color: Color(0xFF374151),
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaginationButton(IconData icon) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE5E7EB)),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Center(
        child: Icon(icon, size: 16, color: const Color(0xFF6B7280)),
      ),
    );
  }
}

class AddStockOpnameDialog extends StatefulWidget {
  const AddStockOpnameDialog({super.key});

  @override
  State<AddStockOpnameDialog> createState() => _AddStockOpnameDialogState();
}

class _AddStockOpnameDialogState extends State<AddStockOpnameDialog> {
  // Constants for consistent styling
  static const double _borderRadius = 8.0;
  static const double _inputHeight = 44.0;
  static const double _spacing = 16.0;
  static const double _smallSpacing = 8.0;
  static const Color _borderColor = Color(0xFFD1D5DB);
  static const Color _primaryColor = Color(0xFFE91E63);
  static const Color _textColor = Color(0xFF374151);
  static const Color _disabledColor = Color(0xFFF9FAFB);
  static const Color _inputBgColor = Color(0xFFF9FAFB);
  static const Color _labelColor = Color(0xFF6B7280);

  final TextEditingController _stockOpnameNoController =
      TextEditingController();
  final TextEditingController _stockOpnameDateController =
      TextEditingController();
  final TextEditingController _inputStockOpnameDateController =
      TextEditingController();
  final TextEditingController _countedByController = TextEditingController();
  final TextEditingController _preparedByController = TextEditingController();
  final TextEditingController _outletStoreController = TextEditingController();

  final List<Map<String, dynamic>> _items = [];

  // Sample data for dropdowns
  final List<String> _itemNames = ['Boba', 'Tea', 'Coffee', 'Milk', 'Sugar'];
  final List<String> _units = ['gram', 'kg', 'pcs', 'liter', 'ml'];

  @override
  void initState() {
    super.initState();
    // Initialize with one empty item
    _addItem();

    // Set current date for date fields
    final now = DateTime.now();
    final formattedDate =
        '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}';
    _stockOpnameDateController.text = formattedDate;
    _inputStockOpnameDateController.text = formattedDate;
  }

  @override
  void dispose() {
    _stockOpnameNoController.dispose();
    _stockOpnameDateController.dispose();
    _inputStockOpnameDateController.dispose();
    _countedByController.dispose();
    _preparedByController.dispose();
    _outletStoreController.dispose();

    for (var item in _items) {
      item['qtyController']?.dispose();
    }
    super.dispose();
  }

  void _addItem() {
    setState(() {
      _items.add({
        'itemCode': '',
        'itemName': '',
        'qtyController': TextEditingController(),
        'uom': '',
      });
    });
  }

  void _removeItem(int index) {
    setState(() {
      final item = _items[index];
      (item['qtyController'] as TextEditingController).dispose();
      _items.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isMobile = MediaQuery.of(context).size.width < 768;
    final double dialogPadding = isMobile ? _spacing : 40.0;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.all(dialogPadding),
      child: Container(
        width: isMobile ? double.infinity : 800,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.9,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(_borderRadius),
          boxShadow: [
            BoxShadow(
              color: Color.fromRGBO(0, 0, 0, 0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: EdgeInsets.all(isMobile ? _spacing : 24),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: _borderColor, width: 1),
                ),
              ),
              child: Row(
                children: [
                  Text(
                    'Add New Stock Opname',
                    style: TextStyle(
                      fontSize: isMobile ? 18 : 20,
                      fontWeight: FontWeight.w600,
                      color: _textColor,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, color: Color(0xFF6B7280)),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    tooltip: 'Close',
                  ),
                ],
              ),
            ),

            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(isMobile ? _spacing : 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Form fields in responsive layout
                    if (isMobile)
                      ..._buildMobileFormFields()
                    else
                      ..._buildDesktopFormFields(),

                    SizedBox(height: isMobile ? 20 : 24),

                    // Items section
                    Text(
                      'Item',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: _textColor,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Items table/cards
                    if (isMobile)
                      ..._buildMobileItems()
                    else
                      ..._buildDesktopItems(),

                    SizedBox(height: _spacing),

                    // Add Item button
                    _buildAddItemButton(),
                  ],
                ),
              ),
            ),

            // Footer
            Container(
              padding: EdgeInsets.all(isMobile ? _spacing : 24),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: _borderColor, width: 1)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(color: Color(0xFF6B7280)),
                    ),
                  ),
                  SizedBox(width: _smallSpacing + 4),
                  ElevatedButton(
                    onPressed: _handleSubmit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primaryColor,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(
                        horizontal: isMobile ? 20 : 24,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                      elevation: 0,
                    ),
                    child: const Text('Add'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Handle form submission
  void _handleSubmit() {
    // Validate form data
    if (_stockOpnameNoController.text.isEmpty) {
      _showErrorSnackBar('Please enter Stock Opname Number');
      return;
    }
    if (_countedByController.text.isEmpty) {
      _showErrorSnackBar('Please enter Counted By');
      return;
    }
    if (_items.isEmpty) {
      _showErrorSnackBar('Please add at least one item');
      return;
    }

    Navigator.of(context).pop();
    _showSuccessSnackBar('Stock Opname created successfully!');
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.green),
    );
  }

  Widget _buildAddItemButton() {
    return OutlinedButton.icon(
      onPressed: _addItem,
      icon: Icon(Icons.add, size: 16, color: _primaryColor),
      label: Text('Add Item', style: TextStyle(color: _primaryColor)),
      style: OutlinedButton.styleFrom(
        side: BorderSide(color: _primaryColor),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
    );
  }

  List<Widget> _buildMobileFormFields() {
    return [
      _buildTextField('No. Stock Opname', _stockOpnameNoController),
      SizedBox(height: _spacing),
      _buildDateField('Stock Opname Date', _stockOpnameDateController),
      SizedBox(height: _spacing),
      _buildDateField(
        'Input Stock Opname Date',
        _inputStockOpnameDateController,
      ),
      SizedBox(height: _spacing),
      _buildTextField('Counted By', _countedByController),
      SizedBox(height: _spacing),
      _buildTextField('Prepared by', _preparedByController, enabled: false),
      SizedBox(height: _spacing),
      _buildTextField('Outlet/Store', _outletStoreController, enabled: false),
    ];
  }

  List<Widget> _buildDesktopFormFields() {
    return [
      Row(
        children: [
          Expanded(
            child: _buildTextField(
              'No. Stock Opname',
              _stockOpnameNoController,
            ),
          ),
          SizedBox(width: _spacing),
          Expanded(
            child: _buildDateField(
              'Stock Opname Date',
              _stockOpnameDateController,
            ),
          ),
        ],
      ),
      SizedBox(height: _spacing),
      Row(
        children: [
          Expanded(
            child: _buildDateField(
              'Input Stock Opname Date',
              _inputStockOpnameDateController,
            ),
          ),
          SizedBox(width: _spacing),
          Expanded(child: _buildTextField('Counted By', _countedByController)),
        ],
      ),
      SizedBox(height: _spacing),
      Row(
        children: [
          Expanded(
            child: _buildTextField(
              'Prepared by',
              _preparedByController,
              enabled: false,
            ),
          ),
          SizedBox(width: _spacing),
          Expanded(
            child: _buildTextField(
              'Outlet/Store',
              _outletStoreController,
              enabled: false,
            ),
          ),
        ],
      ),
    ];
  }

  List<Widget> _buildMobileItems() {
    return _items.asMap().entries.map((entry) {
      int index = entry.key;
      Map<String, dynamic> item = entry.value;

      return Container(
        margin: EdgeInsets.only(bottom: _smallSpacing),
        padding: EdgeInsets.all(_spacing),
        decoration: BoxDecoration(
          border: Border.all(color: _borderColor),
          borderRadius: BorderRadius.circular(_borderRadius),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildDropdownField('Item Code', item['itemCode'], [
                    'BV-001',
                    'BV-002',
                    'BV-003',
                  ]),
                ),
                SizedBox(width: _smallSpacing),
                if (_items.length > 1)
                  IconButton(
                    onPressed: () => _removeItem(index),
                    icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.red.withAlpha(25),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                      padding: const EdgeInsets.all(8),
                      minimumSize: const Size(36, 36),
                    ),
                    tooltip: 'Remove item',
                  ),
              ],
            ),
            SizedBox(height: _smallSpacing),
            _buildDropdownField('Item Name', item['itemName'], [
              'Boba',
              'Tea',
              'Coffee',
            ]),
            SizedBox(height: _smallSpacing),
            Row(
              children: [
                Expanded(child: _buildTextField('Qty', item['qtyController'])),
                SizedBox(width: _smallSpacing),
                Expanded(
                  child: _buildDropdownField('UoM', item['uom'], [
                    'gram',
                    'kg',
                    'pcs',
                  ]),
                ),
              ],
            ),
          ],
        ),
      );
    }).toList();
  }

  List<Widget> _buildDesktopItems() {
    return [
      // Table header
      Container(
        padding: EdgeInsets.all(_smallSpacing),
        decoration: BoxDecoration(
          color: const Color(0xFFF9FAFB),
          border: Border.all(color: _borderColor),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(_borderRadius),
            topRight: Radius.circular(_borderRadius),
          ),
        ),
        child: Row(
          children: [
            const Expanded(
              flex: 2,
              child: Text(
                'Item Code',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: Color(0xFF374151),
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Expanded(
              flex: 2,
              child: Text(
                'Item Name',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: Color(0xFF374151),
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Expanded(
              flex: 1,
              child: Text(
                'Qty',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: Color(0xFF374151),
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Expanded(
              flex: 1,
              child: Text(
                'UoM',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: Color(0xFF374151),
                ),
              ),
            ),
            const SizedBox(width: 40),
          ],
        ),
      ),
      // Table rows
      ..._items.asMap().entries.map((entry) {
        int index = entry.key;
        Map<String, dynamic> item = entry.value;
        bool isLast = index == _items.length - 1;

        return Container(
          padding: EdgeInsets.all(_smallSpacing),
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(color: _borderColor),
              right: BorderSide(color: _borderColor),
              bottom: BorderSide(color: _borderColor, width: isLast ? 1 : 0.5),
            ),
            borderRadius: isLast
                ? BorderRadius.only(
                    bottomLeft: Radius.circular(_borderRadius),
                    bottomRight: Radius.circular(_borderRadius),
                  )
                : null,
          ),
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: _buildDropdownField('', item['itemCode'], [
                  'BV-001',
                  'BV-002',
                  'BV-003',
                ], showLabel: false),
              ),
              SizedBox(width: _smallSpacing),
              Expanded(
                flex: 2,
                child: _buildDropdownField(
                  '',
                  item['itemName'],
                  _itemNames,
                  showLabel: false,
                ),
              ),
              SizedBox(width: _smallSpacing),
              Expanded(
                flex: 1,
                child: _buildTextField(
                  '',
                  item['qtyController'],
                  showLabel: false,
                ),
              ),
              SizedBox(width: _smallSpacing),
              Expanded(
                flex: 1,
                child: _buildDropdownField(
                  '',
                  item['uom'],
                  _units,
                  showLabel: false,
                ),
              ),
              SizedBox(width: _smallSpacing),
              if (_items.length > 1)
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: IconButton(
                    onPressed: () => _removeItem(index),
                    icon: const Icon(
                      Icons.delete,
                      color: Colors.white,
                      size: 16,
                    ),
                    padding: EdgeInsets.zero,
                    tooltip: 'Remove item',
                  ),
                )
              else
                const SizedBox(width: 32),
            ],
          ),
        );
      }),
    ];
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller, {
    bool enabled = true,
    bool showLabel = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showLabel) ...[
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: _labelColor,
            ),
          ),
          SizedBox(height: _smallSpacing / 2),
        ],
        Container(
          height: _inputHeight,
          decoration: BoxDecoration(
            color: enabled ? _inputBgColor : _disabledColor,
            borderRadius: BorderRadius.circular(_borderRadius),
          ),
          child: TextField(
            controller: controller,
            enabled: enabled,
            style: TextStyle(fontSize: 14, color: _textColor),
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderSide: BorderSide.none,
                borderRadius: BorderRadius.circular(_borderRadius),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              filled: true,
              fillColor: enabled ? _inputBgColor : _disabledColor,
              hintText: _getPlaceholder(label),
              hintStyle: TextStyle(
                color: _labelColor.withOpacity(0.5),
                fontSize: 14,
              ),
            ),
          ),
        ),
      ],
    );
  }

  String _getPlaceholder(String label) {
    switch (label) {
      case 'No. Stock Opname':
        return 'Enter stock opname number';
      case 'Counted By':
        return 'Enter counter name';
      case 'Prepared by':
        return 'Enter preparer name';
      case 'Outlet/Store':
        return 'Enter outlet/store name';
      case 'Qty':
        return 'Enter quantity';
      default:
        return '';
    }
  }

  Widget _buildDateField(String label, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: _labelColor,
          ),
        ),
        SizedBox(height: _smallSpacing / 2),
        Container(
          height: _inputHeight,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(_borderRadius),
            color: _inputBgColor,
          ),
          child: TextField(
            controller: controller,
            readOnly: true,
            style: TextStyle(fontSize: 14, color: _textColor),
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderSide: BorderSide.none,
                borderRadius: BorderRadius.circular(_borderRadius),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              filled: true,
              fillColor: _inputBgColor,
              suffixIcon: const Icon(
                Icons.calendar_today,
                size: 16,
                color: Color(0xFF6B7280),
              ),
            ),
            onTap: () async {
              final DateTime? picked = await showDatePicker(
                context: context,
                initialDate: DateTime.now(),
                firstDate: DateTime(2020),
                lastDate: DateTime(2030),
              );
              if (picked != null) {
                controller.text =
                    '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownField(
    String label,
    String value,
    List<String> options, {
    bool showLabel = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showLabel) ...[
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: _labelColor,
            ),
          ),
          SizedBox(height: _smallSpacing / 2),
        ],
        Container(
          height: _inputHeight,
          decoration: BoxDecoration(
            color: _inputBgColor,
            borderRadius: BorderRadius.circular(_borderRadius),
          ),
          child: DropdownButtonFormField<String>(
            value: value.isEmpty ? null : value,
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderSide: BorderSide.none,
                borderRadius: BorderRadius.circular(_borderRadius),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              filled: true,
              fillColor: _inputBgColor,
              hintText: _getDropdownPlaceholder(label),
              hintStyle: TextStyle(
                color: _labelColor.withOpacity(0.5),
                fontSize: 14,
              ),
            ),
            style: TextStyle(fontSize: 14, color: _textColor),
            dropdownColor: Colors.white,
            icon: const Icon(
              Icons.keyboard_arrow_down,
              color: Color(0xFF6B7280),
            ),
            items: options.map((String option) {
              return DropdownMenuItem<String>(
                value: option,
                child: Text(option),
              );
            }).toList(),
            onChanged: (String? newValue) {
              if (newValue != null) {
                setState(() {
                  switch (label) {
                    case 'Item Code':
                      _items[_items.length - 1]['itemCode'] = newValue;
                      break;
                    case 'Item Name':
                      _items[_items.length - 1]['itemName'] = newValue;
                      break;
                    case 'UoM':
                      _items[_items.length - 1]['uom'] = newValue;
                      break;
                  }
                });
              }
            },
          ),
        ),
      ],
    );
  }

  String _getDropdownPlaceholder(String label) {
    switch (label) {
      case 'Item Code':
        return 'Select item code';
      case 'Item Name':
        return 'Select item name';
      case 'UoM':
        return 'Select unit';
      default:
        return 'Select an option';
    }
  }
}
