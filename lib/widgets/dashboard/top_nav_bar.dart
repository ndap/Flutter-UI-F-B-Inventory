import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class TopNavBar extends StatefulWidget {
  final bool isMobile;
  final GlobalKey<ScaffoldState> scaffoldKey;
  final bool showMenuButton;
  final TextEditingController? searchController;
  final String? searchHint;
  final VoidCallback? onNotificationTap;
  final VoidCallback? onMessageTap;
  final String? userName;
  final String? userInitials;
  final String? profilePictureUrl;
  final Map<String, dynamic>? userData;

  const TopNavBar({
    super.key,
    required this.isMobile,
    required this.scaffoldKey,
    required this.showMenuButton,
    this.searchController,
    this.searchHint,
    this.onNotificationTap,
    this.onMessageTap,
    this.userName,
    this.userInitials,
    this.profilePictureUrl,
    this.userData,
  });

  @override
  State<TopNavBar> createState() => _TopNavBarState();
}

class _TopNavBarState extends State<TopNavBar> {
  String? _globalUserName;
  String? _globalUserInitials;
  String? _globalProfilePictureUrl;

  @override
  void initState() {
    super.initState();
    _loadUserDataFromPrefs();
  }

  Future<void> _loadUserDataFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userDataString = prefs.getString('user');

      if (userDataString != null) {
        final userData = jsonDecode(userDataString);
        setState(() {
          // Extract user name from different possible structures
          if (userData['full_name'] != null) {
            final name = userData['full_name'];
            if (name is String && name.isNotEmpty) {
              _globalUserName = name;
            }
          } else if (userData['name'] != null) {
            final name = userData['name'];
            if (name is String && name.isNotEmpty) {
              _globalUserName = name;
            }
          }

          // Generate initials
          if (_globalUserName != null && _globalUserName!.isNotEmpty) {
            _globalUserInitials = _generateInitials(_globalUserName!);
          }

          // Extract profile picture URL
          if (userData['photo_profile'] != null) {
            final photoProfile = userData['photo_profile'];
            if (photoProfile is String && photoProfile.isNotEmpty) {
              _globalProfilePictureUrl = photoProfile;
            }
          } else if (userData['profile_picture'] != null) {
            final profilePicture = userData['profile_picture'];
            if (profilePicture is String && profilePicture.isNotEmpty) {
              _globalProfilePictureUrl = profilePicture;
            }
          }
        });
      }
    } catch (e) {
      print('Error loading user data from SharedPreferences: $e');
    }
  }

  String _generateInitials(String name) {
    final nameParts = name.trim().split(' ');
    String initials = '';

    if (nameParts.isNotEmpty) {
      initials += nameParts[0][0];
      if (nameParts.length > 1) {
        initials += nameParts[nameParts.length - 1][0];
      }
    }

    return initials.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: widget.isMobile ? 72 : 64,
      padding: EdgeInsets.symmetric(horizontal: widget.isMobile ? 20 : 24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: const Color(0x0D000000),
            blurRadius: widget.isMobile ? 8 : 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Enhanced hamburger menu for mobile
          if (widget.isMobile && widget.showMenuButton)
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFD23F8D).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: IconButton(
                icon: const Icon(Icons.menu_rounded, color: Color(0xFFD23F8D)),
                onPressed: () {
                  widget.scaffoldKey.currentState?.openDrawer();
                },
              ),
            ),

          if (widget.showMenuButton) const SizedBox(width: 16),

          // Enhanced Search Bar
          Expanded(
            child: Container(
              height: widget.isMobile ? 48 : 40,
              decoration: BoxDecoration(
                color: widget.isMobile ? const Color(0xFFF8FAFC) : Colors.white,
                borderRadius: BorderRadius.circular(widget.isMobile ? 16 : 20),
                border: Border.all(
                  color: widget.isMobile
                      ? const Color(0xFFE2E8F0)
                      : const Color(0xFFE0E0E0),
                ),
                boxShadow: widget.isMobile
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
                controller: widget.searchController,
                decoration: InputDecoration(
                  hintText:
                      widget.searchHint ??
                      (widget.isMobile
                          ? 'Search anything...'
                          : 'Search transactions'),
                  hintStyle: TextStyle(
                    color: Colors.grey[400],
                    fontSize: widget.isMobile ? 16 : 14,
                  ),
                  prefixIcon: Container(
                    padding: const EdgeInsets.all(12),
                    child: Icon(
                      Icons.search_rounded,
                      color: widget.isMobile
                          ? const Color(0xFFD23F8D)
                          : Colors.grey[400],
                      size: widget.isMobile ? 22 : 20,
                    ),
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    vertical: widget.isMobile ? 14 : 10,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),

          // Enhanced Notification Icon
          Container(
            decoration: BoxDecoration(
              color: widget.isMobile
                  ? const Color(0xFFF8FAFC)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Stack(
              children: [
                IconButton(
                  icon: Icon(
                    Icons.notifications_outlined,
                    size: widget.isMobile ? 26 : 24,
                    color: widget.isMobile ? const Color(0xFF64748B) : null,
                  ),
                  onPressed: widget.onNotificationTap ?? () {},
                ),
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    width: widget.isMobile ? 18 : 16,
                    height: widget.isMobile ? 18 : 16,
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
                          fontSize: widget.isMobile ? 11 : 10,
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
          if (!widget.isMobile || MediaQuery.of(context).size.width > 360)
            Container(
              decoration: BoxDecoration(
                color: widget.isMobile
                    ? const Color(0xFFF8FAFC)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Stack(
                children: [
                  IconButton(
                    icon: Icon(
                      Icons.email_outlined,
                      size: widget.isMobile ? 26 : 24,
                      color: widget.isMobile ? const Color(0xFF64748B) : null,
                    ),
                    onPressed: widget.onMessageTap ?? () {},
                  ),
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      width: widget.isMobile ? 18 : 16,
                      height: widget.isMobile ? 18 : 16,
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
                            fontSize: widget.isMobile ? 11 : 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

          if (widget.isMobile) const SizedBox(width: 8),

          // Enhanced User Profile
          if (widget.isMobile)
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
                child: _buildProfileAvatar(18, 16),
              ),
            )
          else
            // Desktop User Profile
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildProfileAvatar(16, 12),
                  const SizedBox(width: 12),
                  Text(
                    _getRealUserName(),
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: Color(0xFF334155),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.keyboard_arrow_down,
                    size: 18,
                    color: Color(0xFF64748B),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildProfileAvatar(double radius, double fontSize) {
    // Cek apakah ada foto profil dari userData parameter
    String? profilePicUrl;
    if (widget.userData != null) {
      if (widget.userData!['photo_profile'] != null) {
        final photoProfile = widget.userData!['photo_profile'];
        if (photoProfile is String && photoProfile.isNotEmpty) {
          profilePicUrl = photoProfile;
        }
      } else if (widget.userData!['profile_picture'] != null) {
        final profilePicture = widget.userData!['profile_picture'];
        if (profilePicture is String && profilePicture.isNotEmpty) {
          profilePicUrl = profilePicture;
        }
      }
    }

    // Jika tidak ada userData parameter, gunakan profilePictureUrl parameter
    profilePicUrl ??= widget.profilePictureUrl;

    // Jika masih tidak ada, gunakan data global dari SharedPreferences
    profilePicUrl ??= _globalProfilePictureUrl;

    if (profilePicUrl != null && profilePicUrl.isNotEmpty) {
      return CircleAvatar(
        radius: radius,
        backgroundImage: CachedNetworkImageProvider(profilePicUrl),
        backgroundColor: const Color(0xFFD23F8D),
        onBackgroundImageError: (exception, stackTrace) {
          // Fallback ke initials jika gambar gagal dimuat
        },
        child: Container(), // Kosong karena menggunakan backgroundImage
      );
    } else {
      // Fallback ke initials jika tidak ada foto profil
      return CircleAvatar(
        radius: radius,
        backgroundColor: const Color(0xFFD23F8D),
        child: Text(
          _getRealUserInitials(),
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: fontSize,
          ),
        ),
      );
    }
  }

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
    return 'User';
  }

  String _getRealUserInitials() {
    final name = _getRealUserName();
    if (name == 'User') {
      // Gunakan parameter userInitials atau global initials sebagai fallback
      return widget.userInitials ?? _globalUserInitials ?? 'U';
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
        : (widget.userInitials ?? _globalUserInitials ?? 'U');
  }
}
