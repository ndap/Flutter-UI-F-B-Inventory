import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import '../api.dart';

/// Simple profile image manager to replace the deleted Profile_service.dart
class ProfileImageManager {
  static ProfileImageManager? _instance;
  final List<Function(String?)> _listeners = [];

  ProfileImageManager._internal();

  factory ProfileImageManager() {
    _instance ??= ProfileImageManager._internal();
    return _instance!;
  }

  /// Add a listener for profile image changes
  void addListener(Function(String?) listener) {
    _listeners.add(listener);
  }

  /// Remove a listener
  void removeListener(Function(String?) listener) {
    _listeners.remove(listener);
  }

  /// Notify all listeners of profile image changes
  void _notifyListeners(String? imagePath) {
    debugPrint('ProfileImageManager: Notifying ${_listeners.length} listeners with image: $imagePath');
    for (final listener in _listeners) {
      try {
        listener(imagePath);
      } catch (e) {
        debugPrint('ProfileImageManager: Error in listener: $e');
      }
    }
  }

  /// Get profile image URL from path
  String? getProfileImageUrl(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) {
      return null;
    }

    // If it's already a full URL, return as is
    if (imagePath.startsWith('http://') || imagePath.startsWith('https://')) {
      return imagePath;
    }

    // Delegate to Api helper to ensure consistent base URL handling
    return Api.getProfileImageUrl(imagePath);
  }

  /// Enable auto refresh (placeholder implementation)
  void enableAutoRefresh() {
    // Placeholder for auto refresh functionality
    debugPrint('Profile image auto refresh enabled');
  }

  /// Get current profile image from storage
  Future<String?> getCurrentProfileImage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString('user');
      if (userJson != null) {
        final userData = jsonDecode(userJson);
        // Use the correct field name 'photo_profile' instead of 'profile_image'
        final photoProfile = userData['photo_profile'] as String?;
        debugPrint('ProfileImageManager: Current profile image from storage: $photoProfile');
        return photoProfile;
      }
    } catch (e) {
      debugPrint('Error getting current profile image: $e');
    }
    return null;
  }

  /// Update profile image
  Future<void> updateProfileImage(String? imagePath) async {
    try {
      debugPrint('ProfileImageManager: Updating profile image to: $imagePath');
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString('user');
      if (userJson != null) {
        final userData = jsonDecode(userJson);
        // Use the correct field name 'photo_profile' instead of 'profile_image'
        userData['photo_profile'] = imagePath;
        await prefs.setString('user', jsonEncode(userData));
        debugPrint('ProfileImageManager: Local storage updated with image: $imagePath');
        
        // Notify all listeners
        _notifyListeners(imagePath);
      }
    } catch (e) {
      debugPrint('Error updating profile image: $e');
    }
  }

  /// Clear profile image
  Future<void> clearProfileImage() async {
    try {
      debugPrint('ProfileImageManager: Clearing profile image');
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString('user');
      if (userJson != null) {
        final userData = jsonDecode(userJson);
        // Use the correct field name 'photo_profile' instead of 'profile_image'
        userData['photo_profile'] = null;
        await prefs.setString('user', jsonEncode(userData));
        debugPrint('ProfileImageManager: Profile image cleared from local storage');
        
        // Notify all listeners
        _notifyListeners(null);
      }
    } catch (e) {
      debugPrint('Error clearing profile image: $e');
    }
  }

  /// Refresh profile image from server
  Future<void> refreshProfileImage() async {
    try {
      debugPrint('ProfileImageManager: Refreshing profile image from server');
      // This could be implemented to fetch fresh data from server
      // For now, just notify listeners to reload their data
      final currentImage = await getCurrentProfileImage();
      _notifyListeners(currentImage);
    } catch (e) {
      debugPrint('Error refreshing profile image: $e');
    }
  }
}

/// Mixin for profile image listener functionality
mixin ProfileImageListenerMixin {
  String? currentProfileImage;
  final ProfileImageManager _profileManager = ProfileImageManager();
  VoidCallback? _onImageChanged;

  /// Initialize profile image listener
  void initProfileImageListener([VoidCallback? onImageChanged]) {
    _onImageChanged = onImageChanged;
    _loadCurrentProfileImage();
    _profileManager.addListener(_onProfileImageChanged);
    debugPrint('ProfileImageListenerMixin: Listener initialized');
  }

  /// Load current profile image
  Future<void> _loadCurrentProfileImage() async {
    currentProfileImage = await _profileManager.getCurrentProfileImage();
    debugPrint('ProfileImageListenerMixin: Loaded current image: $currentProfileImage');
  }

  /// Update profile image
  void updateProfileImage(String? newImagePath) {
    currentProfileImage = newImagePath;
    debugPrint('ProfileImageListenerMixin: Updated image to: $newImagePath');
  }

  /// Callback when profile image changes
  void _onProfileImageChanged(String? newImagePath) {
    debugPrint('ProfileImageListenerMixin: Image changed to: $newImagePath');
    currentProfileImage = newImagePath;
    // Trigger the callback to rebuild the widget
    _onImageChanged?.call();
  }

  /// Dispose the mixin
  void disposeProfileImageListener() {
    _profileManager.removeListener(_onProfileImageChanged);
    debugPrint('ProfileImageListenerMixin: Listener disposed');
  }
}
