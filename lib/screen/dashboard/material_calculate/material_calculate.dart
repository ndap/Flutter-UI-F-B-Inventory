import 'package:flutter/material.dart';
import '../../../widgets/dashboard/sidebar.dart';

class MaterialCalculatePage extends StatefulWidget {
  const MaterialCalculatePage({super.key});

  @override
  State<MaterialCalculatePage> createState() => _MaterialCalculatePageState();
}

class _MaterialCalculatePageState extends State<MaterialCalculatePage> {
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
              ? const Sidebar(currentRoute: '/material_calculate')
              : null,
          body: SafeArea(
            child: Row(
              children: [
                if (showSidebar)
                  const Sidebar(currentRoute: '/material_calculate'),
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.construction, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text(
                          'Material Calculate Page',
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
