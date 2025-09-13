import 'package:flutter/material.dart';
import '../../widgets/components/sidebar.dart';
import '../../widgets/components/top_navbar.dart';
import '../../models/direct_purchase.dart';
import '../../config/theme_config.dart';
import 'home/index.dart';
import '../../services/generalService/direct_purchase_service.dart';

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

  List<DirectPurchase> _directPurchases = [];

  @override
  void initState() {
    super.initState();
    _initializeAnimation();
    _loadDirectPurchases();
  }

  void _initializeAnimation() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
    _animationController.forward();
  }

  Future<void> _loadDirectPurchases() async {
    if (!mounted) return;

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
        });
      }
    } catch (e) {
      if (!mounted) return;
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
                if (showSidebar) const Sidebar(),

                Expanded(
                  child: Column(
                    children: [
                      TopNavBar(
                        isTablet: !showSidebar,
                        scaffoldKey: _scaffoldKey,
                        showMenuButton: !showSidebar,
                        searchController: _searchController,
                      ),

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
                                  const _DashboardHeaderWidget(),
                                  SizedBox(height: isTablet ? 32 : 40),

                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Expanded(
                                        flex: 3,
                                        child: TasksSection(),
                                      ),
                                      const SizedBox(width: 24),

                                      Expanded(
                                        flex: 2,
                                        child: StatsCards(
                                          directPurchaseCount:
                                              _getPendingDirectPurchaseCount(),
                                          onNavigateToPO: () {},
                                          onNavigateToDirectPurchase:
                                              () {},
                                          onNavigateToTransferOut: () {},
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: isTablet ? 32 : 40),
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

  int _getPendingDirectPurchaseCount() {
    return _directPurchases
        .where((dp) => dp.status.toLowerCase() == 'pending')
        .length;
  }
}

class _DashboardHeaderWidget extends StatelessWidget {
  const _DashboardHeaderWidget();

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
