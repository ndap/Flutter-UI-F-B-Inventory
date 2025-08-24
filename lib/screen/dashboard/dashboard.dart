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
  String? _errorMessage;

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
      _errorMessage = null;
    });

    try {
      final response = await DirectPurchaseService.getDirectPurchases(
        perPage: 10, // Ambil 10 data terbaru untuk dashboard
        page: 1,
        sortBy: 'created_at',
        sortOrder: 'desc',
      );

      if (response.success) {
        setState(() {
          _directPurchases = response.data;
          _isLoadingDirectPurchases = false;
        });
      } else {
        setState(() {
          _errorMessage = response.message ?? 'Failed to load direct purchases';
          _isLoadingDirectPurchases = false;
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: ${response.message}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Network error: ${e.toString()}';
        _isLoadingDirectPurchases = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Network error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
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
                                      directPurchaseCount:
                                          _getPendingDirectPurchaseCount(),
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
                                                _getPendingDirectPurchaseCount(),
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

  // Helper method untuk menghitung pending direct purchases
  int _getPendingDirectPurchaseCount() {
    return _directPurchases
        .where((dp) => dp.status.toLowerCase() == 'pending')
        .length;
  }

  // New method to handle responsive item list
  Widget _buildResponsiveItemList(bool isMobile) {
    if (_errorMessage != null) {
      return _buildErrorWidget();
    }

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

  Widget _buildErrorWidget() {
    return Container(
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Column(
        children: [
          Icon(Icons.error_outline, color: Colors.red.shade600, size: 48),
          const SizedBox(height: 16),
          Text(
            'Failed to load data',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.red.shade700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _errorMessage ?? 'Unknown error occurred',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.red.shade600),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _loadDirectPurchases,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade600,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _convertDirectPurchasesToMap() {
    return _directPurchases
        .map(
          (dp) => {
            'id': dp.directPurchaseId,
            'no': dp.directPurchaseId,
            'date': dp.getFormattedPurchaseDate(),
            'supplier': dp.purchaseStoreName,
            'amount': dp.getFormattedTotalAmount(),
            'status': dp.status,
            'notes': dp.notes,
            'expenseType': dp.expense?['expense_name'] ?? 'N/A',
            'details': dp.details,
            'createdBy': dp.createdBy,
            'isInterface': dp.isInterface,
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
