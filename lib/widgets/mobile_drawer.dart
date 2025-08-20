import 'package:flutter/material.dart';
import 'sidebar.dart';

class MobileDrawer extends StatelessWidget {
  final String? currentRoute;
  
  const MobileDrawer({super.key, this.currentRoute});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      elevation: 2.0,
      child: SafeArea(
        child: Sidebar(
          currentRoute: currentRoute,
          // Add this callback to close drawer after navigation
          onNavigate: () {
            // Close the drawer first before navigation
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            }
          },
        ),
      ),
    );
  }
}