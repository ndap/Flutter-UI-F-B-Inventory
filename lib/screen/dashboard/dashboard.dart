import 'package:flutter/material.dart';
import '../../widgets/sidebar.dart';
import '../../widgets/top_nav_bar.dart';
import '../../services/direct_purchase_service.dart';
import '../../models/direct_purchase.dart';
import 'main/index.dart';

class DashboardPageRefactored extends StatefulWidget {
  const DashboardPageRefactored({super.key});

  @override
  State<DashboardPageRefactored> createState() =>
      _DashboardPageRefactoredState();
}

class _DashboardPageRefactoredState extends State<DashboardPageRefactored>
    with TickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  // Direct Purchase data
  List<DirectPurchase> _directPurchases = [];
  bool _isLoadingDirectPurchases = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();
    _loadDirectPurchases();
  }

  Future<void> _loadDirectPurchases() async {
    setState(() {
      _isLoadingDirectPurchases = true;
    });

    try {
      final directPurchases = await DirectPurchaseService.getDirectPurchases();
      setState(() {
        _directPurchases = directPurchases;
        _isLoadingDirectPurchases = false;
      });
    } catch (e) {
      // If API fails, use sample data for testing
      setState(() {
        _directPurchases = _getSampleDirectPurchases();
        _isLoadingDirectPurchases = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Using sample data - API unavailable: $e'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
  }

  // Sample data for testing when API is not available
  List<DirectPurchase> _getSampleDirectPurchases() {
    return [
      DirectPurchase(
        id: 1,
        userId: '1',
        purchaseDate: '2024-03-15',
        supplier: 'PT. Supplier Utama',
        expenseType: 'Operational',
        notes: 'Pembelian rutin bulanan',
        totalAmount: '5000000',
        status: 'Pending',
        items: [],
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
        updatedAt: DateTime.now().subtract(const Duration(days: 1)),
        user: {'name': 'Admin User'},
        no: 'DP-2024-001',
      ),
      DirectPurchase(
        id: 2,
        userId: '1',
        purchaseDate: '2024-03-14',
        supplier: 'CV. Mitra Sejahtera',
        expenseType: 'Maintenance',
        notes: 'Pembelian spare part',
        totalAmount: '2500000',
        status: 'Approved',
        items: [],
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
        updatedAt: DateTime.now().subtract(const Duration(days: 2)),
        user: {'name': 'Admin User'},
        no: 'DP-2024-002',
      ),
      DirectPurchase(
        id: 3,
        userId: '1',
        purchaseDate: '2024-03-13',
        supplier: 'PT. Global Supply',
        expenseType: 'Inventory',
        notes: 'Restocking inventory',
        totalAmount: '7500000',
        status: 'Rejected',
        items: [],
        createdAt: DateTime.now().subtract(const Duration(days: 4)),
        updatedAt: DateTime.now().subtract(const Duration(days: 3)),
        user: {'name': 'Admin User'},
        no: 'DP-2024-003',
        remarks: 'Budget exceeded',
      ),
    ];
  }

  @override
  void dispose() {
    _searchController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        bool isDesktop = constraints.maxWidth > 1024;
        bool isTablet =
            constraints.maxWidth > 768 && constraints.maxWidth <= 1024;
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
                      TopNavBar(
                        isMobile: !showSidebar,
                        scaffoldKey: _scaffoldKey,
                        showMenuButton: !showSidebar,
                        searchController: _searchController,
                      ),

                      // Dashboard Content
                      Expanded(
                        child: RefreshIndicator(
                          onRefresh: _loadDirectPurchases,
                          color: const Color(0xFFE91E63),
                          child: SingleChildScrollView(
                            padding: EdgeInsets.all(
                              isMobile ? 20 : (isTablet ? 32 : 40),
                            ),
                            physics: const AlwaysScrollableScrollPhysics(),
                            child: FadeTransition(
                              opacity: _fadeAnimation,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Dashboard Header
                                  DashboardHeader(
                                    isMobile: isMobile,
                                    currentDate: _getCurrentDate(),
                                  ),
                                  SizedBox(
                                    height: isMobile
                                        ? 32
                                        : (isTablet ? 32 : 40),
                                  ),

                                  // For mobile, stack the sections vertically
                                  if (isMobile) ...[
                                    StatsCards(
                                      isMobile: isMobile,
                                      directPurchaseCount: _directPurchases
                                          .where(
                                            (dp) =>
                                                dp.status.toLowerCase() ==
                                                'pending',
                                          )
                                          .length,
                                      onNavigateToPO: _navigateToPOPage,
                                      onNavigateToDirectPurchase:
                                          _navigateToDirectPurchasePage,
                                      onNavigateToTransferOut:
                                          _navigateToTransferOutPage,
                                    ),
                                    const SizedBox(height: 32),
                                    TasksSection(isMobile: isMobile),
                                    const SizedBox(height: 32),
                                  ] else ...[
                                    // For tablet and desktop, use side-by-side layout
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        // Tasks Section (wider)
                                        Expanded(
                                          flex: 3,
                                          child: TasksSection(
                                            isMobile: isMobile,
                                          ),
                                        ),
                                        const SizedBox(width: 24),

                                        // Stats Cards (vertical layout)
                                        Expanded(
                                          flex: 2,
                                          child: StatsCards(
                                            isMobile: isMobile,
                                            directPurchaseCount:
                                                _directPurchases
                                                    .where(
                                                      (dp) =>
                                                          dp.status
                                                              .toLowerCase() ==
                                                          'pending',
                                                    )
                                                    .length,
                                            onNavigateToPO: _navigateToPOPage,
                                            onNavigateToDirectPurchase:
                                                _navigateToDirectPurchasePage,
                                            onNavigateToTransferOut:
                                                _navigateToTransferOutPage,
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(
                                      height: isMobile
                                          ? 32
                                          : (isTablet ? 32 : 40),
                                    ),
                                  ],

                                  // Item List - Use responsive version
                                  _buildResponsiveItemList(isMobile),
                                ],
                              ),
                            ),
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
      },
    );
  }

  String _getCurrentDate() {
    final now = DateTime.now();
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${now.day} ${months[now.month - 1]} ${now.year}';
  }

  // New method to handle responsive item list
  Widget _buildResponsiveItemList(bool isMobile) {
    if (isMobile) {
      return MobileItemList(
        directPurchaseItems: _convertDirectPurchasesToMap(),
        isLoading: _isLoadingDirectPurchases,
        onShowItemDetails: _showItemDetails,
      );
    } else {
      return DesktopItemList(
        directPurchases: _convertDirectPurchasesToMap(),
        isLoading: _isLoadingDirectPurchases,
        onShowItemDetails: _showItemDetails,
        onRefresh: _loadDirectPurchases,
      );
    }
  }

  List<Map<String, dynamic>> _convertDirectPurchasesToMap() {
    return _directPurchases
        .map(
          (dp) => {
            'id': dp.id,
            'no': dp.no,
            'date': dp.getFormattedPurchaseDate(),
            'supplier': dp.supplier,
            'amount': dp.getFormattedTotalAmount(),
            'status': dp.status,
            'notes': dp.notes,
            'expenseType': dp.expenseType,
            'items': dp.items,
          },
        )
        .toList();
  }

  // Show item details dialog
  void _showItemDetails(Map<String, dynamic> item) {
    final bool isMobile = MediaQuery.of(context).size.width < 768;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return ItemDetailDialog(item: item, isMobile: isMobile);
      },
    );
  }

  // Navigation functions for the buttons
  void _navigateToPOPage() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Navigating to Purchase Orders')),
    );
  }

  void _navigateToDirectPurchasePage() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Navigating to Direct Purchase')),
    );
  }

  void _navigateToTransferOutPage() {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Navigating to Transfer Out')));
  }
}
