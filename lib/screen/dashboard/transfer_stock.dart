import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import '../../widgets/dashboard/sidebar.dart';
import '../../widgets/dashboard/mobile_drawer.dart';
import '../../widgets/dashboard/top_nav_bar.dart';
import '../../utils/responsive.dart';

class TransferStock extends StatefulWidget {
  const TransferStock({super.key});

  @override
  State<TransferStock> createState() => _TransferStock();
}

class _TransferStock extends State<TransferStock>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _topSearchController = TextEditingController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Sample data for pending requests
  late List<Map<String, dynamic>> _pendingRequests;

  // Sample data for approved requests
  late List<Map<String, dynamic>> _approvedRequests;

  // Form controllers for Transfer dialog
  final TextEditingController _transferNumberController =
      TextEditingController();
  final TextEditingController _transferDateController = TextEditingController();
  final TextEditingController _sourceLocationController =
      TextEditingController();
  final TextEditingController _destinationLocationController =
      TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  // Item list for form
  List<Map<String, dynamic>> _formItems = [];

  // File picker state
  final List<PlatformFile> _uploadedFiles = [];
  bool _isPickingFile = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(_handleTabChange);

    // Sample data for transfer out
    _pendingRequests = [
      {
        'docNum': 'TO-2024-0125',
        'date': '15/03/2024',
        'outlet': 'HAUS Senopati',
        'qty': 75,
        'status': 'Shipping',
      },
      {
        'docNum': 'TO-2024-0126',
        'date': '16/03/2024',
        'outlet': 'HAUS Kemang',
        'qty': 50,
        'status': 'Pending',
      },
      {
        'docNum': 'TO-2024-0127',
        'date': '17/03/2024',
        'outlet': 'HAUS Tangerang',
        'qty': 120,
        'status': 'Completed',
      },
    ];

    // Sample data for transfer in
    _approvedRequests = [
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

  void _handleTabChange() {
    // This will trigger a rebuild when the tab changes
    setState(() {});
  }

  @override
  void dispose() {
    _tabController.removeListener(_handleTabChange);
    _tabController.dispose();
    _searchController.dispose();
    _topSearchController.dispose();
    _transferNumberController.dispose();
    _transferDateController.dispose();
    _sourceLocationController.dispose();
    _destinationLocationController.dispose();
    _notesController.dispose();
    // Dispose item controllers
    for (var item in _formItems) {
      item['qtyController']?.dispose();
    }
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
      padding: EdgeInsets.all(isMobile ? 12 : 24),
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
            padding: const EdgeInsets.only(bottom: 24),
            child: Text(
              _tabController.index == 0 ? "Transfer Out" : "Transfer In",
              style: TextStyle(
                fontSize: isMobile ? 24 : 28,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF111827),
              ),
            ),
          ),

          // Header with Search and Actions
          Container(
            padding: EdgeInsets.all(isMobile ? 12 : 24),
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
            padding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 24),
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
                Tab(text: 'Transfer Out'),
                Tab(text: 'Transfer In'),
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
            padding: EdgeInsets.all(isMobile ? 12 : 24),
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
        _showAddTransferDialog(isMobile);
      },
      icon: const Icon(Icons.add, size: 20),
      label: Text(
        isMobile
            ? 'Add New'
            : _tabController.index == 0
            ? 'Add New Transfer Out'
            : 'Add New Transfer In',
      ),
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
                    _buildHeaderCell('No. Transfer', flex: 2),
                    _buildHeaderCell('Transfer Date', flex: 2),
                    _buildHeaderCell(
                      _tabController.index == 0
                          ? 'Destination Outlet'
                          : 'Source Outlet',
                      flex: 2,
                    ),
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
            color: _getStatusColor(status),
            borderRadius: BorderRadius.circular(16),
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
            Wrap(
              spacing: 8,
              runSpacing: 4,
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
                    color: _getStatusColor(request['status']),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    request['status'],
                    style: TextStyle(
                      fontSize: 12,
                      color: _getStatusTextColor(request['status']),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildInfoRow('Transfer Date', request['date']),
            _buildInfoRow(
              _tabController.index == 0
                  ? 'Destination Outlet'
                  : 'Source Outlet',
              request['outlet'],
            ),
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

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Completed':
      case 'Received':
        return const Color(0xFFF0FDF4); // Green background
      case 'Shipping':
        return const Color(0xFFEFF6FF); // Blue background
      case 'Pending':
      default:
        return const Color(0xFFFEF3C7); // Yellow background
    }
  }

  Color _getStatusTextColor(String status) {
    switch (status) {
      case 'Completed':
      case 'Received':
        return const Color(0xFF16A34A); // Green text
      case 'Shipping':
        return const Color(0xFF3B82F6); // Blue text
      case 'Pending':
      default:
        return const Color(0xFFD97706); // Yellow/amber text
    }
  }

  Future<void> _pickFile() async {
    if (_isPickingFile) return;

    setState(() {
      _isPickingFile = true;
    });

    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
        allowMultiple: true, // Allow multiple files
      );

      if (result != null) {
        List<PlatformFile> validFiles = [];
        List<String> errorMessages = [];

        for (final file in result.files) {
          // Check if file already exists
          bool fileExists = _uploadedFiles.any(
            (f) => f.name == file.name && f.size == file.size,
          );
          if (fileExists) {
            errorMessages.add('File "${file.name}" already added');
            continue;
          }

          // Validate file size
          if (file.size > 5 * 1024 * 1024) {
            errorMessages.add(
              'File "${file.name}" is too large (${_formatFileSize(file.size)}). Max size: 5MB',
            );
            continue;
          }

          // Validate file type
          final allowedExtensions = ['jpg', 'jpeg', 'png', 'pdf'];
          final fileExtension = file.extension?.toLowerCase() ?? '';
          if (!allowedExtensions.contains(fileExtension)) {
            errorMessages.add(
              'File "${file.name}" has unsupported format. Please select JPG, JPEG, PNG, or PDF files.',
            );
            continue;
          }

          validFiles.add(file);
        }

        if (validFiles.isNotEmpty) {
          // Simulate upload process
          await _simulateUpload();

          setState(() {
            _uploadedFiles.addAll(validFiles);
          });

          if (validFiles.length == 1) {
            _showSuccessSnackBar(
              'File "${validFiles.first.name}" added successfully!',
            );
          } else {
            _showSuccessSnackBar(
              '${validFiles.length} files added successfully!',
            );
          }
        }

        // Show error messages if any
        if (errorMessages.isNotEmpty) {
          _showErrorSnackBar(errorMessages.join('\n'));
        }
      }
    } catch (e) {
      _showErrorSnackBar('Error selecting file: ${e.toString()}');
    } finally {
      setState(() {
        _isPickingFile = false;
      });
    }
  }

  Future<void> _simulateUpload() async {
    // Simulate upload progress
    await Future.delayed(const Duration(milliseconds: 500));
  }

  void _showSuccessSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Expanded(child: Text(message)),
            ],
          ),
          backgroundColor: const Color(0xFF10B981),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  void _showErrorSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error_outline, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Expanded(child: Text(message)),
            ],
          ),
          backgroundColor: const Color(0xFFEF4444),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  void _removeFile(PlatformFile file) {
    setState(() {
      _uploadedFiles.removeWhere(
        (f) => f.name == file.name && f.size == file.size,
      );
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.delete_outline, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Text('File "${file.name}" removed'),
          ],
        ),
        backgroundColor: const Color(0xFF6B7280),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _removeAllFiles() {
    final count = _uploadedFiles.length;
    setState(() {
      _uploadedFiles.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.delete_sweep, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Text('$count files removed'),
          ],
        ),
        backgroundColor: const Color(0xFF6B7280),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        duration: const Duration(seconds: 2),
      ),
    );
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
        return Icons.description;
    }
  }

  Color _getFileIconColor(String extension) {
    switch (extension.toLowerCase()) {
      case 'pdf':
        return const Color(0xFFDC2626); // Red for PDF
      case 'jpg':
      case 'jpeg':
      case 'png':
        return const Color(0xFF059669); // Green for images
      default:
        return const Color(0xFF3B82F6); // Blue for other files
    }
  }

  Color _getUploadStatusColor() {
    if (_uploadedFiles.isNotEmpty) {
      return const Color(0xFF10B981); // Green for success
    } else if (_isPickingFile) {
      return const Color(0xFF3B82F6); // Blue for loading
    } else {
      return const Color(0xFF6B7280); // Gray for default
    }
  }

  Widget _buildUploadedFilesList() {
    if (_uploadedFiles.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Uploaded Files (${_uploadedFiles.length})',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF374151),
              ),
            ),
            if (_uploadedFiles.length > 1)
              TextButton.icon(
                onPressed: _removeAllFiles,
                icon: const Icon(
                  Icons.delete_sweep,
                  size: 16,
                  color: Colors.red,
                ),
                label: const Text(
                  'Remove All',
                  style: TextStyle(color: Colors.red, fontSize: 12),
                ),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  minimumSize: Size.zero,
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        ...(_uploadedFiles.asMap().entries.map((entry) {
          final index = entry.key;
          final file = entry.value;
          return _buildFileCard(file, index);
        })),
      ],
    );
  }

  Widget _buildFileCard(PlatformFile file, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          // ignore: deprecated_member_use
          color: _getFileIconColor(file.extension ?? '').withOpacity(0.2),
        ),
      ),
      child: Row(
        children: [
          // File Icon
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              // ignore: deprecated_member_use
              color: _getFileIconColor(file.extension ?? '').withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(
              _getFileIcon(file.extension ?? ''),
              color: _getFileIconColor(file.extension ?? ''),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),

          // File Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        file.name,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF374151),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.check, size: 10, color: Color(0xFF10B981)),
                          SizedBox(width: 2),
                          Text(
                            'Ready',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF10B981),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Text(
                      _formatFileSize(file.size),
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 3,
                      height: 3,
                      decoration: const BoxDecoration(
                        color: Color(0xFF6B7280),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      (file.extension ?? 'unknown').toUpperCase(),
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF6B7280),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Remove Button
          IconButton(
            onPressed: () => _removeFile(file),
            icon: const Icon(Icons.close, color: Colors.red, size: 18),
            tooltip: 'Remove file',
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          ),
        ],
      ),
    );
  }

  void _showAddTransferDialog(bool isMobile) {
    // Initialize form data
    _transferNumberController.clear(); // Kosongkan default
    // Set default date to current date
    final now = DateTime.now();
    _transferDateController.text =
        '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}';
    _sourceLocationController.clear(); // Kosongkan default
    _destinationLocationController.clear(); // Kosongkan default
    _notesController.clear();
    _uploadedFiles.clear(); // Reset uploaded files
    // Reset drag state
    _formItems = []; // Kosongkan items default

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              backgroundColor: Colors.white,
              child: Container(
                width: isMobile
                    ? MediaQuery.of(context).size.width * 0.95
                    : 800,
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.9,
                  maxWidth: isMobile
                      ? MediaQuery.of(context).size.width * 0.95
                      : 800,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header
                    Container(
                      padding: EdgeInsets.all(isMobile ? 16 : 24),
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: Color(0xFFF1F5F9)),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _tabController.index == 0
                                ? 'Add Transfer Out'
                                : 'Add Transfer In',
                            style: TextStyle(
                              fontSize: isMobile ? 18 : 20,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF111827),
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(
                              Icons.close,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Form Content
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.all(isMobile ? 12 : 24),
                        child: _buildTransferForm(isMobile, setDialogState),
                      ),
                    ),

                    // Footer Buttons
                    Container(
                      padding: EdgeInsets.all(isMobile ? 16 : 24),
                      decoration: const BoxDecoration(
                        border: Border(
                          top: BorderSide(color: Color(0xFFF1F5F9)),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text(
                              'Close',
                              style: TextStyle(
                                color: Color(0xFF6B7280),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: () {
                              // Handle create action
                              Navigator.of(context).pop();

                              // Show success message with file info
                              String fileInfo = '';
                              if (_uploadedFiles.isNotEmpty) {
                                fileInfo =
                                    ' with ${_uploadedFiles.length} file${_uploadedFiles.length > 1 ? 's' : ''}';
                              }

                              _showSuccessSnackBar(
                                '${_tabController.index == 0 ? 'Transfer Out' : 'Transfer In'} created successfully$fileInfo!',
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFE91E63),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text('Create'),
                                if (_uploadedFiles.isNotEmpty) ...[
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.attach_file,
                                          size: 12,
                                          color: Colors.white,
                                        ),
                                        const SizedBox(width: 2),
                                        Text(
                                          '${_uploadedFiles.length}',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildTransferForm(bool isMobile, StateSetter setDialogState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Top Row - Transfer Number and Date
        if (isMobile) ...[
          _buildFormField(
            label: _tabController.index == 0
                ? 'No. Transfer Out'
                : 'No. Transfer In',
            child: _buildDropdownField(
              _transferNumberController.text,
              [
                _tabController.index == 0 ? 'TO-2024-0125' : 'TI-2024-0125',
                _tabController.index == 0 ? 'TO-2024-0126' : 'TI-2024-0126',
                _tabController.index == 0 ? 'TO-2024-0127' : 'TI-2024-0127',
              ],
              (value) {
                _transferNumberController.text = value!;
              },
              placeholder: 'Select transfer number',
            ),
          ),
          const SizedBox(height: 16),
          _buildFormField(
            label: 'Transfer Date',
            child: _buildDateField(_transferDateController),
          ),
        ] else ...[
          Row(
            children: [
              Expanded(
                child: _buildFormField(
                  label: _tabController.index == 0
                      ? 'No. Transfer Out'
                      : 'No. Transfer In',
                  child: _buildDropdownField(
                    _transferNumberController.text,
                    [
                      _tabController.index == 0
                          ? 'TO-2024-0125'
                          : 'TI-2024-0125',
                      _tabController.index == 0
                          ? 'TO-2024-0126'
                          : 'TI-2024-0126',
                      _tabController.index == 0
                          ? 'TO-2024-0127'
                          : 'TI-2024-0127',
                    ],
                    (value) {
                      _transferNumberController.text = value!;
                    },
                    placeholder: 'Select transfer number',
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildFormField(
                  label: 'Transfer Date',
                  child: _buildDateField(_transferDateController),
                ),
              ),
            ],
          ),
        ],

        const SizedBox(height: 16),

        // Location Row
        if (isMobile) ...[
          _buildFormField(
            label: _tabController.index == 0
                ? 'Source Location'
                : 'Destination Location',
            child: _buildDropdownField(
              _sourceLocationController.text,
              [
                'HAUS Jakarta',
                'HAUS Senopati',
                'HAUS Kemang',
                'HAUS Tangerang',
              ],
              (value) {
                _sourceLocationController.text = value!;
              },
              placeholder: 'Select source location',
            ),
          ),
          const SizedBox(height: 16),
          _buildFormField(
            label: _tabController.index == 0
                ? 'Destination Location'
                : 'Source Location',
            child: _buildDropdownField(
              _destinationLocationController.text,
              [
                'HAUS Tangerang',
                'HAUS Jakarta',
                'HAUS Senopati',
                'HAUS Kemang',
              ],
              (value) {
                _destinationLocationController.text = value!;
              },
              placeholder: 'Select destination location',
            ),
          ),
        ] else ...[
          Row(
            children: [
              Expanded(
                child: _buildFormField(
                  label: _tabController.index == 0
                      ? 'Source Location'
                      : 'Destination Location',
                  child: _buildDropdownField(
                    _sourceLocationController.text,
                    [
                      'HAUS Jakarta',
                      'HAUS Senopati',
                      'HAUS Kemang',
                      'HAUS Tangerang',
                    ],
                    (value) {
                      _sourceLocationController.text = value!;
                    },
                    placeholder: 'Select source location',
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildFormField(
                  label: _tabController.index == 0
                      ? 'Destination Location'
                      : 'Source Location',
                  child: _buildDropdownField(
                    _destinationLocationController.text,
                    [
                      'HAUS Tangerang',
                      'HAUS Jakarta',
                      'HAUS Senopati',
                      'HAUS Kemang',
                    ],
                    (value) {
                      _destinationLocationController.text = value!;
                    },
                    placeholder: 'Select destination location',
                  ),
                ),
              ),
            ],
          ),
        ],

        const SizedBox(height: 24),

        // Items Section
        _buildFormField(
          label: 'Item',
          child: Column(
            children: [
              // Item List
              ..._formItems.asMap().entries.map((entry) {
                int index = entry.key;
                Map<String, dynamic> item = entry.value;
                return _buildItemRow(item, index, isMobile, setDialogState);
              }),

              // Add Item Button
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () {
                    setDialogState(() {
                      _formItems.add({
                        'itemName': '',
                        'qty': 0,
                        'unit': '',
                        'qtyController': TextEditingController(),
                      });
                    });
                  },
                  icon: const Icon(Icons.add, color: Color(0xFFE91E63)),
                  label: const Text(
                    'Add Item',
                    style: TextStyle(color: Color(0xFFE91E63)),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // Files Summary Section (if files are uploaded)
        if (_uploadedFiles.isNotEmpty) ...[
          _buildFormField(
            label: 'Selected Files',
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF0FDF4), // Light green background
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: const Color(0xFF10B981).withOpacity(0.3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.attach_file,
                        color: Color(0xFF10B981),
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${_uploadedFiles.length} file${_uploadedFiles.length > 1 ? 's' : ''} selected:',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF10B981),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: _uploadedFiles.map((file) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: _getFileIconColor(
                              file.extension ?? '',
                            ).withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _getFileIcon(file.extension ?? ''),
                              size: 14,
                              color: _getFileIconColor(file.extension ?? ''),
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                file.name,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF374151),
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],

        // Upload File Section
        _buildFormField(
          label: _uploadedFiles.isEmpty ? 'Upload File' : 'Add More Files',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Main Upload Area
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _getUploadStatusColor(),
                    width: _uploadedFiles.isNotEmpty ? 2 : 1,
                  ),
                  boxShadow: _uploadedFiles.isNotEmpty
                      ? [
                          BoxShadow(
                            color: _getUploadStatusColor().withOpacity(0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: InkWell(
                  onTap: _isPickingFile ? null : _pickFile,
                  borderRadius: BorderRadius.circular(12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Upload Icon with Animation
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: _getUploadStatusColor().withOpacity(0.1),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: _isPickingFile
                            ? const CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Color(0xFF3B82F6),
                                ),
                              )
                            : Icon(
                                _uploadedFiles.isNotEmpty
                                    ? Icons.check_circle
                                    : Icons.cloud_upload_outlined,
                                color: _getUploadStatusColor(),
                                size: 24,
                              ),
                      ),
                      const SizedBox(height: 12),

                      // Upload Text
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        child: Text(
                          _isPickingFile
                              ? 'Selecting files...'
                              : _uploadedFiles.isNotEmpty
                              ? '${_uploadedFiles.length} file${_uploadedFiles.length > 1 ? 's' : ''} uploaded successfully!'
                              : 'Click to choose files or drag & drop',
                          key: ValueKey(
                            _isPickingFile || _uploadedFiles.isNotEmpty,
                          ),
                          style: TextStyle(
                            color: _getUploadStatusColor(),
                            fontWeight: _uploadedFiles.isNotEmpty
                                ? FontWeight.w600
                                : FontWeight.w500,
                            fontSize: 16,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: 4),

                      // Subtitle
                      if (_uploadedFiles.isEmpty && !_isPickingFile)
                        const Text(
                          'Supported formats: JPG, JPEG, PNG, PDF (Max. 5MB)',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF6B7280),
                          ),
                          textAlign: TextAlign.center,
                        ),
                    ],
                  ),
                ),
              ),
              // Uploaded Files List
              _buildUploadedFilesList(),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // File Names Summary (Compact View)
        if (_uploadedFiles.isNotEmpty) ...[
          _buildFormField(
            label: 'Attached Files (${_uploadedFiles.length})',
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFAFAFA),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ..._uploadedFiles.asMap().entries.map((entry) {
                    final index = entry.key;
                    final file = entry.value;
                    return Padding(
                      padding: EdgeInsets.only(
                        bottom: index < _uploadedFiles.length - 1 ? 8 : 0,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: _getFileIconColor(
                                file.extension ?? '',
                              ).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Icon(
                              _getFileIcon(file.extension ?? ''),
                              size: 12,
                              color: _getFileIconColor(file.extension ?? ''),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              file.name,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF374151),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(
                            _formatFileSize(file.size),
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF10B981).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.check,
                              size: 10,
                              color: Color(0xFF10B981),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],

        // Notes Section
        _buildFormField(
          label: 'Notes',
          child: TextField(
            controller: _notesController,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: 'Enter notes / remarks',
              hintStyle: const TextStyle(color: Color(0xFF9CA3AF)),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(
                  color: Color(0xFFE5E7EB),
                  width: 1,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(
                  color: Color(0xFFE5E7EB),
                  width: 1,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(
                  color: Color(0xFFE91E63),
                  width: 2,
                ),
              ),
              contentPadding: const EdgeInsets.all(12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFormField({required String label, required Widget child}) {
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
        const SizedBox(height: 8),
        child,
      ],
    );
  }

  Widget _buildDropdownField(
    String value,
    List<String> items,
    Function(String?) onChanged, {
    String? placeholder,
  }) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButtonFormField<String>(
        value: value.isEmpty ? null : value,
        isExpanded: true,
        decoration: InputDecoration(
          hintText: placeholder,
          hintStyle: const TextStyle(color: Color(0xFF9CA3AF)),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12),
        ),
        items: items.map((String item) {
          return DropdownMenuItem<String>(
            value: item,
            child: Text(item, overflow: TextOverflow.ellipsis, maxLines: 1),
          );
        }).toList(),
        onChanged: onChanged,
        icon: const Icon(Icons.expand_more, color: Color(0xFF6B7280)),
      ),
    );
  }

  Widget _buildDateField(TextEditingController controller) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: TextField(
        controller: controller,
        readOnly: true,
        decoration: const InputDecoration(
          hintText: 'Select date',
          hintStyle: TextStyle(color: Color(0xFF9CA3AF)),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 15),
          suffixIcon: Icon(
            Icons.calendar_today,
            color: Color(0xFF6B7280),
            size: 20,
          ),
        ),
        onTap: () async {
          final DateTime? pickedDate = await showDatePicker(
            context: context,
            initialDate: DateTime.now(),
            firstDate: DateTime(2000),
            lastDate: DateTime(2100),
            builder: (context, child) {
              return Theme(
                data: Theme.of(context).copyWith(
                  colorScheme: Theme.of(
                    context,
                  ).colorScheme.copyWith(primary: const Color(0xFFE91E63)),
                ),
                child: child!,
              );
            },
          );
          if (pickedDate != null) {
            controller.text =
                '${pickedDate.day.toString().padLeft(2, '0')}/${pickedDate.month.toString().padLeft(2, '0')}/${pickedDate.year}';
          }
        },
      ),
    );
  }

  Widget _buildItemRow(
    Map<String, dynamic> item,
    int index,
    bool isMobile,
    StateSetter setDialogState,
  ) {
    if (isMobile) {
      return Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xFFF8F9FA),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Item Name',
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF6B7280),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                IconButton(
                  onPressed: () {
                    setDialogState(() {
                      _formItems.removeAt(index);
                    });
                  },
                  icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: DropdownButtonFormField<String>(
                value: item['itemName'],
                isExpanded: true,
                decoration: const InputDecoration(
                  hintText: 'Select item',
                  hintStyle: TextStyle(color: Color(0xFF9CA3AF)),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 12),
                ),
                items:
                    [
                      'Bubuk Vanilla',
                      'Gula Pasir',
                      'Tepung Terigu',
                      'Mentega',
                    ].map((String itemName) {
                      return DropdownMenuItem<String>(
                        value: itemName,
                        child: Text(
                          itemName,
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                          style: const TextStyle(fontSize: 14),
                        ),
                      );
                    }).toList(),
                onChanged: (value) {
                  item['itemName'] = value!;
                },
                icon: const Icon(Icons.expand_more, color: Color(0xFF6B7280)),
              ),
            ),
            const SizedBox(height: 12),
            Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Qty',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF6B7280),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            height: 48,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: TextField(
                              controller: item['qtyController'],
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              decoration: const InputDecoration(
                                hintText: 'Enter qty',
                                hintStyle: TextStyle(color: Color(0xFF9CA3AF)),
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                              ),
                              style: const TextStyle(fontSize: 14),
                              onChanged: (value) {
                                item['qty'] = int.tryParse(value) ?? 0;
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Unit',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF6B7280),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            height: 48,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: DropdownButtonFormField<String>(
                              value: item['unit'].isEmpty ? null : item['unit'],
                              isExpanded: true,
                              decoration: const InputDecoration(
                                hintText: 'Select unit',
                                hintStyle: TextStyle(color: Color(0xFF9CA3AF)),
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                              ),
                              items: ['PCS', 'KG', 'L', 'BOX'].map((
                                String unit,
                              ) {
                                return DropdownMenuItem<String>(
                                  value: unit,
                                  child: Text(
                                    unit,
                                    style: const TextStyle(fontSize: 14),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                );
                              }).toList(),
                              onChanged: (value) {
                                item['unit'] = value!;
                              },
                              icon: const Icon(
                                Icons.expand_more,
                                size: 16,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      );
    } else {
      return Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFF8F9FA),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            // Item Name
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Item Name',
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF6B7280),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  _buildDropdownField(
                    item['itemName'],
                    ['Bubuk Vanilla', 'Gula Pasir', 'Tepung Terigu', 'Mentega'],
                    (value) {
                      item['itemName'] = value!;
                    },
                    placeholder: 'Select item',
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),

            // Qty
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Qty',
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF6B7280),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: TextField(
                      controller: item['qtyController'],
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(
                        hintText: 'Enter quantity',
                        hintStyle: TextStyle(color: Color(0xFF9CA3AF)),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 12),
                      ),
                      onChanged: (value) {
                        item['qty'] = int.tryParse(value) ?? 0;
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),

            // Unit
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Unit',
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF6B7280),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: DropdownButtonFormField<String>(
                      value: item['unit'].isEmpty ? null : item['unit'],
                      decoration: const InputDecoration(
                        hintText: 'Select unit',
                        hintStyle: TextStyle(color: Color(0xFF9CA3AF)),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 12),
                      ),
                      items: ['PCS', 'KG', 'L', 'BOX'].map((String unit) {
                        return DropdownMenuItem<String>(
                          value: unit,
                          child: Text(unit),
                        );
                      }).toList(),
                      onChanged: (value) {
                        item['unit'] = value!;
                      },
                      icon: const Icon(
                        Icons.expand_more,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),

            // Delete Button
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(8),
              ),
              child: IconButton(
                onPressed: () {
                  setDialogState(() {
                    _formItems.removeAt(index);
                  });
                },
                icon: const Icon(Icons.delete, color: Colors.white),
              ),
            ),
          ],
        ),
      );
    }
  }
}
