import 'package:flutter/material.dart';

class TopNavBar extends StatelessWidget {
  final bool isMobile;
  final GlobalKey<ScaffoldState> scaffoldKey;
  final bool showMenuButton;
  final TextEditingController? searchController;
  final String? searchHint;
  final VoidCallback? onNotificationTap;
  final VoidCallback? onMessageTap;
  final String? userName;
  final String? userInitials;

  const TopNavBar({
    super.key,
    required this.isMobile,
    required this.scaffoldKey,
    this.showMenuButton = false,
    this.searchController,
    this.searchHint,
    this.onNotificationTap,
    this.onMessageTap,
    this.userName,
    this.userInitials,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: isMobile ? 72 : 64,
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 20 : 24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: const Color(0x0D000000),
            blurRadius: isMobile ? 8 : 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Enhanced hamburger menu for mobile
          if (isMobile && showMenuButton)
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFD23F8D).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: IconButton(
                icon: const Icon(Icons.menu_rounded, color: Color(0xFFD23F8D)),
                onPressed: () {
                  scaffoldKey.currentState?.openDrawer();
                },
              ),
            ),

          if (showMenuButton) const SizedBox(width: 16),

          // Enhanced Search Bar
          Expanded(
            child: Container(
              height: isMobile ? 48 : 40,
              decoration: BoxDecoration(
                color: isMobile ? const Color(0xFFF8FAFC) : Colors.white,
                borderRadius: BorderRadius.circular(isMobile ? 16 : 20),
                border: Border.all(
                  color: isMobile
                      ? const Color(0xFFE2E8F0)
                      : const Color(0xFFE0E0E0),
                ),
                boxShadow: isMobile
                    ? [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.02),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: TextField(
                controller: searchController,
                decoration: InputDecoration(
                  hintText: searchHint ??
                      (isMobile
                          ? 'Search anything...'
                          : 'Search transactions'),
                  hintStyle: TextStyle(
                    color: Colors.grey[400],
                    fontSize: isMobile ? 16 : 14,
                  ),
                  prefixIcon: Container(
                    padding: const EdgeInsets.all(12),
                    child: Icon(
                      Icons.search_rounded,
                      color: isMobile
                          ? const Color(0xFFD23F8D)
                          : Colors.grey[400],
                      size: isMobile ? 22 : 20,
                    ),
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    vertical: isMobile ? 14 : 10,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),

          // Enhanced Notification Icon
          Container(
            decoration: BoxDecoration(
              color: isMobile ? const Color(0xFFF8FAFC) : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Stack(
              children: [
                IconButton(
                  icon: Icon(
                    Icons.notifications_outlined,
                    size: isMobile ? 26 : 24,
                    color: isMobile ? const Color(0xFF64748B) : null,
                  ),
                  onPressed: onNotificationTap ?? () {},
                ),
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    width: isMobile ? 18 : 16,
                    height: isMobile ? 18 : 16,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFF6B6B), Color(0xFFEE5A24)],
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFF6B6B).withOpacity(0.3),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        '1',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isMobile ? 11 : 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Enhanced Message Icon - Hide on very small screens
          if (!isMobile || MediaQuery.of(context).size.width > 360)
            Container(
              decoration: BoxDecoration(
                color: isMobile ? const Color(0xFFF8FAFC) : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Stack(
                children: [
                  IconButton(
                    icon: Icon(
                      Icons.email_outlined,
                      size: isMobile ? 26 : 24,
                      color: isMobile ? const Color(0xFF64748B) : null,
                    ),
                    onPressed: onMessageTap ?? () {},
                  ),
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      width: isMobile ? 18 : 16,
                      height: isMobile ? 18 : 16,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF10AC84), Color(0xFF1DD1A1)],
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF10AC84).withOpacity(0.3),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          '1',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: isMobile ? 11 : 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

          if (isMobile) const SizedBox(width: 8),

          // Enhanced User Profile
          if (isMobile)
            Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFD23F8D), Color(0xFFE91E63)],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: CircleAvatar(
                radius: 20,
                backgroundColor: Colors.white,
                child: CircleAvatar(
                  radius: 18,
                  backgroundColor: const Color(0xFFD23F8D),
                  child: Text(
                    userInitials ?? 'ND',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            )
          else
            Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: const Color(0xFFD23F8D),
                  child: Text(
                    userInitials ?? 'ND',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  userName ?? 'ndap',
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
