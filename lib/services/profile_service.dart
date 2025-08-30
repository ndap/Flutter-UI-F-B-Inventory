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
    if (_listeners.isNotEmpty) {
      debugPrint('ProfileImageManager: Notifying ${_listeners.length} listeners with image: $imagePath');
      for (final listener in _listeners) {
        try {
          listener(imagePath);
        } catch (e) {
          debugPrint('ProfileImageManager: Error in listener: $e');
        }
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
    // Disabled to prevent excessive logging
    // debugPrint('Profile image auto refresh enabled');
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
        // debugPrint('ProfileImageManager: Current profile image from storage: $photoProfile');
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
      // debugPrint('ProfileImageManager: Updating profile image to: $imagePath');
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString('user');
      if (userJson != null) {
        final userData = jsonDecode(userJson);
        // Use the correct field name 'photo_profile' instead of 'profile_image'
        userData['photo_profile'] = imagePath;
        await prefs.setString('user', jsonEncode(userData));
        // debugPrint('ProfileImageManager: Local storage updated with image: $imagePath');
        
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
      // debugPrint('ProfileImageManager: Clearing profile image');
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString('user');
      if (userJson != null) {
        final userData = jsonDecode(userJson);
        // Use the correct field name 'photo_profile' instead of 'profile_image'
        userData['photo_profile'] = null;
        await prefs.setString('user', jsonEncode(userData));
        // debugPrint('ProfileImageManager: Profile image cleared from local storage');
        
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
      // debugPrint('ProfileImageManager: Refreshing profile image from server');
      final currentImage = await getCurrentProfileImage();
      if (currentImage != null) {
        _notifyListeners(currentImage);
      }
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
  bool _isInitialized = false;
  String? _lastImagePath;

  /// Initialize profile image listener
  void initProfileImageListener([VoidCallback? onImageChanged]) {
    if (_isInitialized) return; // Prevent multiple initializations
    
    _onImageChanged = onImageChanged;
    _loadCurrentProfileImage();
    _profileManager.addListener(_onProfileImageChanged);
    _isInitialized = true;
    debugPrint('ProfileImageListenerMixin: Listener initialized');
  }

  /// Load current profile image
  Future<void> _loadCurrentProfileImage() async {
    final imagePath = await _profileManager.getCurrentProfileImage();
    if (imagePath != _lastImagePath) {
      currentProfileImage = imagePath;
      _lastImagePath = imagePath;
      debugPrint('ProfileImageListenerMixin: Loaded current image: $currentProfileImage');
    }
  }

  /// Update profile image
  void updateProfileImage(String? newImagePath) {
    if (newImagePath != _lastImagePath) {
      currentProfileImage = newImagePath;
      _lastImagePath = newImagePath;
      debugPrint('ProfileImageListenerMixin: Updated image to: $newImagePath');
    }
  }

  /// Callback when profile image changes
  void _onProfileImageChanged(String? newImagePath) {
    if (newImagePath != _lastImagePath) {
      debugPrint('ProfileImageListenerMixin: Image changed to: $newImagePath');
      currentProfileImage = newImagePath;
      _lastImagePath = newImagePath;
      // Trigger the callback to rebuild the widget
      _onImageChanged?.call();
    }
  }

  /// Dispose the mixin
  void disposeProfileImageListener() {
    if (_isInitialized) {
      _profileManager.removeListener(_onProfileImageChanged);
      _isInitialized = false;
      debugPrint('ProfileImageListenerMixin: Listener disposed');
    }
  }
}

/// User data manager for real-time updates
class UserDataManager {
  static UserDataManager? _instance;
  final List<Function(Map<String, dynamic>?)> _listeners = [];

  UserDataManager._internal();

  factory UserDataManager() {
    _instance ??= UserDataManager._internal();
    return _instance!;
  }

  /// Add a listener for user data changes
  void addListener(Function(Map<String, dynamic>?) listener) {
    _listeners.add(listener);
  }

  /// Remove a listener
  void removeListener(Function(Map<String, dynamic>?) listener) {
    _listeners.remove(listener);
  }

  /// Notify all listeners of user data changes
  void _notifyListeners(Map<String, dynamic>? userData) {
    if (_listeners.isNotEmpty) {
      debugPrint('UserDataManager: Notifying ${_listeners.length} listeners with user data');
      for (final listener in _listeners) {
        try {
          listener(userData);
        } catch (e) {
          debugPrint('UserDataManager: Error in listener: $e');
        }
      }
    }
  }

  /// Update user data in SharedPreferences and notify listeners
  Future<void> updateUserData(Map<String, dynamic> userData) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user', jsonEncode(userData));
      debugPrint('UserDataManager: Updated user data in SharedPreferences');
      _notifyListeners(userData);
    } catch (e) {
      debugPrint('Error updating user data: $e');
    }
  }

  /// Get current user data from SharedPreferences
  Future<Map<String, dynamic>?> getCurrentUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString('user');
      if (userJson != null) {
        return jsonDecode(userJson) as Map<String, dynamic>;
      }
    } catch (e) {
      debugPrint('Error getting current user data: $e');
    }
    return null;
  }

  /// Refresh user data and notify listeners
  Future<void> refreshUserData() async {
    try {
      final userData = await getCurrentUserData();
      if (userData != null) {
        _notifyListeners(userData);
      }
    } catch (e) {
      debugPrint('Error refreshing user data: $e');
    }
  }
}

/// Mixin for user data listener functionality
mixin UserDataListenerMixin {
  Map<String, dynamic>? currentUserData;
  final UserDataManager _userDataManager = UserDataManager();
  VoidCallback? _onUserDataChanged;
  bool _isUserDataInitialized = false;
  Map<String, dynamic>? _lastUserData;

  /// Initialize user data listener
  void initUserDataListener([VoidCallback? onUserDataChanged]) {
    if (_isUserDataInitialized) return; // Prevent multiple initializations
    
    _onUserDataChanged = onUserDataChanged;
    _loadCurrentUserData();
    _userDataManager.addListener(_onUserDataChangedCallback);
    _isUserDataInitialized = true;
    debugPrint('UserDataListenerMixin: Listener initialized');
  }

  /// Load current user data
  Future<void> _loadCurrentUserData() async {
    final userData = await _userDataManager.getCurrentUserData();
    if (!_isUserDataEqual(userData, _lastUserData)) {
      currentUserData = userData;
      _lastUserData = userData;
      debugPrint('UserDataListenerMixin: Loaded current user data');
    }
  }

  /// Update user data
  void updateUserData(Map<String, dynamic>? newUserData) {
    if (!_isUserDataEqual(newUserData, _lastUserData)) {
      currentUserData = newUserData;
      _lastUserData = newUserData;
      debugPrint('UserDataListenerMixin: Updated user data');
    }
  }

  /// Callback when user data changes
  void _onUserDataChangedCallback(Map<String, dynamic>? newUserData) {
    if (!_isUserDataEqual(newUserData, _lastUserData)) {
      debugPrint('UserDataListenerMixin: User data changed');
      currentUserData = newUserData;
      _lastUserData = newUserData;
      // Trigger the callback to rebuild the widget
      _onUserDataChanged?.call();
    }
  }

  /// Compare two user data maps
  bool _isUserDataEqual(Map<String, dynamic>? data1, Map<String, dynamic>? data2) {
    if (data1 == null && data2 == null) return true;
    if (data1 == null || data2 == null) return false;
    
    // Compare key fields that affect UI
    final keyFields = ['full_name', 'name', 'email', 'phone', 'photo_profile'];
    for (final field in keyFields) {
      if (data1[field] != data2[field]) return false;
    }
    return true;
  }

  /// Dispose the mixin
  void disposeUserDataListener() {
    if (_isUserDataInitialized) {
      _userDataManager.removeListener(_onUserDataChangedCallback);
      _isUserDataInitialized = false;
      debugPrint('UserDataListenerMixin: Listener disposed');
    }
  }
}
