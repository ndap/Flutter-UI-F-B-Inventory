import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../services/profile_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../services/user_service.dart';
import 'profile_widget.dart';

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
  dynamic _globalUserPosition; // Bisa String atau Map

  // Helper method untuk mendeteksi ukuran layar
  bool get isMobile => MediaQuery.of(context).size.width < 768;
  bool get isTablet =>
      MediaQuery.of(context).size.width >= 768 &&
      MediaQuery.of(context).size.width < 1024;
  bool get isDesktop => MediaQuery.of(context).size.width >= 1024;

  @override
  void initState() {
    super.initState();
    initProfileImageListener(() {
      // Trigger rebuild when profile image changes
      if (mounted) {
        debugPrint('TopNavBar: Profile image changed, triggering rebuild');
        setState(() {});
        // Also reload global user data to ensure consistency
        _loadGlobalUserData();
      }
    });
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
          _globalUserPosition = userData['position'];
          
          // Update profile image from mixin
          if (userData['photo_profile'] != null && userData['photo_profile'].toString().isNotEmpty) {
            currentProfileImage = userData['photo_profile'];
            debugPrint('TopNavBar: Updated currentProfileImage to: ${userData['photo_profile']}');
          } else {
            currentProfileImage = null;
            debugPrint('TopNavBar: Cleared currentProfileImage');
          }
        });
        debugPrint('TopNavBar: Global user data loaded successfully');
      }
    } catch (e) {
      debugPrint('Error loading global user data: $e');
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
  void dispose() {
    disposeProfileImageListener();
    super.dispose();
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
    // Jika tidak ada userData atau data global, langsung return Guest
    if (widget.userData == null && _globalUserName == null) {
      return 'Guest';
    }

    // Prioritas pertama: gunakan userData parameter
    if (widget.userData != null) {
      final positionResult = _extractPositionFromData(widget.userData!);
      if (positionResult != null) return positionResult;
      
      // Cek dari nested data jika ada
      if (widget.userData!['data'] != null) {
        final nestedPositionResult = _extractPositionFromData(widget.userData!['data']);
        if (nestedPositionResult != null) return nestedPositionResult;
      }
    }

    // Prioritas kedua: gunakan data global yang sudah di-load
    if (_globalUserName != null && _globalUserName!.isNotEmpty) {
      try {
        return _getPositionFromGlobalData();
      } catch (e) {
        debugPrint('Error getting position from global data: $e');
      }
    }

    // Fallback terakhir
    return 'Guest';
  }

  // Helper method untuk extract position dari data object
  String? _extractPositionFromData(Map<String, dynamic> data) {
    if (data['position'] != null) {
      if (data['position'] is Map) {
        // Position adalah object dengan field position_name
        final positionObj = data['position'] as Map<String, dynamic>;
        if (positionObj['position_name'] != null) {
          return positionObj['position_name'] as String;
        }
      } else if (data['position'] is String) {
        // Position adalah string langsung
        final position = data['position'] as String;
        if (position.isNotEmpty) return position;
      }
    }
    return null;
  }

  // Helper method untuk mendapatkan posisi dari data global
  String _getPositionFromGlobalData() {
    // Gunakan posisi yang sudah di-load dari SharedPreferences
    if (_globalUserPosition != null) {
      if (_globalUserPosition is Map) {
        final positionObj = _globalUserPosition as Map<String, dynamic>;
        if (positionObj['position_name'] != null) {
          return positionObj['position_name'] as String;
        }
      } else if (_globalUserPosition is String) {
        final positionStr = _globalUserPosition as String;
        if (positionStr.isNotEmpty) {
          return positionStr;
        }
      }
    }
    // Jika ada user tapi tidak ada posisi, return default user position
    return 'User';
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
