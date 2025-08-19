import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../../services/user_service.dart';
import '../../services/Profile_service.dart';
import '../Profilewidget.dart';

class TopNavBar extends StatefulWidget {
  final bool isMobile;
  final bool isTablet;
  final String? userName;
  final String? userInitials;
  final String? profilePictureUrl;
  final Map<String, dynamic>? userData;
  final GlobalKey<ScaffoldState>? scaffoldKey;
  final bool showMenuButton;
  final TextEditingController? searchController;
  final String? searchHint;

  const TopNavBar({
    super.key,
    required this.isMobile,
    this.isTablet = false,
    this.userName,
    this.userInitials,
    this.profilePictureUrl,
    this.userData,
    this.scaffoldKey,
    this.showMenuButton = false,
    this.searchController,
    this.searchHint,
  });

  @override
  State<TopNavBar> createState() => _TopNavBarState();
}

class _TopNavBarState extends State<TopNavBar> with ProfileImageListenerMixin {
  String? _globalUserName;
  String? _globalUserInitials;
  String? _globalProfilePictureUrl;

  // Helper method untuk mendeteksi ukuran layar
  bool get isMobile => MediaQuery.of(context).size.width < 768;
  bool get isTablet =>
      MediaQuery.of(context).size.width >= 768 &&
      MediaQuery.of(context).size.width < 1024;
  bool get isDesktop => MediaQuery.of(context).size.width >= 1024;

  @override
  void initState() {
    super.initState();
    _loadGlobalUserData();
  }

  Future<void> _loadGlobalUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userString = prefs.getString('user');
      if (userString != null) {
        final userData = json.decode(userString);
        setState(() {
          _globalUserName = userData['full_name'] ?? userData['name'];
          _globalUserInitials = _getInitials(_globalUserName ?? '');
          _globalProfilePictureUrl = userData['photo_profile'];
        });
      }
    } catch (e) {
      print('Error loading global user data: $e');
    }
  }

  String _getInitials(String name) {
    if (name.isEmpty) return 'U';
    final nameParts = name
        .trim()
        .split(' ')
        .where((p) => p.isNotEmpty)
        .toList();
    String initials = '';
    if (nameParts.isNotEmpty) {
      initials += nameParts[0][0];
      if (nameParts.length > 1) {
        initials += nameParts[nameParts.length - 1][0];
      }
    }
    return initials.isNotEmpty ? initials.toUpperCase() : 'U';
  }

  @override
  Widget build(BuildContext context) {
    // Responsive padding based on screen size
    final horizontalPadding = isMobile ? 16.0 : (isTablet ? 20.0 : 24.0);
    final verticalPadding = isMobile ? 12.0 : (isTablet ? 8.0 : 10.0);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: verticalPadding,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.15),
            spreadRadius: 0,
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          // Left side - Menu button and Search bar
          if (widget.showMenuButton && widget.scaffoldKey != null) ...[
            IconButton(
              onPressed: () {
                widget.scaffoldKey!.currentState?.openDrawer();
              },
              icon: Icon(
                Icons.menu,
                color: Colors.grey,
                size: isMobile ? 24 : 26,
              ),
            ),
            SizedBox(width: isMobile ? 8 : 12),
          ],

          // Search bar - Show on all screen sizes, positioned on the left
          Expanded(
            child: Container(
              height: isMobile ? 44 : 42,
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(isMobile ? 22 : 21),
                border: Border.all(color: Colors.grey[200]!, width: 1),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    spreadRadius: 0,
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                controller: widget.searchController,
                decoration: InputDecoration(
                  hintText: widget.searchHint ?? 'Search...',
                  hintStyle: TextStyle(
                    color: Colors.grey[500],
                    fontSize: isMobile ? 14 : 15,
                  ),
                  prefixIcon: Icon(
                    Icons.search,
                    color: Colors.grey[600],
                    size: isMobile ? 20 : 22,
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 18 : 20,
                    vertical: isMobile ? 14 : 16,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: isMobile ? 16 : 24),

          // Right side - User profile, notifications, and email
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Notifications with badge
              Stack(
                children: [
                  IconButton(
                    onPressed: () {
                      // TODO: Implement notifications
                    },
                    icon: Icon(
                      Icons.notifications_outlined,
                      color: Colors.grey[600],
                      size: isMobile ? 24 : 26,
                    ),
                  ),
                  Positioned(
                    right: isMobile ? 8 : 8,
                    top: isMobile ? 8 : 8,
                    child: Container(
                      padding: EdgeInsets.all(isMobile ? 2 : 2),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(isMobile ? 6 : 6),
                      ),
                      constraints: BoxConstraints(
                        minWidth: isMobile ? 12 : 14,
                        minHeight: isMobile ? 12 : 14,
                      ),
                      child: Text(
                        '3',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isMobile ? 8 : 9,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(width: isMobile ? 8 : 10),

              // Email with badge
              Stack(
                children: [
                  IconButton(
                    onPressed: () {
                      // TODO: Implement email
                    },
                    icon: Icon(
                      Icons.email_outlined,
                      color: Colors.grey[600],
                      size: isMobile ? 24 : 26,
                    ),
                  ),
                  Positioned(
                    right: isMobile ? 8 : 8,
                    top: isMobile ? 8 : 8,
                    child: Container(
                      padding: EdgeInsets.all(isMobile ? 2 : 2),
                      decoration: BoxDecoration(
                        color: Colors.blue,
                        borderRadius: BorderRadius.circular(isMobile ? 6 : 6),
                      ),
                      constraints: BoxConstraints(
                        minWidth: isMobile ? 12 : 14,
                        minHeight: isMobile ? 12 : 14,
                      ),
                      child: Text(
                        '5',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isMobile ? 8 : 9,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(width: isMobile ? 8 : 10),

              // Profile Image menggunakan ProfileImageWidget yang baru
              ProfileImageBuilder.topNavBar(
                radius: isMobile ? 20 : (isTablet ? 22 : 24),
                imagePath: currentProfileImage,
                fallbackInitials: _getRealUserInitials(),
                backgroundColor: const Color(0xFFD23F8D),
              ),

              SizedBox(width: isMobile ? 12 : 14),

              // User info (tablet and desktop only)
              if (!isMobile) ...[
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _getRealUserName(),
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: isTablet ? 13 : 14,
                        color: Colors.black87,
                      ),
                    ),
                    Text(
                      _getRealUserPosition(),
                      style: TextStyle(
                        fontSize: isTablet ? 11 : 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
                SizedBox(width: isTablet ? 16 : 20),
              ],
            ],
          ),
        ],
      ),
    );
  }

  // Method untuk mendapatkan nama user yang konsisten
  String _getRealUserName() {
    // Prioritas pertama: gunakan parameter userName yang dikirim langsung
    if (widget.userName != null &&
        widget.userName!.isNotEmpty &&
        widget.userName != 'User') {
      return widget.userName!;
    }

    // Prioritas kedua: gunakan userData parameter
    if (widget.userData != null) {
      // Cek struktur data user dari userData
      if (widget.userData!['full_name'] != null) {
        final name = widget.userData!['full_name'];
        if (name is String && name.isNotEmpty) return name;
      }
      // Fallback ke field name langsung
      if (widget.userData!['name'] != null) {
        final name = widget.userData!['name'];
        if (name is String && name.isNotEmpty) return name;
      }
    }

    // Prioritas ketiga: gunakan data global dari SharedPreferences
    if (_globalUserName != null && _globalUserName!.isNotEmpty) {
      return _globalUserName!;
    }

    // Fallback terakhir
    return 'Guest User';
  }

  // Method untuk mendapatkan posisi user yang konsisten
  String _getRealUserPosition() {
    // Prioritas pertama: gunakan userData parameter
    if (widget.userData != null) {
      if (widget.userData!['position'] != null) {
        final position = widget.userData!['position'];
        if (position is String && position.isNotEmpty) return position;
      }
      // Cek dari nested data jika ada
      if (widget.userData!['data'] != null &&
          widget.userData!['data']['position'] != null) {
        final position = widget.userData!['data']['position'];
        if (position is String && position.isNotEmpty) return position;
      }
    }

    // Prioritas kedua: gunakan data global dari SharedPreferences
    try {
      final prefs = SharedPreferences.getInstance();
      prefs.then((prefs) {
        final userString = prefs.getString('user');
        if (userString != null) {
          final userData = json.decode(userString);
          if (userData['position'] != null) {
            return userData['position'];
          }
        }
      });
    } catch (e) {
      print('Error getting position from SharedPreferences: $e');
    }

    // Fallback terakhir
    return 'Guest';
  }

  // Method untuk mendapatkan inisial user yang konsisten
  String _getRealUserInitials() {
    final name = _getRealUserName();
    if (name == 'Guest User') {
      // Gunakan parameter userInitials atau global initials sebagai fallback
      return widget.userInitials ?? _globalUserInitials ?? 'G';
    }

    final nameParts = name
        .trim()
        .split(' ')
        .where((p) => p.isNotEmpty)
        .toList();
    String initials = '';

    if (nameParts.isNotEmpty) {
      initials += nameParts[0][0];
      if (nameParts.length > 1) {
        initials += nameParts[nameParts.length - 1][0];
      }
    }

    return initials.isNotEmpty
        ? initials.toUpperCase()
        : (widget.userInitials ?? _globalUserInitials ?? 'G');
  }
}
