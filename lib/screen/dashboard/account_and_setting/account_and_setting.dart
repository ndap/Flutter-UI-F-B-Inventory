import 'package:flutter/material.dart';
import 'package:haus/services/profile_service.dart';
import 'dart:io';
import 'dart:async';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/gestures.dart';
import '../../../widgets/top_nav_bar.dart';
import '../../../widgets/sidebar.dart';
import '../../../utils/responsive.dart';
import '../../../services/user_service.dart';
import '../../../widgets/profile_widget.dart';
import '../../../services/dropdown_service.dart';
import '../../../utils/image_utils.dart';

/// Optimized Account Settings Page with performance improvements
class AccountSettingsPage extends StatefulWidget {
  const AccountSettingsPage({super.key});

  @override
  State<AccountSettingsPage> createState() => _AccountSettingsPageState();
}

class _AccountSettingsPageState extends State<AccountSettingsPage>
    with ProfileImageListenerMixin, AutomaticKeepAliveClientMixin {
  // Controllers with debouncing
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _employeeIdController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Change Password Controllers
  final TextEditingController _currentPasswordController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  final GlobalKey<FormState> _changePasswordFormKey = GlobalKey<FormState>();

  // Optimized state management
  bool _isSaving = false;
  bool _isLoading = true;
  bool _isImageLoading = false;
  Map<String, dynamic>? _userData;
  bool _hasChanges = false;

  // Change Password State
  bool _isChangingPassword = false;
  bool _showChangePasswordForm = false;
  bool _obscureCurrentPassword = true;
  bool _obscureNewPassword = true;
  bool _obscureConfirmPassword = true;

  // Cached dropdown data
  List<Map<String, dynamic>> _outletOptions = [];
  List<Map<String, dynamic>> _positionOptions = [];
  String? _selectedOutletId;
  String? _selectedPositionId;
  String? _selectedAreaId;

  // Image handling with optimization
  dynamic _selectedImage;
  String? _imageUrl;
  final ImagePicker _imagePicker = ImagePicker();

  // Avatar change tracking - prevent automatic saving
  bool _hasAvatarChanges = false;
  bool _isAvatarDeleted = false; 
  bool _isImagePreviewLoading = false; 
  String? _previewImagePath; 

  // Debounce timer for auto-save
  Timer? _debounceTimer;

  // Cache for computed values
  String? _cachedAvatarCircle;

  bool get hasProfileImage => _imageUrl != null && _imageUrl!.isNotEmpty;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    initProfileImageListener(() {
      if (mounted) {
        setState(() {});
      }
    });
    _loadInitialData();
    _setupControllers();
  }

  /// Setup controllers with change detection
  void _setupControllers() {
    _fullNameController.addListener(_onFieldChanged);
    _emailController.addListener(_onFieldChanged);
    _phoneController.addListener(_onFieldChanged);
  }

  /// Optimized field change detection - removed auto-save
  void _onFieldChanged() {
    if (!_isLoading && !_isSaving) {
      _hasChanges = true;
      // Do not reset _cachedAvatarCircle here; avatar initials update only after save
    }
  }

  /// Enhanced initial data loading with optimized timeout and retry mechanism
  Future<void> _loadInitialData() async {
    setState(() => _isLoading = true);

    try {
      // Load data in parallel with optimized timeout
      await Future.wait([_loadUserData(), _loadDropdownData()]).timeout(
        const Duration(seconds: 8),
        onTimeout: () {
          throw TimeoutException('Data loading timeout');
        },
      );
    } catch (e) {
      debugPrint('Error loading initial data: $e');
      if (mounted) {
        if (e is TimeoutException) {
          _showErrorSnackBar('Slow connection. Please refresh the page.');
        } else {
          _showErrorSnackBar('Failed to load data. Please try again.');
        }
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  /// Optimized dropdown data loading with caching and timeout
  Future<void> _loadDropdownData() async {
    try {
      final results = await Future.wait([
        DropdownService.getPositions().timeout(const Duration(seconds: 4)),
        DropdownService.getStoreLocations().timeout(const Duration(seconds: 4)),
      ]);

      if (mounted) {
        setState(() {
          if (results[0]['success']) {
            _positionOptions = List<Map<String, dynamic>>.from(
              results[0]['data'],
            );
          }
          if (results[1]['success']) {
            _outletOptions = List<Map<String, dynamic>>.from(
              results[1]['data'],
            );
          }
        });
      }
    } catch (e) {
      debugPrint('Error loading dropdown data: $e');
      // Don't show error for dropdown data as it's not critical
    }
  }

  /// Optimized user data loading with caching and timeout
  Future<void> _loadUserData() async {
    try {
      final result = await UserService.getCurrentUser().timeout(
        const Duration(seconds: 6),
      );

      if (result['success'] && mounted) {
        final userData = result['data'];

        setState(() {
          _userData = userData;
          _fullNameController.text = userData['full_name']?.toString() ?? '';
          _employeeIdController.text =
              userData['employee_id']?.toString() ?? '';
          _emailController.text = userData['email']?.toString() ?? '';
          _phoneController.text = userData['phone']?.toString() ?? '';
          _cachedAvatarCircle =
              null; // reset initials cache to reflect loaded name

          _selectedOutletId = userData['store_location']?['store_location_id']
              ?.toString();
          _selectedPositionId = userData['position']?['position_id']
              ?.toString();
          _selectedAreaId = userData['area']?['area_id']?.toString();
        });

        // Load profile image efficiently
        _loadProfileImage(userData);
      } else if (mounted) {
        if (result['retry'] == true) {
          _showErrorSnackBar('Slow connection. Please try again.');
        } else {
          _showErrorSnackBar(
            'Failed to load user data: ${result['message'] ?? 'Unknown error'}',
          );
        }
      }
    } catch (e) {
      debugPrint('Error loading user data: $e');
      if (mounted) {
        if (e is TimeoutException) {
          _showErrorSnackBar('Connection timeout. Please refresh.');
        } else {
          _showErrorSnackBar('Error: $e');
        }
      }
    }
  }

  /// Efficient profile image loading
  void _loadProfileImage(Map<String, dynamic> userData) {
    final imagePath = userData['photo_profile']?.toString();
    if (imagePath != null && imagePath.isNotEmpty) {
      final imageUrl = UserService.getProfileImageUrl(imagePath);
      if (_imageUrl != imageUrl) {
        setState(() {
          _imageUrl = imageUrl;
        });
        updateProfileImage(imagePath); // Use path, not URL
      }
    } else {
      if (_imageUrl != null) {
        setState(() {
          _imageUrl = null;
        });
        updateProfileImage(null);
      }
    }
  }

  /// Optimized image picking with better error handling
  Future<void> _pickImageFromGallery() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 80,
      );

      if (image != null && mounted) {
        _processSelectedImage(image, 'gallery');
      }
    } catch (e) {
      debugPrint('Error picking image from gallery: $e');
      if (mounted) {
        _showErrorSnackBar('Error picking image: $e');
      }
    }
  }

  /// Optimized camera capture
  Future<void> _takePhotoWithCamera() async {
    try {
      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      }

      final hasPermission = await _checkCameraPermission();
      if (!hasPermission) return;

      await Future.delayed(const Duration(milliseconds: 300));

      if (mounted) {
        _showInfoSnackBar('Opening camera...', duration: 1);
      }

      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 80,
        preferredCameraDevice: CameraDevice.front,
      );

      if (image != null && mounted) {
        _processSelectedImage(image, 'camera');
      } else if (mounted) {
        _showInfoSnackBar('No photo taken', duration: 1);
      }
    } catch (e) {
      debugPrint('Error taking photo: $e');
      if (mounted) {
        _showErrorSnackBar(_getCameraErrorMessage(e));
      }
    }
  }

  /// Process selected image efficiently - only prepare, don't upload to database yet
  void _processSelectedImage(XFile image, String source) async {
    if (!mounted) return;

    setState(() {
      _isImageLoading = true;
    });

    try {
      // Validate image before processing
      final validationResult = await ImageUtils.validateImageForUpload(image);

      if (!validationResult['valid']) {
        if (mounted) {
          setState(() {
            _isImageLoading = false;
          });
          _showErrorSnackBar(validationResult['error']);
        }
        return;
      }

      if (mounted) {
        setState(() {
          _selectedImage = image;
          _hasAvatarChanges = true;
          _isAvatarDeleted =
              false; // Reset deletion status when new image is selected
          _previewImagePath = null; // Reset preview path
        });

        // Show preview modal for confirmation
        _showImagePreviewModal(image, source);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isImageLoading = false;
        });
        _showErrorSnackBar('Error validating image: $e');
      }
    }
  }

  /// Confirm image selection and prepare for saving
  void _confirmImageSelection(XFile image) async {
    setState(() {
      _isImagePreviewLoading = true;
    });

    try {
      // Simulate loading for better UX
      await Future.delayed(const Duration(milliseconds: 800));

      if (mounted) {
        setState(() {
          _selectedImage = image;
          _hasAvatarChanges = true;
          _isAvatarDeleted = false;
          _isImageLoading = false;
          _isImagePreviewLoading = false;
          // Store the image path for immediate preview
          _previewImagePath = image.path;
        });

        // Show success message
        _showSuccessSnackBar(
          'Image selected! Click "Save Changes" to save changes.',
        );

        // Close image picker modal if open
        if (Navigator.canPop(context)) {
          Navigator.pop(context);
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isImagePreviewLoading = false;
        });
        _showErrorSnackBar('Error processing image: $e');
      }
    }
  }

  /// Enhanced profile update with optimized timeout and retry mechanism
  Future<void> _updateProfile() async {
    if (_isSaving) return;

    // Check if there are any changes to save
    bool hasTextChanges =
        _fullNameController.text.trim() !=
            (_userData?['full_name']?.toString() ?? '') ||
        _emailController.text.trim() !=
            (_userData?['email']?.toString() ?? '') ||
        _phoneController.text.trim() != (_userData?['phone']?.toString() ?? '');

    bool hasImageChanges =
        _hasAvatarChanges && (_selectedImage != null || _isAvatarDeleted);

    if (!hasTextChanges && !hasImageChanges) {
      _showInfoSnackBar('No changes to save');
      return;
    }

    // Validate input before sending
    if (_fullNameController.text.trim().isEmpty) {
      _showErrorSnackBar('Full name cannot be empty');
      return;
    }

    if (_emailController.text.trim().isEmpty) {
      _showErrorSnackBar('Email cannot be empty');
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      // Handle avatar changes first if any
      if (hasImageChanges) {
        await _handleAvatarChanges();
      }

      // Handle form changes if any
      if (hasTextChanges) {
        await _handleFormChanges();
      }

      // Reload user data to ensure consistency
      await _loadUserData();

      // Reset all change tracking
      setState(() {
        _hasAvatarChanges = false;
        _isAvatarDeleted = false;
        _selectedImage = null;
        _hasChanges = false;
        _previewImagePath = null;
        _cachedAvatarCircle = null; // refresh initials after save
      });

      _showSuccessSnackBar(
        'Success! All changes have been saved to the database',
      );
    } catch (e) {
      _showErrorSnackBar('Error saving changes: $e');
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  /// Optimized local data update without full reload
  void _updateLocalUserData() {
    if (_userData != null) {
      setState(() {
        _userData!['full_name'] = _fullNameController.text.trim();
        _userData!['email'] = _emailController.text.trim();
        _userData!['phone'] = _phoneController.text.trim();

        // Update photo_profile if image was uploaded
        if (_imageUrl != null) {
          final imagePath = _imageUrl!.split('/').last;
          _userData!['photo_profile'] = imagePath;
        }
      });

      // Update SharedPreferences and notify other components
      UserDataManager().updateUserData(_userData!);
    }
  }

  /// Optimized avatar circle calculation with caching
  String _getAvatarCircle() {
    if (_cachedAvatarCircle != null) return _cachedAvatarCircle!;

    String fullName = '';
    if (_userData != null && _userData!['full_name'] != null) {
      fullName = _userData!['full_name'].toString().trim();
    }

    if (fullName.isNotEmpty) {
      final parts = fullName.split(' ').where((p) => p.isNotEmpty).toList();
      if (parts.length == 1) {
        _cachedAvatarCircle = parts.first[0].toUpperCase();
      } else {
        final first = parts.first[0];
        final last = parts.last[0];
        _cachedAvatarCircle = (first + last).toUpperCase();
      }
    }

    _cachedAvatarCircle ??= 'U';
    return _cachedAvatarCircle!;
  }

  /// Optimized form field builder with better performance
  Widget _buildFormField(
    String label,
    TextEditingController controller, {
    bool enabled = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF555555),
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          enabled: enabled,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE91E63)),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey[200]!),
            ),
            filled: !enabled,
            fillColor: enabled ? Colors.white : Colors.grey[100],
            contentPadding: const EdgeInsets.symmetric(
              vertical: 16.0,
              horizontal: 20.0,
            ),
          ),
        ),
      ],
    );
  }

  /// Optimized dropdown field builder
  Widget _buildDropdownFieldOutlet() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Outlet',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF555555),
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _selectedOutletId,
          icon: const SizedBox.shrink(),
          items: _outletOptions
              .map(
                (outlet) => DropdownMenuItem<String>(
                  value: outlet['store_location_id'] as String,
                  child: Text(outlet['store_name'] as String),
                ),
              )
              .toList(),
          onChanged: null,
          decoration: InputDecoration(
            hintText: 'Outlet cannot be changed',
            hintStyle: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
              fontStyle: FontStyle.italic,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey[400]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE91E63)),
            ),
            contentPadding: const EdgeInsets.symmetric(
              vertical: 16.0,
              horizontal: 20.0,
            ),
            filled: true,
            fillColor: Colors.grey[100],
          ),
        ),
      ],
    );
  }

  /// Optimized dropdown field builder for position
  Widget _buildDropdownFieldPosition() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Position',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF555555),
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _selectedPositionId,
          icon: const SizedBox.shrink(),
          items: _positionOptions
              .map(
                (position) => DropdownMenuItem<String>(
                  value: position['position_id'] as String,
                  child: Text(position['position_name'] as String),
                ),
              )
              .toList(),
          onChanged: null,
          decoration: InputDecoration(
            hintText: 'Position cannot be changed',
            hintStyle: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
              fontStyle: FontStyle.italic,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey[400]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE91E63)),
            ),
            contentPadding: const EdgeInsets.symmetric(
              vertical: 16.0,
              horizontal: 20.0,
            ),
            filled: true,
            fillColor: Colors.grey[100],
          ),
        ),
      ],
    );
  }

  /// Enhanced snackbar helpers with better UX
  void _showSuccessSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 5),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        action: SnackBarAction(
          label: 'Close',
          textColor: Colors.white,
          onPressed: () {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
          },
        ),
      ),
    );
  }

  void _showInfoSnackBar(String message, {int duration = 2}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.info, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.blue,
        duration: Duration(seconds: duration),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  /// Handle avatar changes (delete or update)
  Future<void> _handleAvatarChanges() async {
    try {
      if (_isAvatarDeleted) {
        // Delete avatar
        final result = await UserService.deleteProfileImage();
        if (!result['success']) {
          throw Exception(result['message'] ?? 'Failed to delete avatar');
        }

        // Update local state after successful deletion
        setState(() {
          _imageUrl = null;
          _previewImagePath = null;
        });
        updateProfileImage(null);
      } else if (_selectedImage != null) {
        // Double-check validation before upload
        final validationResult = await ImageUtils.validateImageForUpload(
          _selectedImage!,
        );
        if (!validationResult['valid']) {
          throw Exception(validationResult['error']);
        }

        // Compress and resize image if needed
        final compressedImageBytes = await ImageUtils.compressAndResizeImage(
          _selectedImage!,
        );

        // Update avatar - upload to server
        dynamic payload;
        if (kIsWeb) {
          // For web, send compressed bytes (Uint8List)
          payload = compressedImageBytes;
        } else {
          // For mobile/desktop, create temporary file with compressed data
          final tempFile = File('${_selectedImage!.path}_compressed.jpg');
          await tempFile.writeAsBytes(compressedImageBytes);
          payload = tempFile;
        }

        final result = await UserService.updateProfileImage(payload);
        if (!result['success']) {
          throw Exception(result['message'] ?? 'Failed to update avatar');
        }

        // Update local state after successful upload
        if (result['data'] != null && result['data']['photo_profile'] != null) {
          final newImagePath = result['data']['photo_profile'];
          final newImageUrl = UserService.getProfileImageUrl(newImagePath);

          setState(() {
            _imageUrl = newImageUrl;
            _previewImagePath = null;
          });

          // Update profile image manager
          updateProfileImage(newImagePath);
        }
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Handle form data changes
  Future<void> _handleFormChanges() async {
    try {
      final result = await UserService.updateProfile(
        fullName: _fullNameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        positionId: _selectedPositionId,
        storeLocationId: _selectedOutletId,
        areaId: _selectedAreaId,
      );
      if (!result['success']) {
        throw Exception(result['message'] ?? 'Failed to update data');
      }

      // Update local user data after successful form update
      _updateLocalUserData();
    } catch (e) {
      rethrow;
    }
  }

  /// Handle change password
  Future<void> _handleChangePassword() async {
    if (!_changePasswordFormKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isChangingPassword = true;
    });

    try {
      final result = await UserService.changePassword(
        currentPassword: _currentPasswordController.text.trim(),
        newPassword: _newPasswordController.text.trim(),
        confirmPassword: _confirmPasswordController.text.trim(),
      );

      if (result['success']) {
        _showSuccessSnackBar(result['message'] ?? 'Password berhasil diubah');
        
        // Clear form and hide it
        _currentPasswordController.clear();
        _newPasswordController.clear();
        _confirmPasswordController.clear();
        
        setState(() {
          _showChangePasswordForm = false;
        });
      } else {
        _showErrorSnackBar(result['message'] ?? 'Gagal mengubah password');
      }
    } catch (e) {
      _showErrorSnackBar('Error changing password: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isChangingPassword = false;
        });
      }
    }
  }

  /// Build change password form
  Widget _buildChangePasswordForm() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Form(
        key: _changePasswordFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Change Password',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF333333),
                  ),
                ),
                IconButton(
                  onPressed: () {
                    setState(() {
                      _showChangePasswordForm = false;
                    });
                    // Clear form when closing
                    _currentPasswordController.clear();
                    _newPasswordController.clear();
                    _confirmPasswordController.clear();
                  },
                  icon: const Icon(Icons.close, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Current Password Field
            _buildPasswordField(
              label: 'Current Password',
              controller: _currentPasswordController,
              obscureText: _obscureCurrentPassword,
              onToggleVisibility: () {
                setState(() {
                  _obscureCurrentPassword = !_obscureCurrentPassword;
                });
              },
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Current password is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),

            // New Password Field
            _buildPasswordField(
              label: 'New Password',
              controller: _newPasswordController,
              obscureText: _obscureNewPassword,
              onToggleVisibility: () {
                setState(() {
                  _obscureNewPassword = !_obscureNewPassword;
                });
              },
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'New password is required';
                }
                if (value.length < 6) {
                  return 'Password must be at least 6 characters';
                }
                if (value == _currentPasswordController.text) {
                  return 'New password must be different from current password';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),

            // Confirm Password Field
            _buildPasswordField(
              label: 'Confirm New Password',
              controller: _confirmPasswordController,
              obscureText: _obscureConfirmPassword,
              onToggleVisibility: () {
                setState(() {
                  _obscureConfirmPassword = !_obscureConfirmPassword;
                });
              },
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please confirm your new password';
                }
                if (value != _newPasswordController.text) {
                  return 'Passwords do not match';
                }
                return null;
              },
            ),
            const SizedBox(height: 32),

            // Action Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: _isChangingPassword ? null : () {
                    setState(() {
                      _showChangePasswordForm = false;
                    });
                    // Clear form when canceling
                    _currentPasswordController.clear();
                    _newPasswordController.clear();
                    _confirmPasswordController.clear();
                  },
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 16),
                ElevatedButton(
                  onPressed: _isChangingPassword ? null : _handleChangePassword,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE91E63),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: _isChangingPassword
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text('Changing...'),
                          ],
                        )
                      : const Text('Change Password'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Build password field with visibility toggle
  Widget _buildPasswordField({
    required String label,
    required TextEditingController controller,
    required bool obscureText,
    required VoidCallback onToggleVisibility,
    required String? Function(String?) validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF555555),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          validator: validator,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE91E63)),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.red),
            ),
            contentPadding: const EdgeInsets.symmetric(
              vertical: 16.0,
              horizontal: 20.0,
            ),
            suffixIcon: IconButton(
              onPressed: onToggleVisibility,
              icon: Icon(
                obscureText ? Icons.visibility_off : Icons.visibility,
                color: Colors.grey[600],
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Build preview avatar widget for selected image
  Widget _buildPreviewAvatar(bool isTablet) {
    final radius = isTablet ? 45.0 : 50.0;

    return GestureDetector(
      onTap: _isSaving ? null : _showImagePickerModal,
      child: Container(
        width: radius * 2,
        height: radius * 2,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 3),
        ),
        child: ClipOval(
          child: kIsWeb
              ? FutureBuilder<Uint8List>(
                  future: _selectedImage!.readAsBytes(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Container(
                        color: const Color(0xFFC73480),
                        child: Center(
                          child: SizedBox(
                            width: radius * 0.6,
                            height: radius * 0.6,
                            child: const CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          ),
                        ),
                      );
                    }
                    if (snapshot.hasData && snapshot.data != null) {
                      return Image.memory(
                        snapshot.data!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: const Color(0xFFC73480),
                            child: Center(
                              child: Text(
                                _getAvatarCircle(),
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: radius * 0.6,
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    }
                    return Container(
                      color: const Color(0xFFC73480),
                      child: Center(
                        child: Text(
                          _getAvatarCircle(),
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: radius * 0.6,
                          ),
                        ),
                      ),
                    );
                  },
                )
              : Image.file(
                  File(_previewImagePath!),
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: const Color(0xFFC73480),
                      child: Center(
                        child: Text(
                          _getAvatarCircle(),
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: radius * 0.6,
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }

  /// Get camera error message
  String _getCameraErrorMessage(dynamic error) {
    if (error.toString().contains('permission')) {
      return 'Camera permission denied. Please enable camera access in settings.';
    } else if (error.toString().contains('camera')) {
      return 'Camera error: $error';
    }
    return 'Error taking photo: $error';
  }

  /// Optimized camera permission check
  Future<bool> _checkCameraPermission() async {
    if (kIsWeb) return true;

    try {
      PermissionStatus status = await Permission.camera.status;

      if (status.isGranted) return true;

      if (status.isDenied) {
        status = await Permission.camera.request();
        return status.isGranted;
      }

      if (status.isPermanentlyDenied) {
        _showPermissionDialog();
        return false;
      }

      return false;
    } catch (e) {
      debugPrint('Error checking camera permission: $e');
      return false;
    }
  }

  /// Show permission dialog
  void _showPermissionDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Camera Permission Required'),
          content: const Text(
            'Camera access is required to take photos. Please enable camera permission in app settings.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                openAppSettings();
              },
              child: const Text('Open Settings'),
            ),
          ],
        );
      },
    );
  }

  /// Show image picker modal
  void _showImagePickerModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 8),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Choose Profile Picture',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF333333),
                ),
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: const Icon(
                  Icons.photo_library,
                  color: Color(0xFFC73480),
                  size: 28,
                ),
                title: const Text(
                  'Choose from Gallery',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
                subtitle: const Text(
                  'Select image from your device',
                  style: TextStyle(fontSize: 14),
                ),
                onTap: _pickImageFromGallery,
              ),
              ListTile(
                leading: const Icon(
                  Icons.camera_alt,
                  color: Color(0xFFC73480),
                  size: 28,
                ),
                title: const Text(
                  'Take Photo',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
                subtitle: const Text(
                  'Use your camera to take a photo',
                  style: TextStyle(fontSize: 14),
                ),
                onTap: _takePhotoWithCamera,
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  /// Show image preview modal for confirmation - Web & Mobile Compatible
  void _showImagePreviewModal(XFile image, String source) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        Offset dragOffset = Offset.zero;
        return StatefulBuilder(
          builder: (context, setInnerState) {
            // Controller untuk pan/zoom
            final TransformationController tx = TransformationController();
            bool isDragging = false;
            void onPointerSignal(PointerSignalEvent e) {
              if (e is PointerScrollEvent) {
                final matrix = tx.value.clone();
                final currentScale = matrix.getMaxScaleOnAxis();
                final delta = e.scrollDelta.dy;
                final scaleChange = delta > 0 ? 0.95 : 1.05; // zoom out / in
                final newScale = (currentScale * scaleChange).clamp(0.8, 3.0);
                final factor = newScale / currentScale;
                matrix.scale(factor);
                tx.value = matrix;
                setInnerState(() {});
              }
            }

            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: const Text('Preview Image'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Preview image to be uploaded:'),
                  const SizedBox(height: 16),
                  Container(
                    width: 220,
                    height: 220,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(110),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        ),
                      ],
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(110),
                      child: MouseRegion(
                        cursor: kIsWeb
                            ? (isDragging
                                  ? SystemMouseCursors.grabbing
                                  : SystemMouseCursors.grab)
                            : SystemMouseCursors.basic,
                        child: GestureDetector(
                          onScaleStart: (_) =>
                              setInnerState(() => isDragging = true),
                          onScaleEnd: (_) =>
                              setInnerState(() => isDragging = false),
                          child: InteractiveViewer(
                            transformationController: tx,
                            panEnabled: true,
                            scaleEnabled: true,
                            minScale: 0.8,
                            maxScale: 3.0,
                            boundaryMargin: const EdgeInsets.all(80),
                            child: kIsWeb
                                ? FutureBuilder<Uint8List>(
                                    future: image.readAsBytes(),
                                    builder: (context, snapshot) {
                                      if (snapshot.connectionState ==
                                          ConnectionState.waiting) {
                                        return Container(
                                          color: Colors.grey.shade200,
                                          child: const Center(
                                            child: CircularProgressIndicator(),
                                          ),
                                        );
                                      }
                                      if (snapshot.hasData &&
                                          snapshot.data != null) {
                                        return Image.memory(
                                          snapshot.data!,
                                          fit: BoxFit.cover,
                                          errorBuilder:
                                              (context, error, stackTrace) =>
                                                  Container(
                                                    color: Colors.grey.shade200,
                                                    child: const Icon(
                                                      Icons.image,
                                                      size: 50,
                                                      color: Colors.grey,
                                                    ),
                                                  ),
                                        );
                                      }
                                      return Container(
                                        color: Colors.grey.shade200,
                                        child: const Icon(
                                          Icons.image,
                                          size: 50,
                                          color: Colors.grey,
                                        ),
                                      );
                                    },
                                  )
                                : Image.file(
                                    File(image.path),
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (context, error, stackTrace) =>
                                            Container(
                                              color: Colors.grey.shade200,
                                              child: const Icon(
                                                Icons.image,
                                                size: 50,
                                                color: Colors.grey,
                                              ),
                                            ),
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    setState(() {
                      _selectedImage = null;
                      _hasAvatarChanges = false;
                      _isImageLoading = false;
                      _isImagePreviewLoading = false;
                      _previewImagePath = null;
                    });
                  },
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    _confirmImageSelection(image);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE91E63),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text('Use This Image'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  /// Show delete image confirmation dialog
  void _showDeleteImageConfirmDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        final isUndo = _isAvatarDeleted;
        return AlertDialog(
          title: Text(isUndo ? 'Undo Delete Photo?' : 'Delete Profile Photo?'),
          content: Text(
            isUndo
                ? 'Profile photo will be restored to its original state.'
                : 'Are you sure you want to delete your profile photo? You can still save it by clicking "Save Changes".',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                setState(() {
                  // Toggle state: mark for delete or undo delete
                  _isAvatarDeleted = !_isAvatarDeleted;
                  if (_isAvatarDeleted) {
                    // When marking delete: clear any selected preview
                    _selectedImage = null;
                    _previewImagePath = null;
                  }
                  _hasAvatarChanges = true;
                });
                _showInfoSnackBar(
                  isUndo
                      ? 'Deletion cancelled'
                      : 'Photo will be deleted after "Save Changes"',
                );
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: Text(isUndo ? 'Undo' : 'Delete'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final bool isTablet = Responsive.isTablet(context);

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.white,
      body: _buildDesktopLayout(),
    );
  }

  /// Optimized desktop layout
  Widget _buildDesktopLayout() {
    return SafeArea(
      child: Row(
        children: [
          const Sidebar(),
          Expanded(
            child: Column(
              children: [
                TopNavBar(
                  isTablet: false,
                  scaffoldKey: _scaffoldKey,
                  showMenuButton: false,
                  userData: _userData,
                  userName: _fullNameController.text.isNotEmpty
                      ? _fullNameController.text
                      : 'User',
                  userInitials: _getAvatarCircle(),
                ),
                Expanded(child: _buildAccountContent(false)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Optimized account content
  Widget _buildAccountContent(bool isTablet) {
    return Container(
      color: const Color(0xFFF5F5F5),
      padding: EdgeInsets.symmetric(
        horizontal: isTablet ? 32 : 40,
        vertical: isTablet ? 20 : 24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(bottom: isTablet ? 20 : 24),
            child: Text(
              'Account & Settings',
              style: TextStyle(
                fontSize: isTablet ? 24 : 28,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF333333),
              ),
            ),
          ),
          _isLoading
              ? const Expanded(
                  child: Center(
                    child: CircularProgressIndicator(color: Color(0xFFC73480)),
                  ),
                )
              : Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.only(bottom: isTablet ? 20 : 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildProfileInformationCard(isTablet),
                        SizedBox(height: isTablet ? 20 : 24),
                      ],
                    ),
                  ),
                ),
        ],
      ),
    );
  }

  /// Optimized profile information card
  Widget _buildProfileInformationCard(bool isTablet) {
    return Container(
      padding: EdgeInsets.all(isTablet ? 20 : 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Profile Information',
            style: TextStyle(
              fontSize: isTablet ? 18 : 20,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF333333),
            ),
          ),
          const SizedBox(height: 24),

          // Optimized avatar section
          Row(
            children: [
              Stack(
                children: [
                  // Show logic priority: deleted → preview → current
                  _isAvatarDeleted
                      ? ProfileImageBuilder.accountSettings(
                          radius: isTablet ? 45 : 50,
                          imagePath: null,
                          fallbackInitials: _getAvatarCircle(),
                          backgroundColor: const Color(0xFFE91E63),
                          onTap: _isSaving ? null : _showImagePickerModal,
                        )
                      : _selectedImage != null && _previewImagePath != null
                      ? _buildPreviewAvatar(isTablet)
                      : ProfileImageBuilder.accountSettings(
                          radius: isTablet ? 45 : 50,
                          imagePath: currentProfileImage,
                          fallbackInitials: _getAvatarCircle(),
                          backgroundColor: const Color(0xFFE91E63),
                          onTap: _isSaving ? null : _showImagePickerModal,
                        ),
                  // Show loading indicator when processing image
                  if (_isImagePreviewLoading)
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.5),
                          shape: BoxShape.circle,
                        ),
                        child: const Center(
                          child: SizedBox(
                            height: 24,
                            width: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          ),
                        ),
                      ),
                    ),
                  // Show saving indicator when uploading to database
                  if (_isSaving && _hasAvatarChanges)
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.5),
                          shape: BoxShape.circle,
                        ),
                        child: const Center(
                          child: SizedBox(
                            height: 24,
                            width: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ElevatedButton.icon(
                    onPressed: (_isSaving || _isImagePreviewLoading)
                        ? null
                        : _showImagePickerModal,
                    icon: (_isSaving || _isImagePreviewLoading)
                        ? const SizedBox(
                            height: 14,
                            width: 14,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 1.5,
                            ),
                          )
                        : const Icon(
                            Icons.camera_alt,
                            color: Colors.white,
                            size: 16,
                          ),
                    label: Text(
                      _isSaving
                          ? 'Saving...'
                          : _isImagePreviewLoading
                          ? 'Processing...'
                          : 'Change Photo',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE91E63),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      elevation: 2,
                    ),
                  ),
                  if ((hasProfileImage || _isAvatarDeleted) && !_isImageLoading)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: TextButton.icon(
                        onPressed: _isSaving
                            ? null
                            : _showDeleteImageConfirmDialog,
                        icon: const Icon(
                          Icons.delete,
                          color: Colors.red,
                          size: 14,
                        ),
                        label: Text(
                          _isAvatarDeleted ? 'Undo Delete' : 'Delete Photo',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.red,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 32),

          // Optimized form fields
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildFormField('Full Name', _fullNameController),
                    const SizedBox(height: 20),
                    _buildFormField('Email', _emailController),
                    const SizedBox(height: 20),
                    _buildDropdownFieldOutlet(),
                  ],
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildFormField(
                      'Employee ID',
                      _employeeIdController,
                      enabled: false,
                    ),
                    const SizedBox(height: 20),
                    _buildFormField('Phone Number', _phoneController),
                    const SizedBox(height: 20),
                    _buildDropdownFieldPosition(),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 32),

          // Action buttons row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Change Password Button
              ElevatedButton.icon(
                onPressed: _isSaving ? null : () {
                  setState(() {
                    _showChangePasswordForm = !_showChangePasswordForm;
                  });
                },
                icon: const Icon(Icons.lock, size: 18),
                label: const Text('Change Password'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey[600],
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),

              // Save Changes Button
              ElevatedButton(
              onPressed: _isSaving ? null : _updateProfile,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE91E63),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                minimumSize: const Size(
                  120,
                  44,
                ), // Ensure consistent button size
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: _isSaving
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Saving...',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.save, size: 18),
                        const SizedBox(width: 8),
                        const Text('Save Changes'),
                        if (_hasChanges || _hasAvatarChanges)
                          Container(
                            margin: const EdgeInsets.only(left: 8),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.orange,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Text(
                              '•',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    ),
              ),
            ],
          ),

          // Show change password form if toggled
          if (_showChangePasswordForm) ...[
            const SizedBox(height: 24),
            _buildChangePasswordForm(),
          ],
        ],
      ),
    );
  }

  @override
  void dispose() {
    disposeProfileImageListener();
    _debounceTimer?.cancel();
    _fullNameController.dispose();
    _employeeIdController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    UserService.dispose();
    super.dispose();
  }
}
