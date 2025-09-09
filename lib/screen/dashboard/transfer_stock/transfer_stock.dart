import 'package:flutter/material.dart';
import '../../../widgets/sidebar.dart';
import '../../../widgets/top_nav_bar.dart';
import '../../../config/theme_config.dart';
import 'transfer_out/transfer_out_screen.dart';
import 'transfer_in/transfer_in_screen.dart';

class TransferStock extends StatefulWidget {
  const TransferStock({super.key});

  @override
  State<TransferStock> createState() => _TransferStock();
}

class _TransferStock extends State<TransferStock>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.white,
      body: _buildDesktopLayout(),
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
                  isTablet: false,
                  scaffoldKey: _scaffoldKey,
                  showMenuButton: false,
                ),
                Expanded(child: _buildTransferStockContent()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransferStockContent() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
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
          // Tab Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                TransferOutScreen(tabController: _tabController),
                TransferInScreen(tabController: _tabController),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
