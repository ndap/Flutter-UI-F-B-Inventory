import 'package:flutter/material.dart';
import '../../../widgets/components/sidebar.dart';
import '../../../widgets/components/top_navbar.dart';

class InboundMTP extends StatefulWidget {
  const InboundMTP({super.key});

  @override
  State<InboundMTP> createState() => _InboundMTPPageState();
}

class _InboundMTPPageState extends State<InboundMTP> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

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
          const Sidebar(currentRoute: '/inbound_mtp'),
          Expanded(
            child: Column(
              children: [
                TopNavBar(scaffoldKey: _scaffoldKey, showMenuButton: false),
                Expanded(child: _buildContent(false)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(bool isTablet) {
    return Container(
      width: double.infinity,
      margin: isTablet ? const EdgeInsets.symmetric(horizontal: 4) : null,
      padding: EdgeInsets.all(isTablet ? 8 : 24),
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
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.move_to_inbox, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'Inbound MTP Page',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF333333),
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Halaman ini belum tersedia',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
