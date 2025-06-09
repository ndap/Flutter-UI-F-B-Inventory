import 'package:flutter/material.dart';

class TopNavBar extends StatelessWidget {
  final bool isMobile;
  final GlobalKey<ScaffoldState> scaffoldKey;
  final bool showMenuButton;

  const TopNavBar({
    super.key,
    required this.isMobile,
    required this.scaffoldKey,
    this.showMenuButton = false, // Default to false
  });

  Widget _buildNotificationIcon(IconData icon, String count) {
    return Stack(
      children: [
        IconButton(
          icon: Icon(icon, color: Colors.grey[700]),
          onPressed: () {},
        ),
        if (count.isNotEmpty)
          Positioned(
            right: 8,
            top: 8,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Color(0xFFE91E63),
                shape: BoxShape.circle,
              ),
              constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
              child: Text(
                count,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    // Wrap the container with SafeArea only for mobile
    Widget navBarContent = Container(
      height: 70,
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Menu button - only show if showMenuButton is true
          if (showMenuButton)
            IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () {
                scaffoldKey.currentState?.openDrawer();
              },
            ),

          // Search Bar
          Expanded(
            child: Container(
              height: 40,
              margin: EdgeInsets.only(left: showMenuButton ? 8 : 0),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(20),
              ),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search...',
                  hintStyle: TextStyle(color: Colors.grey[400]),
                  prefixIcon: Icon(Icons.search, color: Colors.grey[400]),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                ),
              ),
            ),
          ),

          // Notification Icons
          Row(
            children: [
              _buildNotificationIcon(Icons.notifications_outlined, '2'),
              _buildNotificationIcon(Icons.mail_outline, '1'),
              SizedBox(width: isMobile ? 8 : 16),

              // User Profile
              if (!isMobile)
                Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: const Color(0xFFE91E63),
                      child: const Text(
                        'JD',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'John Doe',
                      style: TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              if (isMobile)
                CircleAvatar(
                  radius: 18,
                  backgroundColor: const Color(0xFFE91E63),
                  child: const Text(
                    'JD',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );

    // For mobile, wrap with SafeArea to respect system UI overlays
    if (isMobile) {
      return SafeArea(child: navBarContent);
    } else {
      return navBarContent;
    }
  }
}
