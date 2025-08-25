import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../services/profile_service.dart';

class ProfileImageWidget extends StatefulWidget {
  final double radius;
  final String? imagePath;
  final String fallbackInitials;
  final double? fontSize;
  final Color? backgroundColor;
  final Color? textColor;
  final bool showBorder;
  final Color? borderColor;
  final double? borderWidth;
  final bool enableAutoUpdate;
  final VoidCallback? onTap;
  final Widget? overlay;

  const ProfileImageWidget({
    super.key,
    required this.radius,
    this.imagePath,
    required this.fallbackInitials,
    this.fontSize,
    this.backgroundColor,
    this.textColor,
    this.showBorder = false,
    this.borderColor,
    this.borderWidth,
    this.enableAutoUpdate = true,
    this.onTap,
    this.overlay,
  });

  @override
  State<ProfileImageWidget> createState() => _ProfileImageWidgetState();
}

class _ProfileImageWidgetState extends State<ProfileImageWidget>
    with ProfileImageListenerMixin {
  @override
  void initState() {
    super.initState();
    initProfileImageListener(() {
      // Trigger rebuild when profile image changes
      if (mounted) {
        setState(() {});
      }
    });

    // Enable auto-update jika diminta
    if (widget.enableAutoUpdate) {
      ProfileImageManager().enableAutoRefresh();
    }
  }

  @override
  void dispose() {
    disposeProfileImageListener();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Gunakan imagePath dari widget atau dari mixin
    final imagePath = widget.imagePath ?? currentProfileImage;
    final profileImageUrl = ProfileImageManager().getProfileImageUrl(imagePath);
    
    debugPrint('ProfileImageWidget: Building with imagePath: $imagePath');
    debugPrint('ProfileImageWidget: Constructed URL: $profileImageUrl');

    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        decoration: widget.showBorder
            ? BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: widget.borderColor ?? Colors.white,
                  width: widget.borderWidth ?? 2.0,
                ),
              )
            : null,
        child: CircleAvatar(
          radius: widget.radius,
          backgroundColor: widget.backgroundColor ?? const Color(0xFFD23F8D),
          child: _buildProfileContent(profileImageUrl),
        ),
      ),
    );
  }

  Widget _buildProfileContent(String? imageUrl) {
    if (imageUrl != null && imageUrl.isNotEmpty) {
      return ClipOval(
        child: Stack(
          children: [
            CachedNetworkImage(
              imageUrl: imageUrl,
              width: widget.radius * 2,
              height: widget.radius * 2,
              fit: BoxFit.cover,
              placeholder: (context, url) => _buildLoadingPlaceholder(),
              errorWidget: (context, url, error) => _buildFallbackContent(),
            ),
            if (widget.overlay != null) Positioned.fill(child: widget.overlay!),
          ],
        ),
      );
    } else {
      return _buildFallbackContent();
    }
  }

  Widget _buildLoadingPlaceholder() {
    return Container(
      width: widget.radius * 2,
      height: widget.radius * 2,
      color: widget.backgroundColor ?? const Color(0xFFD23F8D),
      child: Center(
        child: SizedBox(
          width: widget.radius * 0.6,
          height: widget.radius * 0.6,
          child: CircularProgressIndicator(
            color: widget.textColor ?? Colors.white,
            strokeWidth: 2,
          ),
        ),
      ),
    );
  }

  Widget _buildFallbackContent() {
    return Center(
      child: Text(
        widget.fallbackInitials,
        style: TextStyle(
          color: widget.textColor ?? Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: widget.fontSize ?? (widget.radius * 0.6),
        ),
      ),
    );
  }
}

class ProfileImageBuilder {
  static Widget sidebar({
    double radius = 18,
    String? imagePath,
    String fallbackInitials = 'U',
    Color? backgroundColor,
    bool showBorder = true,
  }) {
    return ProfileImageWidget(
      radius: radius,
      imagePath: imagePath,
      fallbackInitials: fallbackInitials,
      backgroundColor: backgroundColor,
      showBorder: showBorder,
      borderColor: Colors.white,
      borderWidth: 2,
      enableAutoUpdate: true,
    );
  }

  static Widget topNavBar({
    double radius = 20,
    String? imagePath,
    String fallbackInitials = 'U',
    Color? backgroundColor,
    bool showBorder = false,
  }) {
    return ProfileImageWidget(
      radius: radius,
      imagePath: imagePath,
      fallbackInitials: fallbackInitials,
      backgroundColor: backgroundColor,
      showBorder: showBorder,
      enableAutoUpdate: true,
    );
  }

  static Widget accountSettings({
    double radius = 50,
    String? imagePath,
    String fallbackInitials = 'U',
    Color? backgroundColor,
    bool showBorder = true,
    VoidCallback? onTap,
  }) {
    return ProfileImageWidget(
      radius: radius,
      imagePath: imagePath,
      fallbackInitials: fallbackInitials,
      backgroundColor: backgroundColor,
      showBorder: showBorder,
      borderColor: Colors.white,
      borderWidth: 3,
      enableAutoUpdate: true,
      onTap: onTap,
      overlay: onTap != null ? _buildEditOverlay() : null,
    );
  }

  static Widget _buildEditOverlay() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        shape: BoxShape.circle,
      ),
      child: const Icon(Icons.camera_alt, color: Colors.white, size: 24),
    );
  }

  static Widget custom({
    required double radius,
    String? imagePath,
    required String fallbackInitials,
    double? fontSize,
    Color? backgroundColor,
    Color? textColor,
    bool showBorder = false,
    Color? borderColor,
    double? borderWidth,
    bool enableAutoUpdate = true,
    VoidCallback? onTap,
    Widget? overlay,
  }) {
    return ProfileImageWidget(
      radius: radius,
      imagePath: imagePath,
      fallbackInitials: fallbackInitials,
      fontSize: fontSize,
      backgroundColor: backgroundColor,
      textColor: textColor,
      showBorder: showBorder,
      borderColor: borderColor,
      borderWidth: borderWidth,
      enableAutoUpdate: enableAutoUpdate,
      onTap: onTap,
      overlay: overlay,
    );
  }
}
