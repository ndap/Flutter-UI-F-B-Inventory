import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import '../../widgets/dashboard/sidebar.dart';
import '../../widgets/dashboard/mobile_drawer.dart';
import '../../widgets/dashboard/top_nav_bar.dart';
import '../../utils/responsive.dart';

class WastePage extends StatefulWidget {
  const WastePage({super.key});

  @override
  State<WastePage> createState() => _WastePageState();
}

class _WastePageState extends State<WastePage>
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
        'no': 'WST-001',
        'date': '01/05/2023',
        'outlet': 'HAUS Jakarta',
        'qty': '10',
        'status': 'Pending',
      },
      {
        'no': 'WST-002',
        'date': '02/05/2023',
        'outlet': 'HAUS Bandung',
        'qty': '15',
        'status': 'Pending',
      },
      {
        'no': 'WST-003',
        'date': '03/05/2023',
        'outlet': 'HAUS Surabaya',
        'qty': '8',
        'status': 'Pending',
      },
    ];

    // Sample data for approved requests
    _approvedRequests = [
      {
        'no': 'WST-004',
        'date': '28/04/2023',
        'outlet': 'HAUS Jakarta',
        'qty': '12',
        'status': 'Approved',
      },
      {
        'no': 'WST-005',
        'date': '29/04/2023',
        'outlet': 'HAUS Bandung',
        'qty': '7',
        'status': 'Approved',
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
              "Waste",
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
                Tab(text: 'Pending'),
                Tab(text: 'Approved'),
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
                    ? const Center(child: Text('No approved requests'))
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
      onPressed: () => _showAddWasteDialog(context),
      icon: const Icon(Icons.add, size: 20),
      label: Text(isMobile ? 'Add New' : 'Add New Waste'),
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFFE91E63),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        elevation: 0,
      ),
    );
  }

  void _showAddWasteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) => const AddWasteDialog(),
      barrierDismissible: false,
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
                    _buildHeaderCell('No. Doc', flex: 2),
                    _buildHeaderCell('Date Picker', flex: 2),
                    _buildHeaderCell('Outlet/Store', flex: 2),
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
                      _buildDataCell(request['no'], flex: 2),
                      _buildDataCell(request['date'], flex: 2),
                      _buildDataCell(request['outlet'], flex: 2),
                      _buildDataCell(request['qty'], flex: 1),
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
        alignment: Alignment.centerLeft,
        child: Container(
          width: 120,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: status == 'Approved'
                ? const Color(0xFFF0FDF4)
                : const Color(0xFFFEF3C7),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            status,
            style: TextStyle(
              fontSize: 12,
              color: status == 'Approved'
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
                  request['no'],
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
                    color: request['status'] == 'Approved'
                        ? const Color(0xFFF0FDF4)
                        : const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    request['status'],
                    style: TextStyle(
                      fontSize: 12,
                      color: request['status'] == 'Approved'
                          ? const Color(0xFF16A34A)
                          : const Color(0xFFD97706),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildInfoRow('Outlet', request['outlet']),
            _buildInfoRow('Date', request['date']),
            _buildInfoRow('Qty', request['qty']),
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

class AddWasteDialog extends StatefulWidget {
  const AddWasteDialog({super.key});

  @override
  State<AddWasteDialog> createState() => _AddWasteDialogState();
}

class _AddWasteDialogState extends State<AddWasteDialog> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _noDocController = TextEditingController(
    text: 'GI - 1234',
  );
  final TextEditingController _wasteDateController = TextEditingController(
    text: '15/03/2025',
  );
  final TextEditingController _preparedByController = TextEditingController(
    text: 'John Doe',
  );
  final TextEditingController _remarksController = TextEditingController();

  // File picker variables
  PlatformFile? _selectedFile;
  bool _isUploading = false;

  final List<WasteItem> _wasteItems = [
    WasteItem(
      itemCode: 'BV-001',
      itemName: 'Bubuk Vanilla',
      qty: 100,
      uom: 'PCS',
      notes: 'Expired',
    ),
  ];

  @override
  void dispose() {
    _noDocController.dispose();
    _wasteDateController.dispose();
    _preparedByController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    setState(() {
      _isUploading = true;
    });

    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
        allowMultiple: false,
      );

      if (result != null) {
        PlatformFile file = result.files.first;

        // Check file size (max 5MB)
        if (file.size <= 5 * 1024 * 1024) {
          setState(() {
            _selectedFile = file;
          });
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('File size must be less than 5MB'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error picking file: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isUploading = false;
      });
    }
  }

  void _removeFile() {
    setState(() {
      _selectedFile = null;
    });
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  IconData _getFileIcon(String extension) {
    switch (extension.toLowerCase()) {
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'jpg':
      case 'jpeg':
      case 'png':
        return Icons.image;
      default:
        return Icons.insert_drive_file;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isMobile = Responsive.isMobile(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final dialogWidth = isMobile ? screenWidth * 0.95 : 800.0;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.all(isMobile ? 12 : 20),
      child: Container(
        width: dialogWidth,
        height: isMobile
            ? MediaQuery.of(context).size.height * 0.92
            : MediaQuery.of(context).size.height * 0.9,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          children: [
            // Header
            Container(
              padding: EdgeInsets.all(isMobile ? 16 : 24),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
                border: Border(
                  bottom: BorderSide(color: Color(0xFFE5E7EB), width: 1),
                ),
              ),
              child: Row(
                children: [
                  Text(
                    'Add New Waste',
                    style: TextStyle(
                      fontSize: isMobile ? 18 : 20,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF111827),
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, color: Color(0xFF6B7280)),
                    style: IconButton.styleFrom(
                      backgroundColor: const Color(0xFFF3F4F6),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Form Content
            Expanded(
              child: Container(
                color: Colors.white,
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(isMobile ? 16 : 24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // No. Doc and Waste Date Row
                        if (isMobile) ...[
                          _buildTextField(
                            label: 'No. Doc',
                            controller: _noDocController,
                            isRequired: true,
                          ),
                          const SizedBox(height: 16),
                          _buildDateField(
                            label: 'Waste Date',
                            controller: _wasteDateController,
                            isRequired: true,
                          ),
                          const SizedBox(height: 16),
                        ] else ...[
                          Row(
                            children: [
                              Expanded(
                                child: _buildTextField(
                                  label: 'No. Doc',
                                  controller: _noDocController,
                                  isRequired: true,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _buildDateField(
                                  label: 'Waste Date',
                                  controller: _wasteDateController,
                                  isRequired: true,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                        ],

                        // Prepared by
                        _buildTextField(
                          label: 'Prepared by',
                          controller: _preparedByController,
                          isRequired: true,
                        ),
                        const SizedBox(height: 24),

                        // Item Section
                        const Text(
                          'Item',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF111827),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Item List - Properly handle overflow with constraints
                        ...List.generate(_wasteItems.length, (index) {
                          return ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: isMobile
                                  ? MediaQuery.of(context).size.width - 64
                                  : double.infinity,
                            ),
                            child: _buildItemRow(index, isMobile),
                          );
                        }),

                        // Add Item Button
                        const SizedBox(height: 16),
                        OutlinedButton.icon(
                          onPressed: _addNewItem,
                          icon: const Icon(
                            Icons.add,
                            size: 20,
                            color: Color(0xFFE91E63),
                          ),
                          label: const Text(
                            'Add Item',
                            style: TextStyle(color: Color(0xFFE91E63)),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Color(0xFFE91E63)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Upload File Section
                        const Text(
                          'Upload file',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF111827),
                          ),
                        ),
                        const SizedBox(height: 8),

                        // File Upload Container
                        if (_selectedFile == null) ...[
                          Container(
                            width: double.infinity,
                            height: 120,
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: const Color(0xFFE5E7EB),
                              ),
                              borderRadius: BorderRadius.circular(8),
                              color: const Color(0xFFF9FAFB),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  _isUploading
                                      ? Icons.hourglass_empty
                                      : Icons.cloud_upload_outlined,
                                  size: 32,
                                  color: const Color(0xFF6B7280),
                                ),
                                const SizedBox(height: 8),
                                OutlinedButton(
                                  onPressed: _isUploading ? null : _pickFile,
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(
                                      color: Color(0xFFE5E7EB),
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                  ),
                                  child: Text(
                                    _isUploading
                                        ? 'Selecting...'
                                        : 'Choose File',
                                    style: const TextStyle(
                                      color: Color(0xFF6B7280),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ] else ...[
                          // Selected File Display
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: const Color(0xFFE5E7EB),
                              ),
                              borderRadius: BorderRadius.circular(8),
                              color: const Color(0xFFF0FDF4),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: const Color(
                                      0xFF16A34A,
                                    ).withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Icon(
                                    _getFileIcon(
                                      _selectedFile!.extension ?? '',
                                    ),
                                    color: const Color(0xFF16A34A),
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        _selectedFile!.name,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                          color: Color(0xFF111827),
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        _formatFileSize(_selectedFile!.size),
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFF6B7280),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  onPressed: _removeFile,
                                  icon: const Icon(
                                    Icons.close,
                                    color: Color(0xFF6B7280),
                                    size: 20,
                                  ),
                                  style: IconButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextButton.icon(
                            onPressed: _pickFile,
                            icon: const Icon(
                              Icons.refresh,
                              size: 16,
                              color: Color(0xFFE91E63),
                            ),
                            label: const Text(
                              'Change File',
                              style: TextStyle(
                                color: Color(0xFFE91E63),
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],

                        const SizedBox(height: 8),
                        const Text(
                          'Supported formats: JPG, PNG, PDF (Max. 5MB)',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF6B7280),
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Remarks Section
                        const Text(
                          'Remarks',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF111827),
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _remarksController,
                          maxLines: 4,
                          decoration: InputDecoration(
                            hintText: 'Enter reason / remarks',
                            hintStyle: const TextStyle(
                              color: Color(0xFF9CA3AF),
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                color: Color(0xFFE5E7EB),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                color: Color(0xFFE91E63),
                              ),
                            ),
                            contentPadding: const EdgeInsets.all(12),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Footer Buttons
            Container(
              padding: EdgeInsets.all(isMobile ? 16 : 24),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
                border: Border(
                  top: BorderSide(color: Color(0xFFE5E7EB), width: 1),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFFE5E7EB)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(color: Color(0xFF6B7280)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _submitForm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE91E63),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Text('Add'),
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

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    bool isRequired = false,
    String? hintText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          style: const TextStyle(fontSize: 14, color: Color(0xFF111827)),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB), width: 1),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB), width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE91E63), width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.red, width: 1),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.red, width: 2),
            ),
            contentPadding: const EdgeInsets.all(12),
            filled: true,
            fillColor: Colors.white,
          ),
          validator: isRequired
              ? (value) {
                  if (value == null || value.isEmpty) {
                    return 'This field is required';
                  }
                  return null;
                }
              : null,
        ),
      ],
    );
  }

  Widget _buildDateField({
    required String label,
    required TextEditingController controller,
    bool isRequired = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          readOnly: true,
          decoration: InputDecoration(
            suffixIcon: const Icon(
              Icons.calendar_today,
              color: Color(0xFF6B7280),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE91E63)),
            ),
            contentPadding: const EdgeInsets.all(12),
            filled: true,
            fillColor: const Color(0xFFF9FAFB),
          ),
          onTap: () async {
            DateTime? pickedDate = await showDatePicker(
              context: context,
              initialDate: DateTime.now(),
              firstDate: DateTime(2020),
              lastDate: DateTime(2030),
            );
            if (pickedDate != null) {
              controller.text =
                  "${pickedDate.day.toString().padLeft(2, '0')}/${pickedDate.month.toString().padLeft(2, '0')}/${pickedDate.year}";
            }
          },
          validator: isRequired
              ? (value) {
                  if (value == null || value.isEmpty) {
                    return 'This field is required';
                  }
                  return null;
                }
              : null,
        ),
      ],
    );
  }

  Widget _buildItemRow(int index, bool isMobile) {
    final item = _wasteItems[index];

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE5E7EB)),
        borderRadius: BorderRadius.circular(8),
        color: Colors.white,
      ),
      child: Column(
        children: [
          if (isMobile) ...[
            // Mobile Layout - Stack vertically with better overflow handling
            _buildDropdownField(
              label: 'Item Code',
              value: item.itemCode,
              items: ['BV-001', 'BV-002', 'BV-003'],
              onChanged: (value) {
                setState(() {
                  _wasteItems[index].itemCode = value ?? '';
                });
              },
            ),
            const SizedBox(height: 16),
            _buildDropdownField(
              label: 'Item Name',
              value: item.itemName,
              items: ['Bubuk Vanilla', 'Bubuk Coklat', 'Bubuk Strawberry'],
              onChanged: (value) {
                setState(() {
                  _wasteItems[index].itemName = value ?? '';
                });
              },
            ),
            const SizedBox(height: 16),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Flexible(
                    flex: 1,
                    child: _buildNumberField(
                      label: 'Qty',
                      value: item.qty,
                      onChanged: (value) {
                        setState(() {
                          _wasteItems[index].qty = value;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    flex: 1,
                    child: _buildReadOnlyField(label: 'UoM', value: item.uom),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Flexible(
                    flex: 3,
                    child: _buildDropdownField(
                      label: 'Notes',
                      value: item.notes,
                      items: ['Expired', 'Damaged', 'Quality Issue'],
                      onChanged: (value) {
                        setState(() {
                          _wasteItems[index].notes = value ?? '';
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Padding(
                    padding: const EdgeInsets.only(top: 24),
                    child: SizedBox(
                      width: 48,
                      height: 48,
                      child: IconButton(
                        onPressed: () => _removeItem(index),
                        icon: const Icon(
                          Icons.delete,
                          color: Colors.red,
                          size: 20,
                        ),
                        style: IconButton.styleFrom(
                          backgroundColor: const Color(0xFFFEE2E2),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            // Desktop Layout - Responsive row with overflow protection
            LayoutBuilder(
              builder: (context, constraints) {
                final isNarrow = constraints.maxWidth < 800;

                if (isNarrow) {
                  // Use tablet-like layout for narrow desktop screens
                  return Column(
                    children: [
                      Row(
                        children: [
                          Flexible(
                            flex: 2,
                            child: _buildDropdownField(
                              label: 'Item Code',
                              value: item.itemCode,
                              items: ['BV-001', 'BV-002', 'BV-003'],
                              onChanged: (value) {
                                setState(() {
                                  _wasteItems[index].itemCode = value ?? '';
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Flexible(
                            flex: 3,
                            child: _buildDropdownField(
                              label: 'Item Name',
                              value: item.itemName,
                              items: [
                                'Bubuk Vanilla',
                                'Bubuk Coklat',
                                'Bubuk Strawberry',
                              ],
                              onChanged: (value) {
                                setState(() {
                                  _wasteItems[index].itemName = value ?? '';
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Flexible(
                            flex: 1,
                            child: _buildNumberField(
                              label: 'Qty',
                              value: item.qty,
                              onChanged: (value) {
                                setState(() {
                                  _wasteItems[index].qty = value;
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Flexible(
                            flex: 1,
                            child: _buildReadOnlyField(
                              label: 'UoM',
                              value: item.uom,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Flexible(
                            flex: 2,
                            child: _buildDropdownField(
                              label: 'Notes',
                              value: item.notes,
                              items: ['Expired', 'Damaged', 'Quality Issue'],
                              onChanged: (value) {
                                setState(() {
                                  _wasteItems[index].notes = value ?? '';
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Padding(
                            padding: const EdgeInsets.only(top: 24),
                            child: SizedBox(
                              width: 48,
                              height: 48,
                              child: IconButton(
                                onPressed: () => _removeItem(index),
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                  size: 20,
                                ),
                                style: IconButton.styleFrom(
                                  backgroundColor: const Color(0xFFFEE2E2),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                } else {
                  // Full desktop layout for wide screens
                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minWidth: constraints.maxWidth,
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 120,
                            child: _buildDropdownField(
                              label: 'Item Code',
                              value: item.itemCode,
                              items: ['BV-001', 'BV-002', 'BV-003'],
                              onChanged: (value) {
                                setState(() {
                                  _wasteItems[index].itemCode = value ?? '';
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          SizedBox(
                            width: 160,
                            child: _buildDropdownField(
                              label: 'Item Name',
                              value: item.itemName,
                              items: [
                                'Bubuk Vanilla',
                                'Bubuk Coklat',
                                'Bubuk Strawberry',
                              ],
                              onChanged: (value) {
                                setState(() {
                                  _wasteItems[index].itemName = value ?? '';
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          SizedBox(
                            width: 80,
                            child: _buildNumberField(
                              label: 'Qty',
                              value: item.qty,
                              onChanged: (value) {
                                setState(() {
                                  _wasteItems[index].qty = value;
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          SizedBox(
                            width: 80,
                            child: _buildReadOnlyField(
                              label: 'UoM',
                              value: item.uom,
                            ),
                          ),
                          const SizedBox(width: 12),
                          SizedBox(
                            width: 120,
                            child: _buildDropdownField(
                              label: 'Notes',
                              value: item.notes,
                              items: ['Expired', 'Damaged', 'Quality Issue'],
                              onChanged: (value) {
                                setState(() {
                                  _wasteItems[index].notes = value ?? '';
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Padding(
                            padding: const EdgeInsets.only(top: 24),
                            child: SizedBox(
                              width: 48,
                              height: 48,
                              child: IconButton(
                                onPressed: () => _removeItem(index),
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                  size: 20,
                                ),
                                style: IconButton.styleFrom(
                                  backgroundColor: const Color(0xFFFEE2E2),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF374151),
          ),
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          value: value,
          isExpanded: true,
          items: items.map((String item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(
                item,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 14),
              ),
            );
          }).toList(),
          onChanged: onChanged,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE91E63)),
            ),
            contentPadding: const EdgeInsets.all(12),
            filled: true,
            fillColor: const Color(0xFFF9FAFB),
          ),
        ),
      ],
    );
  }

  Widget _buildNumberField({
    required String label,
    required int value,
    required ValueChanged<int> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          initialValue: value.toString(),
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE91E63)),
            ),
            contentPadding: const EdgeInsets.all(12),
            filled: true,
            fillColor: const Color(0xFFF9FAFB),
          ),
          onChanged: (value) {
            final intValue = int.tryParse(value) ?? 0;
            onChanged(intValue);
          },
        ),
      ],
    );
  }

  Widget _buildReadOnlyField({required String label, required String value}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF374151),
          ),
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFE5E7EB)),
            borderRadius: BorderRadius.circular(8),
            color: const Color(0xFFF3F4F6),
          ),
          child: Text(
            value,
            style: const TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  void _addNewItem() {
    setState(() {
      _wasteItems.add(
        WasteItem(
          itemCode: 'BV-001',
          itemName: 'Bubuk Vanilla',
          qty: 1,
          uom: 'PCS',
          notes: 'Expired',
        ),
      );
    });
  }

  void _removeItem(int index) {
    if (_wasteItems.length > 1) {
      setState(() {
        _wasteItems.removeAt(index);
      });
    }
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      // Create waste data object
      final wasteData = {
        'noDoc': _noDocController.text,
        'wasteDate': _wasteDateController.text,
        'preparedBy': _preparedByController.text,
        'items': _wasteItems
            .map(
              (item) => {
                'itemCode': item.itemCode,
                'itemName': item.itemName,
                'qty': item.qty,
                'uom': item.uom,
                'notes': item.notes,
              },
            )
            .toList(),
        'remarks': _remarksController.text,
        'hasFile': _selectedFile != null,
        'fileName': _selectedFile?.name,
        'fileSize': _selectedFile?.size,
        'fileExtension': _selectedFile?.extension,
      };

      // Handle form submission - Here you would normally send data to API

      Navigator.of(context).pop();

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _selectedFile != null
                ? 'Waste record added successfully with file: ${_selectedFile!.name}'
                : 'Waste record added successfully',
          ),
          backgroundColor: const Color(0xFF16A34A),
        ),
      );
    }
  }
}

class WasteItem {
  String itemCode;
  String itemName;
  int qty;
  String uom;
  String notes;

  WasteItem({
    required this.itemCode,
    required this.itemName,
    required this.qty,
    required this.uom,
    required this.notes,
  });
}
