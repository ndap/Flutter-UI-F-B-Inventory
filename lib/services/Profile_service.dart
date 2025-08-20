import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import '../api.dart';

/// Simple profile image manager to replace the deleted Profile_service.dart
class ProfileImageManager {
  static ProfileImageManager? _instance;
  
  ProfileImageManager._internal();
  
  factory ProfileImageManager() {
    _instance ??= ProfileImageManager._internal();
    return _instance!;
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
    
    // If it's a relative path, construct full URL
    if (imagePath.startsWith('/')) {
      return '${Api.baseUrl}$imagePath';
    }
    
    return '${Api.baseUrl}/$imagePath';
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
        return userData['profile_image'] as String?;
      }
    } catch (e) {
      debugPrint('Error getting current profile image: $e');
    }
    return null;
  }
  
  /// Update profile image
  Future<void> updateProfileImage(String? imagePath) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString('user');
      if (userJson != null) {
        final userData = jsonDecode(userJson);
        userData['profile_image'] = imagePath;
        await prefs.setString('user', jsonEncode(userData));
        debugPrint('Profile image updated: $imagePath');
      }
    } catch (e) {
      debugPrint('Error updating profile image: $e');
    }
  }
  
  /// Clear profile image
  Future<void> clearProfileImage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString('user');
      if (userJson != null) {
        final userData = jsonDecode(userJson);
        userData['profile_image'] = null;
        await prefs.setString('user', jsonEncode(userData));
        debugPrint('Profile image cleared');
      }
    } catch (e) {
      debugPrint('Error clearing profile image: $e');
    }
  }
}

/// Mixin for profile image listener functionality
mixin ProfileImageListenerMixin {
  String? currentProfileImage;
  
  /// Initialize profile image listener
  void initProfileImageListener() {
    _loadCurrentProfileImage();
  }
  
  /// Load current profile image
  Future<void> _loadCurrentProfileImage() async {
    currentProfileImage = await ProfileImageManager().getCurrentProfileImage();
  }
  
  /// Update profile image
  void updateProfileImage(String? newImagePath) {
    currentProfileImage = newImagePath;
  }
}