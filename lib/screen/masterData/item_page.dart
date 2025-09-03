import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import '../../config/theme_config.dart';
import '../../widgets/sidebar.dart';
import '../../widgets/top_nav_bar.dart';
import '../../services/user_service.dart';
import '../../services/masterDataService/item_service.dart';
import '../../models/item.dart';
import '../../services/masterDataService/uom_service.dart';
import '../../models/uom.dart';

class ItemPage extends StatefulWidget {
  const ItemPage({super.key});

  @override
  State<ItemPage> createState() => _ItemPageState();
}

class _ItemPageState extends State<ItemPage>
    with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  Map<String, dynamic>? _userData;
  bool _isLoading = true;
  bool _isFetchingItems = false;
  bool _isAddingItem = false;
  String? _errorMessage;

  // Form controllers and variables
  final TextEditingController _itemNameController = TextEditingController();
  final TextEditingController _statusController = TextEditingController();
  String? _selectedUomId;

  // Data dari API
  List<ItemModel> items = [];
  int _currentPage = 1;
  final int _perPage = 10;
  int _total = 0;
  List<UomModel> _uomOptions = [];

  @override
  void initState() {
    super.initState();
    _checkAuthAndLoadUserData();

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
    _itemNameController.dispose();
    _statusController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _checkAuthAndLoadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    if (token == null) {
      setState(() {
        _errorMessage = 'Please login first to access this page';
        _isLoading = false;
      });
      return;
    }

    await _loadUserData();
  }

  Future<void> _loadUserData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final result = await UserService.getCurrentUser();

      if (result['success']) {
        setState(() {
          _userData = result['data'];
        });
        await _fetchItems(resetPage: true);
        await _fetchUoms();
        setState(() {
          _isLoading = false;
        });
      } else {
        setState(() {
          _userData = null;
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _userData = null;
        _isLoading = false;
      });
    }
  }

  Future<void> _fetchItems({bool resetPage = false}) async {
    if (resetPage) _currentPage = 1;
    setState(() {
      _isFetchingItems = true;
    });
    try {
      final res = await ItemService.getItems(
        page: _currentPage,
        perPage: _perPage,
      );
      if (mounted) {
        if (res['success'] == true) {
          setState(() {
            items = (res['data'] as List<ItemModel>);
            final pagination = res['pagination'] ?? {};
            _total = int.tryParse(pagination['total']?.toString() ?? '0') ?? 0;
          });
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(res['message']?.toString() ?? 'Gagal memuat data'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } finally {
      if (mounted) {
        setState(() {
          _isFetchingItems = false;
        });
      }
    }
  }

  Future<void> _fetchUoms() async {
    final res = await UomService.getUoms(page: 1, perPage: 100);
    if (mounted && res['success'] == true) {
      setState(() {
        _uomOptions = (res['data'] as List<UomModel>);
      });
    }
  }

  String _getInitials() {
    if (_userData?['full_name'] != null) {
      List<String> names = _userData!['full_name'].split(' ');
      return names.map((name) => name[0]).take(2).join().toUpperCase();
    }
    return 'AU';
  }

  String _getUserName() {
    return _userData?['full_name'] ?? '';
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
          const Sidebar(currentRoute: '/item'),
          Expanded(
            child: Column(
              children: [
                TopNavBar(
                  scaffoldKey: _scaffoldKey,
                  showMenuButton: false,
                  userData: _userData,
                  userName: _getUserName(),
                  userInitials: _getInitials(),
                ),
                Expanded(child: _buildDesktopContent()),
              ],
            ),
          ),
        ],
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
          // Page Title with Back Button
          Row(
            children: [
              IconButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                icon: const Icon(
                  Icons.arrow_back_ios,
                  color: Color(0xFF333333),
                  size: 24,
                ),
                style: IconButton.styleFrom(padding: const EdgeInsets.all(8)),
              ),
              const SizedBox(width: 16),
              Text(
                'Item Management',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF333333),
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),

          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // Add Item Section
                  _buildSimpleAddItemSection(),
                  const SizedBox(height: 32),

                  // Item List Section
                  _buildSimpleItemListSection(),
                ],
              ),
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
              // Item Name
              Flexible(
                flex: 2,
                child: _buildSimpleFormField(
                  label: 'Item Name',
                  child: _buildSimpleTextField(_itemNameController),
                ),
              ),
              const SizedBox(width: 16),

              // UoM Dropdown
              Flexible(
                flex: 1,
                child: _buildSimpleFormField(
                  label: 'UoM',
                  child: _buildUomDropdown(),
                ),
              ),
              const SizedBox(width: 16),

              // Add Button
              Container(
                margin: const EdgeInsets.only(top: 24),
                child: ElevatedButton(
                  onPressed: _addItem,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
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
                    'Add Item',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSimpleItemListSection() {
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
            'Item List',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF333333),
            ),
          ),
          const SizedBox(height: 24),

          // Simple Table with loading state
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: _isFetchingItems
                ? Padding(
                    key: const ValueKey('loading'),
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        SizedBox(width: 12),
                        Text('Memuat data item...'),
                      ],
                    ),
                  )
                : Table(
                    key: const ValueKey('table'),
                    border: TableBorder.all(
                      color: const Color(0xFFE5E7EB),
                      width: 1,
                    ),
                    columnWidths: const {
                      0: FlexColumnWidth(2),
                      1: FlexColumnWidth(3),
                      2: FlexColumnWidth(2),
                      3: FlexColumnWidth(2),
                      4: FlexColumnWidth(2),
                    },
                    children: [
                      // Header
                      const TableRow(
                        decoration: BoxDecoration(color: Color(0xFFF9FAFB)),
                        children: [
                          Padding(
                            padding: EdgeInsets.all(12),
                            child: Text(
                              'Item ID',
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
                              'UoM',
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
                              'Created At',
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
                              'Actions',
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
                      ...items.map((item) {
                        return TableRow(
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(12),
                              child: Text(
                                item.itemId,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF6B7280),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(12),
                              child: Text(
                                item.itemName,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF6B7280),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(12),
                              child: Text(
                                item.uomName ?? item.uomId ?? '-',
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF6B7280),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(12),
                              child: Text(
                                _formatDate(item.createdAt),
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF6B7280),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: IconButton(
                                  tooltip: 'Edit',
                                  onPressed: () => _showEditItemDialog(item),
                                  icon: const Icon(
                                    Icons.edit,
                                    color: Color(0xFF2563EB),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      }),
                    ],
                  ),
          ),

          const SizedBox(height: 24),

          // Pagination and Refresh
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${((_currentPage - 1) * _perPage) + 1} - ${((_currentPage - 1) * _perPage) + items.length} of $_total',
                style: const TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
              ),
              ElevatedButton(
                onPressed: _isFetchingItems ? null : _refreshData,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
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
                child: _isFetchingItems
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Refresh',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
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

  Widget _buildSimpleTextField(
    TextEditingController controller, {
    String? placeholder,
  }) {
    return Container(
      height: 48,
      constraints: const BoxConstraints(minWidth: 120),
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
            borderSide: BorderSide(color: AppTheme.primaryColor, width: 2),
          ),
          hintText: placeholder,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
        ),
        style: const TextStyle(fontSize: 14, color: Color(0xFF374151)),
      ),
    );
  }

  Widget _buildStatusDropdown() {
    return Container(
      height: 48,
      constraints: const BoxConstraints(minWidth: 120),
      child: DropdownButtonFormField<String>(
        value: _statusController.text.isEmpty
            ? 'Active'
            : _statusController.text,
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
            borderSide: BorderSide(color: AppTheme.primaryColor, width: 2),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
        ),
        items: ['Active', 'Inactive'].map((String status) {
          return DropdownMenuItem<String>(
            value: status,
            child: Text(
              status,
              style: const TextStyle(fontSize: 14, color: Color(0xFF374151)),
            ),
          );
        }).toList(),
        onChanged: (String? newValue) {
          if (newValue != null) {
            _statusController.text = newValue;
          }
        },
      ),
    );
  }

  Widget _buildUomDropdown() {
    return Container(
      height: 48,
      constraints: const BoxConstraints(minWidth: 120),
      child: DropdownButtonFormField<String>(
        value: _selectedUomId,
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
            borderSide: BorderSide(color: AppTheme.primaryColor, width: 2),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
        ),
        hint: const Text('Pilih UoM'),
        isExpanded: true,
        items: _uomOptions
            .map(
              (u) => DropdownMenuItem<String>(
                value: u.uomId,
                child: Text(
                  u.uomName,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF374151),
                  ),
                ),
              ),
            )
            .toList(),
        onChanged: (String? newValue) {
          setState(() {
            _selectedUomId = newValue;
          });
        },
      ),
    );
  }

  Future<void> _addItem() async {
    if (_itemNameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in item name'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_selectedUomId == null || _selectedUomId!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select UoM'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isAddingItem = true;
    });
    try {
      final res = await ItemService.createItem(
        itemName: _itemNameController.text,
        uomId: _selectedUomId!,
      );
      if (!mounted) return;
      if (res['success'] == true) {
        _itemNameController.clear();
        _statusController.clear();
        _selectedUomId = null;
        await _fetchItems(resetPage: true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white, size: 20),
                SizedBox(width: 12),
                Text(
                  'Item added successfully!',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            backgroundColor: AppTheme.primaryColor,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            margin: const EdgeInsets.all(16),
            duration: const Duration(seconds: 3),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(res['message']?.toString() ?? 'Gagal menambah item'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isAddingItem = false;
        });
      }
    }
  }

  Future<void> _refreshData() async {
    await _fetchItems();
    if (!mounted) return;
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
        backgroundColor: AppTheme.primaryColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  String _formatDate(dynamic date) {
    if (date == null) return '-';
    DateTime? parsed;
    if (date is DateTime) {
      parsed = date.toLocal();
    } else if (date is String) {
      try {
        parsed = DateTime.parse(date).toLocal();
      } catch (_) {
        return date; // fallback ke string asli jika parsing gagal
      }
    } else {
      return date.toString();
    }
    return DateFormat('dd MMM yyyy HH:mm').format(parsed);
  }

  Future<void> _showEditItemDialog(ItemModel item) async {
    final TextEditingController nameCtrl = TextEditingController(
      text: item.itemName,
    );
    String? selectedUom = item.uomId;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        bool isSaving = false;
        String? errorTextName;
        String? errorTextUom;

        return StatefulBuilder(
          builder: (context, setLocalState) {
            Future<void> handleSave() async {
              final newName = nameCtrl.text.trim();
              if (newName.isEmpty ||
                  selectedUom == null ||
                  selectedUom!.isEmpty) {
                setLocalState(() {
                  errorTextName = newName.isEmpty
                      ? 'Nama item wajib diisi'
                      : null;
                  errorTextUom = (selectedUom == null || selectedUom!.isEmpty)
                      ? 'Pilih UoM terlebih dahulu'
                      : null;
                });
                return;
              }
              setLocalState(() {
                errorTextName = null;
                errorTextUom = null;
                isSaving = true;
              });
              final res = await ItemService.updateItem(
                itemId: item.itemId,
                itemName: newName,
                uomId: selectedUom!,
              );
              if (!mounted) return;
              if (res['success'] == true) {
                Navigator.of(context).pop();
                await _fetchItems();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Row(
                      children: [
                        Icon(Icons.check_circle, color: Colors.white, size: 20),
                        SizedBox(width: 12),
                        Text(
                          'Item updated successfully!',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    backgroundColor: AppTheme.primaryColor,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    margin: const EdgeInsets.all(16),
                    duration: const Duration(seconds: 3),
                  ),
                );
              } else {
                setLocalState(() {
                  isSaving = false;
                  errorTextName =
                      res['message']?.toString() ?? 'Gagal mengupdate item';
                });
              }
            }

            return Dialog(
              insetPadding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 24,
              ),
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppTheme.primaryColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              Icons.edit,
                              color: AppTheme.primaryColor,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Edit Item',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF111827),
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'Perbarui nama dan UoM item',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF6B7280),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Tutup',
                            onPressed: isSaving
                                ? null
                                : () => Navigator.of(context).pop(),
                            icon: const Icon(
                              Icons.close,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Divider(height: 1, color: Color(0xFFE5E7EB)),
                      const SizedBox(height: 16),
                      _buildSimpleFormField(
                        label: 'Item Name',
                        child: TextField(
                          controller: nameCtrl,
                          autofocus: true,
                          onSubmitted: (_) {
                            if (!isSaving) handleSave();
                          },
                          decoration: InputDecoration(
                            hintText: 'Masukkan nama item',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                color: Color(0xFFD1D5DB),
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                color: Color(0xFFD1D5DB),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(
                                color: AppTheme.primaryColor,
                                width: 2,
                              ),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 14,
                            ),
                            errorText:
                                errorTextName == null || errorTextName!.isEmpty
                                ? null
                                : errorTextName,
                          ),
                          onChanged: (_) {
                            if (errorTextName != null) {
                              setLocalState(() {
                                errorTextName = null;
                              });
                            }
                          },
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildSimpleFormField(
                        label: 'UoM',
                        child: Container(
                          height: 48,
                          constraints: const BoxConstraints(minWidth: 120),
                          child: DropdownButtonFormField<String>(
                            value: selectedUom,
                            items: _uomOptions
                                .map(
                                  (u) => DropdownMenuItem<String>(
                                    value: u.uomId,
                                    child: Text(
                                      u.uomName,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: Color(0xFF374151),
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: isSaving
                                ? null
                                : (val) {
                                    setLocalState(() {
                                      selectedUom = val;
                                      if (errorTextUom != null) {
                                        errorTextUom = null;
                                      }
                                    });
                                  },
                            decoration: InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                  color: Color(0xFFD1D5DB),
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                  color: Color(0xFFD1D5DB),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(
                                  color: AppTheme.primaryColor,
                                  width: 2,
                                ),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 12,
                              ),
                              errorText:
                                  errorTextUom == null || errorTextUom!.isEmpty
                                  ? null
                                  : errorTextUom,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          OutlinedButton(
                            onPressed: isSaving
                                ? null
                                : () => Navigator.of(context).pop(),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              side: const BorderSide(color: Color(0xFFD1D5DB)),
                              foregroundColor: const Color(0xFF374151),
                            ),
                            child: const Text('Batal'),
                          ),
                          const SizedBox(width: 10),
                          ElevatedButton(
                            onPressed: isSaving ? null : handleSave,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primaryColor,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              elevation: 2,
                            ),
                            child: isSaving
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text(
                                    'Simpan',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
