import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import '../../config/api.dart';

class ProfileImageManager {
  static ProfileImageManager? _instance;
  final List<Function(String?)> _listeners = [];

  ProfileImageManager._internal();

  factory ProfileImageManager() {
    _instance ??= ProfileImageManager._internal();
    return _instance!;
  }

  void addListener(Function(String?) listener) {
    _listeners.add(listener);
  }

  void removeListener(Function(String?) listener) {
    _listeners.remove(listener);
  }

  void _notifyListeners(String? imagePath) {
    if (_listeners.isNotEmpty) {
      for (final listener in _listeners) {
        try {
          listener(imagePath);
        } catch (e) {
          print('Error notifying listeners: $e');
        }
      }
    }
  }

  String? getProfileImageUrl(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) {
      return null;
    }

    if (imagePath.startsWith('http://') || imagePath.startsWith('https://')) {
      return imagePath;
    }

    return Api.getProfileImageUrl(imagePath);
  }

  Future<String?> getCurrentProfileImage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString('user');
      if (userJson != null) {
        final userData = jsonDecode(userJson);
        return userData['photo_profile'] as String?;
      }
    } catch (e) {
      print('Error getting current profile image: $e');
    }
    return null;
  }

  Future<void> updateProfileImage(String? imagePath) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString('user');
      if (userJson != null) {
        final userData = jsonDecode(userJson);
        userData['photo_profile'] = imagePath;
        await prefs.setString('user', jsonEncode(userData));
        _notifyListeners(imagePath);
      }
    } catch (e) {
      print('Error updating profile image: $e');
    }
  }

  Future<void> clearProfileImage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString('user');
      if (userJson != null) {
        final userData = jsonDecode(userJson);
        userData['photo_profile'] = null;
        await prefs.setString('user', jsonEncode(userData));
        _notifyListeners(null);
      }
    } catch (e) {
      print('Error clearing profile image: $e');
    }
  }

  Future<void> refreshProfileImage() async {
    try {
      final currentImage = await getCurrentProfileImage();
      if (currentImage != null) {
        _notifyListeners(currentImage);
      }
    } catch (e) {
      print('Error refreshing profile image: $e');
    }
  }
}

mixin ProfileImageListenerMixin {
  String? currentProfileImage;
  final ProfileImageManager _profileManager = ProfileImageManager();
  VoidCallback? _onImageChanged;
  bool _isInitialized = false;
  String? _lastImagePath;

  void initProfileImageListener([VoidCallback? onImageChanged]) {
    if (_isInitialized) return;

    _onImageChanged = onImageChanged;
    _loadCurrentProfileImage();
    _profileManager.addListener(_onProfileImageChanged);
    _isInitialized = true;
  }

  Future<void> _loadCurrentProfileImage() async {
    final imagePath = await _profileManager.getCurrentProfileImage();
    if (imagePath != _lastImagePath) {
      currentProfileImage = imagePath;
      _lastImagePath = imagePath;
    }
  }

  void updateProfileImage(String? newImagePath) {
    if (newImagePath != _lastImagePath) {
      currentProfileImage = newImagePath;
      _lastImagePath = newImagePath;
    }
  }

  void _onProfileImageChanged(String? newImagePath) {
    if (newImagePath != _lastImagePath) {
      currentProfileImage = newImagePath;
      _lastImagePath = newImagePath;
      _onImageChanged?.call();
    }
  }

  void disposeProfileImageListener() {
    if (_isInitialized) {
      _profileManager.removeListener(_onProfileImageChanged);
      _isInitialized = false;
    }
  }
}

class UserDataManager {
  static UserDataManager? _instance;
  final List<Function(Map<String, dynamic>?)> _listeners = [];

  UserDataManager._internal();

  factory UserDataManager() {
    _instance ??= UserDataManager._internal();
    return _instance!;
  }

  void addListener(Function(Map<String, dynamic>?) listener) {
    _listeners.add(listener);
  }

  void removeListener(Function(Map<String, dynamic>?) listener) {
    _listeners.remove(listener);
  }

  void _notifyListeners(Map<String, dynamic>? userData) {
    if (_listeners.isNotEmpty) {
      for (final listener in _listeners) {
        try {
          listener(userData);
        } catch (e) {
          print('Error notifying listeners: $e');
        }
      }
    }
  }

  Future<void> updateUserData(Map<String, dynamic> userData) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user', jsonEncode(userData));
      _notifyListeners(userData);
    } catch (e) {
      print('Error updating user data: $e');
    }
  }

  Future<Map<String, dynamic>?> getCurrentUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString('user');
      if (userJson != null) {
        return jsonDecode(userJson) as Map<String, dynamic>;
      }
    } catch (e) {
      print('Error getting current user data: $e');
    }
    return null;
  }

  Future<void> refreshUserData() async {
    try {
      final userData = await getCurrentUserData();
      if (userData != null) {
        _notifyListeners(userData);
      }
    } catch (e) {
      print('Error refreshing user data: $e');
    }
  }
}

mixin UserDataListenerMixin {
  Map<String, dynamic>? currentUserData;
  final UserDataManager _userDataManager = UserDataManager();
  VoidCallback? _onUserDataChanged;
  bool _isUserDataInitialized = false;
  Map<String, dynamic>? _lastUserData;

  void initUserDataListener([VoidCallback? onUserDataChanged]) {
    if (_isUserDataInitialized) return;

    _onUserDataChanged = onUserDataChanged;
    _loadCurrentUserData();
    _userDataManager.addListener(_onUserDataChangedCallback);
    _isUserDataInitialized = true;
  }

  Future<void> _loadCurrentUserData() async {
    final userData = await _userDataManager.getCurrentUserData();
    if (!_isUserDataEqual(userData, _lastUserData)) {
      currentUserData = userData;
      _lastUserData = userData;
    }
  }

  void updateUserData(Map<String, dynamic>? newUserData) {
    if (!_isUserDataEqual(newUserData, _lastUserData)) {
      currentUserData = newUserData;
      _lastUserData = newUserData;
    }
  }

  void _onUserDataChangedCallback(Map<String, dynamic>? newUserData) {
    if (!_isUserDataEqual(newUserData, _lastUserData)) {
      currentUserData = newUserData;
      _lastUserData = newUserData;
      _onUserDataChanged?.call();
    }
  }

  bool _isUserDataEqual(
    Map<String, dynamic>? data1,
    Map<String, dynamic>? data2,
  ) {
    if (data1 == null && data2 == null) return true;
    if (data1 == null || data2 == null) return false;

    const keyFields = ['full_name', 'name', 'email', 'phone', 'photo_profile'];
    for (final field in keyFields) {
      if (data1[field] != data2[field]) return false;
    }
    return true;
  }

  void disposeUserDataListener() {
    if (_isUserDataInitialized) {
      _userDataManager.removeListener(_onUserDataChangedCallback);
      _isUserDataInitialized = false;
    }
  }
}
