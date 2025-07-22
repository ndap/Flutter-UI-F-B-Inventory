import 'package:flutter/material.dart';
import '../../../widgets/dashboard/sidebar.dart';

class InboundMTP extends StatefulWidget {
  const InboundMTP({super.key});

  @override
  State<InboundMTP> createState() => _InboundMTPPageState();
}

class _InboundMTPPageState extends State<InboundMTP> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        bool isDesktop = constraints.maxWidth > 1024;
        bool showSidebar = isDesktop;

        return Scaffold(
          key: _scaffoldKey,
          backgroundColor: const Color(0xFFF5F5F5),
          drawer: !showSidebar
              ? const Sidebar(currentRoute: '/inbound_mtp')
              : null,
          body: SafeArea(
            child: Row(
              children: [
                if (showSidebar) const Sidebar(currentRoute: '/inbound_mtp'),
                Expanded(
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
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
