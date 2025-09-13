import 'package:flutter/material.dart';
import '../../../widgets/components/sidebar.dart';
import '../../../widgets/components/top_navbar.dart';
import '../../../config/theme_config.dart';
import 'transfer_in/transfer_in_screen.dart';

class TransferInPage extends StatefulWidget {
  const TransferInPage({super.key});

  @override
  State<TransferInPage> createState() => _TransferInPageState();
}

class _TransferInPageState extends State<TransferInPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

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
                Expanded(child: _buildTransferInContent()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransferInContent() {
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
      child: TransferInScreen(),
    );
  }

}
