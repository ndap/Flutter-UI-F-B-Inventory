import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:async';
import 'user_service.dart';

/// ProfileImageManager - Centralized manager untuk semua profile image operations
/// Lebih fleksibel, efisien, dan bisa digunakan di semua komponen
class ProfileImageManager {
  // Singleton instance
  static final ProfileImageManager _instance = ProfileImageManager._internal();
  factory ProfileImageManager() => _instance;
  ProfileImageManager._internal();

  // Stream controller untuk profile image updates
  final StreamController<String?> _imageUpdateController = StreamController<String?>.broadcast();
  
  // Cache untuk current profile image
  String? _currentProfileImage;
  
  // List of refresh callbacks
  final Map<String, VoidCallback> _refreshCallbacks = {};
  
  // Timer untuk auto-refresh (optional)
  Timer? _autoRefreshTimer;
  bool _isAutoRefreshEnabled = false;

  /// Stream untuk listen profile image updates
  Stream<String?> get profileImageStream => _imageUpdateController.stream;

  /// Get current profile image path
  String? get currentProfileImage => _currentProfileImage;

  /// Initialize manager dan load current profile image
  Future<void> initialize() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userString = prefs.getString('user');
      
      if (userString != null) {
        final userData = json.decode(userString);
        _currentProfileImage = userData['photo_profile']?.toString();
        print('ProfileImageManager: Initialized with image: $_currentProfileImage');
      }
    } catch (e) {
      print('ProfileImageManager: Error initializing: $e');
    }
  }

  /// Update profile image dan notify semua listeners
  Future<void> updateProfileImage(String newImagePath) async {
    try {
      print('ProfileImageManager: Updating profile image to: $newImagePath');
      
      // Update SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final userString = prefs.getString('user');
      
      if (userString != null) {
        final userData = json.decode(userString);
        userData['photo_profile'] = newImagePath;
        
        await prefs.setString('user', json.encode(userData));
        print('ProfileImageManager: SharedPreferences updated');
        
        // Update cache
        _currentProfileImage = newImagePath;
        
        // Notify semua listeners
        _imageUpdateController.add(newImagePath);
        
        // Trigger semua refresh callbacks
        _triggerRefreshCallbacks();
        
        print('ProfileImageManager: All components notified');
      }
    } catch (e) {
      print('ProfileImageManager: Error updating profile image: $e');
    }
  }

  /// Clear profile image dan notify semua listeners
  Future<void> clearProfileImage() async {
    try {
      print('ProfileImageManager: Clearing profile image');
      
      // Update SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final userString = prefs.getString('user');
      
      if (userString != null) {
        final userData = json.decode(userString);
        userData['photo_profile'] = null;
        
        await prefs.setString('user', json.encode(userData));
        print('ProfileImageManager: Profile image cleared from SharedPreferences');
        
        // Update cache
        _currentProfileImage = null;
        
        // Notify semua listeners
        _imageUpdateController.add(null);
        
        // Trigger semua refresh callbacks
        _triggerRefreshCallbacks();
        
        print('ProfileImageManager: All components notified for deletion');
      }
    } catch (e) {
      print('ProfileImageManager: Error clearing profile image: $e');
    }
  }

  /// Register refresh callback dengan unique ID
  void registerRefreshCallback(String id, VoidCallback callback) {
    _refreshCallbacks[id] = callback;
    print('ProfileImageManager: Refresh callback registered for: $id');
  }

  /// Unregister refresh callback
  void unregisterRefreshCallback(String id) {
    _refreshCallbacks.remove(id);
    print('ProfileImageManager: Refresh callback unregistered for: $id');
  }

  /// Trigger semua refresh callbacks
  void _triggerRefreshCallbacks() {
    for (final entry in _refreshCallbacks.entries) {
      try {
        entry.value();
        print('ProfileImageManager: Triggered refresh for: ${entry.key}');
      } catch (e) {
        print('ProfileImageManager: Error in refresh callback for ${entry.key}: $e');
      }
    }
  }

  /// Enable auto-refresh (optional, untuk komponen yang butuh real-time updates)
  void enableAutoRefresh({Duration interval = const Duration(seconds: 2)}) {
    if (_isAutoRefreshEnabled) return;
    
    _isAutoRefreshEnabled = true;
    _autoRefreshTimer = Timer.periodic(interval, (timer) {
      _checkForUpdates();
    });
    
    print('ProfileImageManager: Auto-refresh enabled with interval: $interval');
  }

  /// Disable auto-refresh
  void disableAutoRefresh() {
    if (!_isAutoRefreshEnabled) return;
    
    _isAutoRefreshEnabled = false;
    _autoRefreshTimer?.cancel();
    _autoRefreshTimer = null;
    
    print('ProfileImageManager: Auto-refresh disabled');
  }

  /// Check untuk updates dari SharedPreferences
  Future<void> _checkForUpdates() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userString = prefs.getString('user');
      
      if (userString != null) {
        final userData = json.decode(userString);
        final newPhotoProfile = userData['photo_profile']?.toString();
        
        // Jika ada perubahan, update dan notify
        if (newPhotoProfile != _currentProfileImage) {
          print('ProfileImageManager: Auto-refresh detected change');
          _currentProfileImage = newPhotoProfile;
          _imageUpdateController.add(newPhotoProfile);
          _triggerRefreshCallbacks();
        }
      }
    } catch (e) {
      print('ProfileImageManager: Error in auto-refresh: $e');
    }
  }

  /// Force refresh semua komponen yang menggunakan profile image
  void forceRefreshAll() {
    print('ProfileImageManager: Force refresh all components');
    
    // Notify semua callbacks
    for (final callback in _refreshCallbacks.values) {
      try {
        callback();
        print('ProfileImageManager: Triggered refresh for callback');
      } catch (e) {
        print('Error in force refresh callback: $e');
      }
    }
    
    // Notify stream listeners
    _imageUpdateController.add(_currentProfileImage);
  }

  /// Get profile image URL yang konsisten
  String? getProfileImageUrl(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) return null;
    
    // Jika sudah full URL, return langsung
    if (imagePath.startsWith('http://') || imagePath.startsWith('https://')) {
      return imagePath;
    }
    
    // Gunakan UserService untuk consistency
    return UserService.getProfileImageUrl(imagePath);
  }

  /// Check apakah user memiliki profile image
  bool hasProfileImage() {
    return _currentProfileImage != null && _currentProfileImage!.isNotEmpty;
  }

  /// Generate initials dari nama
  static String generateInitials(String name) {
    if (name.isEmpty) return '';

    final nameParts = name
        .trim()
        .split(' ')
        .where((part) => part.isNotEmpty)
        .toList();
    
    String initials = '';

    if (nameParts.isNotEmpty) {
      initials += nameParts[0][0];
      if (nameParts.length > 1) {
        initials += nameParts[nameParts.length - 1][0];
      }
    }

    return initials.toUpperCase();
  }

  /// Dispose manager
  void dispose() {
    disableAutoRefresh();
    _imageUpdateController.close();
    _refreshCallbacks.clear();
    print('ProfileImageManager: Disposed');
  }
}

/// Mixin untuk komponen yang butuh profile image updates
/// Lebih fleksibel dan mudah digunakan
mixin ProfileImageListenerMixin<T extends StatefulWidget> on State<T> {
  ProfileImageManager get _profileManager => ProfileImageManager();
  String? _currentProfileImage;
  StreamSubscription<String?>? _imageSubscription;

  @override
  void initState() {
    super.initState();
    _initializeProfileImageListener();
  }

  @override
  void dispose() {
    _imageSubscription?.cancel();
    super.dispose();
  }

  /// Initialize profile image listener
  void _initializeProfileImageListener() {
    _currentProfileImage = _profileManager.currentProfileImage;
    
    // Listen untuk profile image updates
    _imageSubscription = _profileManager.profileImageStream.listen((newImagePath) {
      if (mounted) {
        setState(() {
          _currentProfileImage = newImagePath;
        });
        print('${widget.runtimeType}: Profile image updated to: $newImagePath');
      }
    });
  }

  /// Get current profile image
  String? get currentProfileImage => _currentProfileImage;

  /// Check apakah ada profile image
  bool get hasProfileImage => _currentProfileImage != null && _currentProfileImage!.isNotEmpty;

  /// Get profile image URL
  String? get profileImageUrl => _profileManager.getProfileImageUrl(_currentProfileImage);

  /// Force refresh profile image
  void refreshProfileImage() {
    _profileManager.forceRefreshAll();
  }
}

/// Extension untuk memudahkan penggunaan ProfileImageManager
extension ProfileImageManagerExtension on BuildContext {
  ProfileImageManager get profileImageManager => ProfileImageManager();
}
