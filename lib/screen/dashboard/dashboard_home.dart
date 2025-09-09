import 'package:flutter/material.dart';
import '../../widgets/sidebar.dart';
import '../../widgets/top_nav_bar.dart';
import '../../models/direct_purchase.dart';
import '../../config/theme_config.dart';
import 'home/index.dart';
import '../../services/direct_purchase_service.dart';
import 'package:intl/intl.dart';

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
    _initializeAnimation();
    _loadDirectPurchases();
  }

  void _initializeAnimation() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800), // Reduced duration
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
    _animationController.forward();
  }

  Future<void> _loadDirectPurchases() async {
    if (!mounted) return;

    setState(() {
      _isLoadingDirectPurchases = true;
      _errorMessage = null;
    });

    try {
      final res = await DirectPurchaseService.getDirectPurchases(
        page: 1,
        perPage: 10,
        sortBy: 'created_at',
        sortOrder: 'desc',
      );

      if (!mounted) return;

      if (res.success) {
        setState(() {
          _directPurchases = res.data;
          _isLoadingDirectPurchases = false;
        });
      } else {
        setState(() {
          _errorMessage = res.message ?? 'Gagal memuat Direct Purchase';
          _isLoadingDirectPurchases = false;
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = 'Error memuat data: ${e.toString()}';
        _isLoadingDirectPurchases = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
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
        final isDesktop = constraints.maxWidth > 1024;
        final isTablet =
            constraints.maxWidth > 768 && constraints.maxWidth <= 1024;
        final showSidebar = isDesktop;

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
                        isTablet: !showSidebar,
                        scaffoldKey: _scaffoldKey,
                        showMenuButton: !showSidebar,
                        searchController: _searchController,
                      ),

                      // Dashboard Content
                      Expanded(
                        child: RefreshIndicator(
                          onRefresh: _loadDirectPurchases,
                          color: AppTheme.primaryColor,
                          child: SingleChildScrollView(
                            padding: EdgeInsets.all(isTablet ? 32 : 40),
                            physics: const AlwaysScrollableScrollPhysics(),
                            child: FadeTransition(
                              opacity: _fadeAnimation,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Dashboard Header
                                  _DashboardHeaderWidget(
                                    currentDate: _getCurrentDate(),
                                  ),
                                  SizedBox(height: isTablet ? 32 : 40),

                                  // Side-by-side layout for tablet and desktop
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      // Tasks Section (wider)
                                      const Expanded(
                                        flex: 3,
                                        child: TasksSection(),
                                      ),
                                      const SizedBox(width: 24),

                                      // Stats Cards (vertical layout)
                                      Expanded(
                                        flex: 2,
                                        child: StatsCards(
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
                                  SizedBox(height: isTablet ? 32 : 40),

                                  // Item List
                                  _buildItemList(),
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
    const months = [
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

  // Method to handle item list (desktop only)
  Widget _buildItemList() {
    if (_errorMessage != null) {
      return _ErrorWidget(
        errorMessage: _errorMessage!,
        onRetry: _loadDirectPurchases,
      );
    }

    return DesktopItemList(
      directPurchases: _convertDirectPurchasesToMap(),
      isLoading: _isLoadingDirectPurchases,
      onShowItemDetails: _showItemDetails,
      onRefresh: _loadDirectPurchases,
    );
  }

  List<Map<String, dynamic>> _convertDirectPurchasesToMap() {
    return _directPurchases
        .map(
          (dp) => {
            'id': dp.directPurchaseId,
            'no': dp.directPurchaseId,
            'date': _formatDate(dp.purchaseDate),
            'supplier': dp.purchaseStoreName,
            'amount': dp.getFormattedTotalAmount(),
            'status': dp.status,
            'notes': dp.notes,
            'expenseType': dp.expense?.expenseName ?? 'N/A',
            'details': dp.details,
            'createdBy': dp.createdBy,
            'isInterface': dp.isInterface,
          },
        )
        .toList();
  }

  String _formatDate(String dateString) {
    try {
      final dt = DateTime.parse(dateString);
      return DateFormat('dd MMM yyyy').format(dt);
    } catch (_) {
      return dateString;
    }
  }

  // Show item details dialog
  void _showItemDetails(Map<String, dynamic> item) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return ItemDetailDialog(item: item);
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

// Optimized widget classes
class _DashboardHeaderWidget extends StatelessWidget {
  final String currentDate;

  const _DashboardHeaderWidget({required this.currentDate});

  @override
  Widget build(BuildContext context) {
    return const Text(
      'Dashboard',
      style: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: Color(0xFF333333),
      ),
    );
  }
}

class _ErrorWidget extends StatelessWidget {
  final String errorMessage;
  final VoidCallback onRetry;

  const _ErrorWidget({required this.errorMessage, required this.onRetry});

  @override
  Widget build(BuildContext context) {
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
            errorMessage,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.red.shade600),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: onRetry,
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
}
