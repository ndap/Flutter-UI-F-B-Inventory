import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../services/profile_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../services/user_service.dart';
import 'profile_widget.dart';

class TopNavBar extends StatefulWidget {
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

class _TopNavBarState extends State<TopNavBar> 
    with ProfileImageListenerMixin, UserDataListenerMixin {
  String? _globalUserName;
  String? _globalUserInitials;
  String? _globalProfilePictureUrl;
  dynamic _globalUserPosition; // Bisa String atau Map
  Map<String, dynamic>? _savedUserData; // Data yang sudah tersimpan

  // Helper method untuk mendeteksi ukuran layar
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
      }
    });
    initUserDataListener(_onUserDataChanged);
    _loadGlobalUserData();
  }

  // Callback ketika user data berubah
  void _onUserDataChanged() {
    if (mounted && currentUserData != null) {
      setState(() {
        _refreshUserDataFromListener();
        _ensureUserDataConsistency();
      });
    }
  }

  // Refresh user data dari listener
  void _refreshUserDataFromListener() {
    if (currentUserData != null) {
      // Update saved user data dengan data terbaru dari listener
      _savedUserData = currentUserData;
      
      // Update global user data
      _globalUserName = currentUserData!['full_name'] ?? currentUserData!['name'];
      _globalUserInitials = _getInitials(_globalUserName ?? '');
      _globalUserPosition = currentUserData!['position'];
      
      debugPrint('TopNavBar: User data refreshed from listener - Name: $_globalUserName');
    }
  }

  // Memastikan konsistensi data
  void _ensureUserDataConsistency() {
    if (currentUserData != null && _savedUserData != null) {
      // Check jika ada perbedaan dalam field kunci
      final currentName = currentUserData!['full_name']?.toString();
      final savedName = _savedUserData!['full_name']?.toString();
      
      if (currentName != savedName) {
        debugPrint('TopNavBar: User name inconsistency detected - Current: $currentName, Saved: $savedName');
        // Update saved data agar konsisten
        _savedUserData = currentUserData;
        _globalUserName = currentName;
        _globalUserInitials = _getInitials(currentName ?? '');
      }
    }
  }

  Future<void> _loadGlobalUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userString = prefs.getString('user');
      if (userString != null) {
        final userData = json.decode(userString);
        final newPhotoProfile = userData['photo_profile'];
        
        setState(() {
          _globalUserName = userData['full_name'] ?? userData['name'];
          _globalUserInitials = _getInitials(_globalUserName ?? '');
          _globalProfilePictureUrl = newPhotoProfile;
          _globalUserPosition = userData['position'];
          _savedUserData = userData; // Simpan data global ke _savedUserData

          // Update profile image from mixin only if different
          if (newPhotoProfile != currentProfileImage) {
            if (newPhotoProfile != null && newPhotoProfile.toString().isNotEmpty) {
              currentProfileImage = newPhotoProfile;
              debugPrint('TopNavBar: Updated currentProfileImage to: $newPhotoProfile');
            } else {
              currentProfileImage = null;
              debugPrint('TopNavBar: Cleared currentProfileImage');
            }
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
    disposeUserDataListener();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Responsive padding based on screen size
    final horizontalPadding = isTablet ? 20.0 : 24.0;
    final verticalPadding = isTablet ? 8.0 : 10.0;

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
                size: isTablet ? 24 : 26,
              ),
            ),
            SizedBox(width: isTablet ? 8 : 12),
          ],

          // Search bar - Show on all screen sizes, positioned on the left
          Expanded(
            child: Container(
              height: isTablet ? 42 : 44,
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(isTablet ? 21 : 22),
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
                    fontSize: isTablet ? 14 : 15,
                  ),
                  prefixIcon: Icon(
                    Icons.search,
                    color: Colors.grey[600],
                    size: isTablet ? 20 : 22,
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: isTablet ? 18 : 20,
                    vertical: isTablet ? 14 : 16,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: isTablet ? 16 : 24),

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
                      size: isTablet ? 24 : 26,
                    ),
                  ),
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      constraints: BoxConstraints(
                        minWidth: isTablet ? 12 : 14,
                        minHeight: isTablet ? 12 : 14,
                      ),
                      child: Text(
                        '3',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isTablet ? 8 : 9,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(width: isTablet ? 8 : 10),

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
                      size: isTablet ? 24 : 26,
                    ),
                  ),
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: Colors.blue,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      constraints: BoxConstraints(
                        minWidth: isTablet ? 12 : 14,
                        minHeight: isTablet ? 12 : 14,
                      ),
                      child: Text(
                        '5',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isTablet ? 8 : 9,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(width: isTablet ? 8 : 10),

              // Profile Image menggunakan ProfileImageWidget yang baru
              ProfileImageBuilder.topNavBar(
                radius: isTablet ? 22 : 24,
                imagePath: currentProfileImage,
                fallbackInitials: _getRealUserInitials(),
                backgroundColor: const Color(0xFFD23F8D),
              ),

              SizedBox(width: isTablet ? 12 : 14),

              // User info (tablet and desktop only)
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
          ),
        ],
      ),
    );
  }

  // Method untuk mendapatkan nama user yang konsisten - Hanya data yang sudah tersimpan
  String _getRealUserName() {
    // Prioritas pertama: gunakan data yang sudah tersimpan dari listener
    if (currentUserData != null) {
      final name = currentUserData!['full_name']?.toString();
      if (name != null && name.isNotEmpty) return name;
    }

    // Prioritas kedua: gunakan data global yang sudah tersimpan
    if (_savedUserData != null) {
      final name = _savedUserData!['full_name']?.toString();
      if (name != null && name.isNotEmpty) return name;
    }

    // Prioritas ketiga: gunakan data global dari SharedPreferences
    if (_globalUserName != null && _globalUserName!.isNotEmpty) {
      return _globalUserName!;
    }

    // Fallback terakhir
    return 'Guest User';
  }

  // Method untuk mendapatkan posisi user yang konsisten - Hanya data yang sudah tersimpan
  String _getRealUserPosition() {
    // Prioritas pertama: gunakan data yang sudah tersimpan dari listener
    if (currentUserData != null) {
      final positionResult = _extractPositionFromData(currentUserData!);
      if (positionResult != null) return positionResult;
    }

    // Prioritas kedua: gunakan data global yang sudah tersimpan
    if (_savedUserData != null) {
      final positionResult = _extractPositionFromData(_savedUserData!);
      if (positionResult != null) return positionResult;
    }

    // Prioritas ketiga: gunakan data global yang sudah di-load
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
