import 'package:flutter/material.dart';
import '../../../widgets/sidebar.dart';
import '../../../widgets/top_nav_bar.dart';
import 'widgets/index.dart' as mc_widgets;

class MaterialCalculatePage extends StatefulWidget {
  const MaterialCalculatePage({super.key});

  @override
  State<MaterialCalculatePage> createState() => _MaterialCalculatePageState();
}

class _MaterialCalculatePageState extends State<MaterialCalculatePage>
    with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  // Form controllers and variables
  String? selectedItemCode;
  String? selectedItemName;
  final TextEditingController _qtyController = TextEditingController(
    text: "100",
  );
  String? selectedUoM;

  // Sample data for dropdowns
  final List<Map<String, String>> itemCodes = [
    {'code': 'BV-001', 'name': 'Boba'},
    {'code': 'BV-002', 'name': 'Taro Bubble'},
    {'code': 'BV-003', 'name': 'Matcha Latte'},
  ];

  final List<String> uomOptions = ['gram', 'ml', 'pcs', 'kg'];

  // Sample raw material breakdown data
  final List<Map<String, dynamic>> rawMaterials = [
    {'itemCode': 'T-4', 'itemName': 'Tepung Tapioka', 'qty': 20, 'uom': 'gram'},
    {'itemCode': 'A-1', 'itemName': 'Air Mineral', 'qty': 250, 'uom': 'ml'},
    {
      'itemCode': 'B-2',
      'itemName': 'Perisa Brown Sugar',
      'qty': 100,
      'uom': 'gram',
    },
  ];

  @override
  void initState() {
    super.initState();
    selectedItemCode = 'BV-001';
    selectedItemName = 'Boba';
    selectedUoM = 'gram';

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _qtyController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFFF8FAFC),
      body: _buildDesktopLayout(),
    );
  }

  Widget _buildDesktopLayout() {
    return SafeArea(
      child: Row(
        children: [
          const Sidebar(currentRoute: '/material_calculate'),
          Expanded(
            child: Column(
              children: [
                TopNavBar(
                  scaffoldKey: _scaffoldKey,
                  showMenuButton: false,
                  searchHint: 'Search materials...',
                ),
                Expanded(child: _buildDesktopContent()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(bool isTablet) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(isTablet ? 20 : 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Enhanced Page Header
            _buildPageHeader(isTablet),
            SizedBox(height: isTablet ? 24 : 32),

            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    // Add Item Section
                    _buildAddItemSection(isTablet, isTablet),
                    SizedBox(height: isTablet ? 24 : 32),

                    // Raw Material Breakdown Section
                    _buildRawMaterialSection(isTablet, isTablet),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDesktopContent() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Simple Page Title for Desktop
          Text(
            'Material Calculate',
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Color(0xFF333333),
            ),
          ),
          const SizedBox(height: 32),

          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // Add Item Section (widgetized)
                  mc_widgets.MCAddItemSection(
                    isMobile: false,
                    isTablet: false,
                    selectedItemCode: selectedItemCode,
                    selectedItemName: selectedItemName,
                    selectedUoM: selectedUoM,
                    itemCodes: itemCodes,
                    uomOptions: uomOptions,
                    qtyController: _qtyController,
                    onItemCodeChanged: (value) {
                      setState(() {
                        selectedItemCode = value;
                        final selectedItem = itemCodes.firstWhere(
                          (item) => item['code'] == value,
                          orElse: () => itemCodes.first,
                        );
                        selectedItemName = selectedItem['name'];
                      });
                    },
                    onItemNameChanged: (value) {
                      setState(() {
                        selectedItemName = value;
                        final selectedItem = itemCodes.firstWhere(
                          (item) => item['name'] == value,
                          orElse: () => itemCodes.first,
                        );
                        selectedItemCode = selectedItem['code'];
                      });
                    },
                    onUomChanged: (value) {
                      setState(() {
                        selectedUoM = value;
                      });
                    },
                    onDelete: _deleteItem,
                    onCalculate: _calculateItem,
                  ),
                  const SizedBox(height: 32),

                  // Raw Material Breakdown Section (widgetized)
                  mc_widgets.MCRawMaterialSection(
                    isMobile: false,
                    rawMaterials: rawMaterials,
                    onRefresh: _refreshData,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPageHeader(bool isTablet) {
    return Container(
      padding: EdgeInsets.all(isTablet ? 20 : 24),
      decoration: BoxDecoration(
        color: const Color(0xFFE91E63),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFE91E63).withOpacity(0.25),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.calculate_outlined,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Material Calculate',
                  style: TextStyle(
                    fontSize: isTablet ? 22 : 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Calculate material breakdown for production',
                  style: TextStyle(
                    fontSize: isTablet ? 14 : 16,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              onPressed: _refreshData,
              icon: const Icon(
                Icons.refresh_rounded,
                color: Colors.white,
                size: 24,
              ),
              tooltip: 'Refresh Data',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSimpleAddItemSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Add Item',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF333333),
            ),
          ),
          const SizedBox(height: 24),

          // Desktop Form
          Row(
            children: [
              // Item Code
              Flexible(
                child: _buildSimpleFormField(
                  label: 'Item Code',
                  child: _buildSimpleDropdown(
                    value: selectedItemCode,
                    items: itemCodes.map((item) => item['code']!).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedItemCode = value;
                        final selectedItem = itemCodes.firstWhere(
                          (item) => item['code'] == value,
                          orElse: () => itemCodes.first,
                        );
                        selectedItemName = selectedItem['name'];
                      });
                    },
                  ),
                ),
              ),
              const SizedBox(width: 16),

              // Item Name
              Flexible(
                child: _buildSimpleFormField(
                  label: 'Item Name',
                  child: _buildSimpleDropdown(
                    value: selectedItemName,
                    items: itemCodes.map((item) => item['name']!).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedItemName = value;
                        final selectedItem = itemCodes.firstWhere(
                          (item) => item['name'] == value,
                          orElse: () => itemCodes.first,
                        );
                        selectedItemCode = selectedItem['code'];
                      });
                    },
                  ),
                ),
              ),
              const SizedBox(width: 16),

              // Qty
              Flexible(
                child: _buildSimpleFormField(
                  label: 'Qty',
                  child: _buildSimpleTextField(_qtyController),
                ),
              ),
              const SizedBox(width: 16),

              // UoM
              Flexible(
                child: _buildSimpleFormField(
                  label: 'UoM',
                  child: _buildSimpleDropdown(
                    value: selectedUoM,
                    items: uomOptions,
                    onChanged: (value) {
                      setState(() {
                        selectedUoM = value;
                      });
                    },
                  ),
                ),
              ),
              const SizedBox(width: 16),

              // Delete Button
              Container(
                margin: const EdgeInsets.only(top: 24),
                child: IconButton(
                  onPressed: _deleteItem,
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.all(16),
                  ),
                  icon: const Icon(Icons.delete, size: 24),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Calculate Item Button
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton(
              onPressed: _calculateItem,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0x0ffd23f8),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 2,
              ),
              child: const Text(
                'Calculate Item',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSimpleRawMaterialSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Raw Material Breakdown',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF333333),
            ),
          ),
          const SizedBox(height: 24),

          // Simple Table
          Table(
            border: TableBorder.all(color: const Color(0xFFE5E7EB), width: 1),
            columnWidths: const {
              0: FlexColumnWidth(2),
              1: FlexColumnWidth(3),
              2: FlexColumnWidth(1.5),
              3: FlexColumnWidth(1.5),
            },
            children: [
              // Header
              const TableRow(
                decoration: BoxDecoration(color: Color(0xFFF9FAFB)),
                children: [
                  Padding(
                    padding: EdgeInsets.all(12),
                    child: Text(
                      'Item Code',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: Color(0xFF374151),
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.all(12),
                    child: Text(
                      'Item Name',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: Color(0xFF374151),
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.all(12),
                    child: Text(
                      'Qty',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: Color(0xFF374151),
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.all(12),
                    child: Text(
                      'UoM',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: Color(0xFF374151),
                      ),
                    ),
                  ),
                ],
              ),
              // Data rows
              ...rawMaterials.map((material) {
                return TableRow(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        material['itemCode'],
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        material['itemName'],
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        material['qty'].toString(),
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        material['uom'],
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ),
                  ],
                );
              }),
            ],
          ),

          const SizedBox(height: 24),

          // Pagination and Refresh
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '1 - 10 of 13 Pages',
                style: TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
              ),
              ElevatedButton(
                onPressed: _refreshData,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 2,
                ),
                child: const Text(
                  'Refresh',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSimpleFormField({required String label, required Widget child}) {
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

  Widget _buildSimpleDropdown({
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      height: 48,
      constraints: const BoxConstraints(minWidth: 120),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFD1D5DB)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButtonFormField<String>(
        value: value,
        decoration: const InputDecoration(
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        ),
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
        style: const TextStyle(fontSize: 14, color: Color(0xFF374151)),
        isExpanded: true,
      ),
    );
  }

  Widget _buildSimpleTextField(TextEditingController controller) {
    return Container(
      height: 48,
      constraints: const BoxConstraints(minWidth: 100),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFFD23F8D)),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
        ),
        style: const TextStyle(fontSize: 14, color: Color(0xFF374151)),
      ),
    );
  }

  Widget _buildAddItemSection(bool isMobile, bool isTablet) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 20 : 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFD23F8D).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.add_box_outlined,
                  color: Color(0xFFD23F8D),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Add Item',
                style: TextStyle(
                  fontSize: isMobile ? 18 : 20,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1F2937),
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
          SizedBox(height: isMobile ? 20 : 24),

          // Form fields
          if (isMobile)
            _buildMobileForm()
          else if (isTablet)
            _buildTabletForm()
          else
            _buildDesktopForm(),

          SizedBox(height: isMobile ? 20 : 24),

          // Calculate Item Button
          Align(
            alignment: Alignment.centerRight,
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFE91E63),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFD23F8D).withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ElevatedButton.icon(
                onPressed: _calculateItem,
                icon: const Icon(
                  Icons.calculate,
                  color: Colors.white,
                  size: 20,
                ),
                label: Text(
                  'Calculate Item',
                  style: TextStyle(
                    fontSize: isMobile ? 14 : 16,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 24 : 32,
                    vertical: isMobile ? 14 : 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileForm() {
    return Column(
      children: [
        // Item Code
        _buildFormField(
          label: 'Item Code',
          child: _buildDropdown(
            value: selectedItemCode,
            items: itemCodes.map((item) => item['code']!).toList(),
            onChanged: (value) {
              setState(() {
                selectedItemCode = value;
                // Update item name based on selected code
                final selectedItem = itemCodes.firstWhere(
                  (item) => item['code'] == value,
                  orElse: () => itemCodes.first,
                );
                selectedItemName = selectedItem['name'];
              });
            },
          ),
        ),
        const SizedBox(height: 20),

        // Item Name
        _buildFormField(
          label: 'Item Name',
          child: _buildDropdown(
            value: selectedItemName,
            items: itemCodes.map((item) => item['name']!).toList(),
            onChanged: (value) {
              setState(() {
                selectedItemName = value;
                // Update item code based on selected name
                final selectedItem = itemCodes.firstWhere(
                  (item) => item['name'] == value,
                  orElse: () => itemCodes.first,
                );
                selectedItemCode = selectedItem['code'];
              });
            },
          ),
        ),
        const SizedBox(height: 20),

        // Qty and UoM - Fixed layout to prevent overflow
        Column(
          children: [
            // Qty field
            _buildFormField(
              label: 'Qty',
              child: _buildTextField(_qtyController),
            ),
            const SizedBox(height: 20),

            // UoM and Delete button in a row
            Row(
              children: [
                Expanded(
                  child: _buildFormField(
                    label: 'UoM',
                    child: _buildDropdown(
                      value: selectedUoM,
                      items: uomOptions,
                      onChanged: (value) {
                        setState(() {
                          selectedUoM = value;
                        });
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                // Delete button aligned with form fields
                Container(
                  margin: const EdgeInsets.only(top: 24),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF2F2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFFECACA)),
                  ),
                  child: IconButton(
                    onPressed: _deleteItem,
                    icon: const Icon(
                      Icons.delete_outline,
                      size: 20,
                      color: Color(0xFFEF4444),
                    ),
                    tooltip: 'Reset Form',
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTabletForm() {
    return Column(
      children: [
        // Item Code
        _buildFormField(
          label: 'Item Code',
          child: _buildDropdown(
            value: selectedItemCode,
            items: itemCodes.map((item) => item['code']!).toList(),
            onChanged: (value) {
              setState(() {
                selectedItemCode = value;
                final selectedItem = itemCodes.firstWhere(
                  (item) => item['code'] == value,
                  orElse: () => itemCodes.first,
                );
                selectedItemName = selectedItem['name'];
              });
            },
          ),
        ),
        const SizedBox(height: 20),

        // Item Name
        _buildFormField(
          label: 'Item Name',
          child: _buildDropdown(
            value: selectedItemName,
            items: itemCodes.map((item) => item['name']!).toList(),
            onChanged: (value) {
              setState(() {
                selectedItemName = value;
                final selectedItem = itemCodes.firstWhere(
                  (item) => item['name'] == value,
                  orElse: () => itemCodes.first,
                );
                selectedItemCode = selectedItem['code'];
              });
            },
          ),
        ),
        const SizedBox(height: 20),

        // Qty and UoM - Fixed layout to prevent overflow
        Column(
          children: [
            // Qty field
            _buildFormField(
              label: 'Qty',
              child: _buildTextField(_qtyController),
            ),
            const SizedBox(height: 20),

            // UoM and Delete button in a row
            Row(
              children: [
                Expanded(
                  child: _buildFormField(
                    label: 'UoM',
                    child: _buildDropdown(
                      value: selectedUoM,
                      items: uomOptions,
                      onChanged: (value) {
                        setState(() {
                          selectedUoM = value;
                        });
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                // Delete button aligned with form fields
                Container(
                  margin: const EdgeInsets.only(top: 24),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF2F2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFFECACA)),
                  ),
                  child: IconButton(
                    onPressed: _deleteItem,
                    icon: const Icon(
                      Icons.delete_outline,
                      size: 20,
                      color: Color(0xFFEF4444),
                    ),
                    tooltip: 'Reset Form',
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDesktopForm() {
    return Row(
      children: [
        // Item Code
        Flexible(
          child: _buildFormField(
            label: 'Item Code',
            child: _buildDropdown(
              value: selectedItemCode,
              items: itemCodes.map((item) => item['code']!).toList(),
              onChanged: (value) {
                setState(() {
                  selectedItemCode = value;
                  final selectedItem = itemCodes.firstWhere(
                    (item) => item['code'] == value,
                    orElse: () => itemCodes.first,
                  );
                  selectedItemName = selectedItem['name'];
                });
              },
            ),
          ),
        ),
        const SizedBox(width: 20),

        // Item Name
        Flexible(
          child: _buildFormField(
            label: 'Item Name',
            child: _buildDropdown(
              value: selectedItemName,
              items: itemCodes.map((item) => item['name']!).toList(),
              onChanged: (value) {
                setState(() {
                  selectedItemName = value;
                  final selectedItem = itemCodes.firstWhere(
                    (item) => item['name'] == value,
                    orElse: () => itemCodes.first,
                  );
                  selectedItemCode = selectedItem['code'];
                });
              },
            ),
          ),
        ),
        const SizedBox(width: 20),

        // Qty
        Flexible(
          child: _buildFormField(
            label: 'Qty',
            child: _buildTextField(_qtyController),
          ),
        ),
        const SizedBox(width: 20),

        // UoM
        Flexible(
          child: _buildFormField(
            label: 'UoM',
            child: _buildDropdown(
              value: selectedUoM,
              items: uomOptions,
              onChanged: (value) {
                setState(() {
                  selectedUoM = value;
                });
              },
            ),
          ),
        ),
        const SizedBox(width: 20),

        // Delete Button
        Container(
          margin: const EdgeInsets.only(top: 24),
          decoration: BoxDecoration(
            color: const Color(0xFFFEF2F2),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFFECACA)),
          ),
          child: IconButton(
            onPressed: _deleteItem,
            icon: const Icon(
              Icons.delete_outline,
              size: 24,
              color: Color(0xFFEF4444),
            ),
            tooltip: 'Reset Form',
            padding: const EdgeInsets.all(16),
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
            fontWeight: FontWeight.w600,
            color: Color(0xFF374151),
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 8),
        child,
      ],
    );
  }

  Widget _buildDropdown({
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      height: 48,
      constraints: const BoxConstraints(minWidth: 120),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
       
      ),
      child: DropdownButtonFormField<String>(
        value: value,
        decoration: const InputDecoration(
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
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
        style: const TextStyle(
          fontSize: 14,
          color: Color(0xFF374151),
          fontWeight: FontWeight.w500,
        ),
        dropdownColor: Colors.white,
        icon: const Icon(Icons.keyboard_arrow_down, color: Color(0xFF6B7280)),
        isExpanded: true,
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller) {
    return Container(
      height: 48,
      constraints: const BoxConstraints(minWidth: 100),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFD23F8D), width: 2),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
          fillColor: Colors.white,
          filled: true,
        ),
        style: const TextStyle(
          fontSize: 14,
          color: Color(0xFF374151),
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildRawMaterialSection(bool isMobile, bool isTablet) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 20 : 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF059669).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.list_alt,
                      color: Color(0xFF059669),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Raw Material Breakdown',
                    style: TextStyle(
                      fontSize: isMobile ? 18 : 20,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1F2937),
                      letterSpacing: 0.3,
                    ),
                  ),
                ],
              ),
              // Counter badge
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: Text(
                  '${rawMaterials.length} Items',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF6B7280),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: isMobile ? 20 : 24),

          // Table
          if (isMobile) _buildMobileTable() else _buildDesktopTable(),

          SizedBox(height: isMobile ? 20 : 24),

          // Pagination and Refresh
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.info_outline,
                    size: 16,
                    color: Color(0xFF6B7280),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '1 - 10 of 13 Pages',
                    style: TextStyle(
                      fontSize: isMobile ? 12 : 14,
                      color: const Color(0xFF6B7280),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFE91E63),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF10B981).withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ElevatedButton.icon(
                  onPressed: _refreshData,
                  icon: const Icon(
                    Icons.refresh,
                    color: Colors.white,
                    size: 18,
                  ),
                  label: Text(
                    'Refresh',
                    style: TextStyle(
                      fontSize: isMobile ? 12 : 14,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: EdgeInsets.symmetric(
                      horizontal: isMobile ? 16 : 24,
                      vertical: isMobile ? 10 : 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMobileTable() {
    return Column(
      children: rawMaterials.map((material) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFF9FAFB),
            border: Border.all(color: const Color(0xFFE5E7EB)),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD23F8D).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      material['itemCode'],
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                        color: Color(0xFFD23F8D),
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF059669).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '${material['qty']} ${material['uom']}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF059669),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                material['itemName'],
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF374151),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildDesktopTable() {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE5E7EB)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Table(
        columnWidths: const {
          0: FlexColumnWidth(2),
          1: FlexColumnWidth(3),
          2: FlexColumnWidth(1.5),
          3: FlexColumnWidth(1.5),
        },
        children: [
          // Header
          TableRow(
            decoration: const BoxDecoration(
              color: Color(0xFFF9FAFB),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            children: [
              _buildTableCell('Item Code', isHeader: true),
              _buildTableCell('Item Name', isHeader: true),
              _buildTableCell('Qty', isHeader: true),
              _buildTableCell('UoM', isHeader: true),
            ],
          ),
          // Data rows
          ...rawMaterials.asMap().entries.map((entry) {
            final index = entry.key;
            final material = entry.value;
            final isLast = index == rawMaterials.length - 1;

            return TableRow(
              decoration: BoxDecoration(
                color: index % 2 == 0 ? Colors.white : const Color(0xFFFAFAFA),
                borderRadius: isLast
                    ? const BorderRadius.only(
                        bottomLeft: Radius.circular(12),
                        bottomRight: Radius.circular(12),
                      )
                    : null,
              ),
              children: [
                _buildTableCell(material['itemCode']),
                _buildTableCell(material['itemName']),
                _buildTableCell(material['qty'].toString()),
                _buildTableCell(material['uom']),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildTableCell(String text, {bool isHeader = false}) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 14,
          fontWeight: isHeader ? FontWeight.w700 : FontWeight.w500,
          color: isHeader ? const Color(0xFF374151) : const Color(0xFF6B7280),
          letterSpacing: 0.3,
        ),
      ),
    );
  }

  void _calculateItem() {
    // Handle calculate item logic
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white, size: 20),
            SizedBox(width: 12),
            Text(
              'Item calculated successfully!',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF059669),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _deleteItem() {
    // Handle delete item logic
    setState(() {
      selectedItemCode = itemCodes.first['code'];
      selectedItemName = itemCodes.first['name'];
      _qtyController.text = '100';
      selectedUoM = 'gram';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.refresh, color: Colors.white, size: 20),
            SizedBox(width: 12),
            Text(
              'Form has been reset',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFFF59E0B),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _refreshData() {
    // Handle refresh data logic
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.refresh, color: Colors.white, size: 20),
            SizedBox(width: 12),
            Text(
              'Data refreshed successfully!',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF059669),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
