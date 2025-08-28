import 'package:flutter/material.dart';
import 'package:haus/services/profile_service.dart';
import 'dart:io';
import 'dart:async';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../widgets/top_nav_bar.dart';
import '../../../widgets/sidebar.dart';
import '../../../utils/responsive.dart';
import '../../../services/user_service.dart';
import '../../../widgets/profile_widget.dart';
import '../../../services/dropdown_service.dart';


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

  // Optimized state management
  bool _isSaving = false;
  bool _isLoading = true;
  bool _isImageLoading = false;
  Map<String, dynamic>? _userData;
  bool _hasChanges = false;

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
  bool _hasAvatarChanges = false; // Track if avatar has been changed
  bool _isAvatarDeleted = false; // Track if avatar was deleted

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
      // Removed auto-save functionality - user must click "Save Changes" button
    }
  }

  /// Enhanced initial data loading with optimized timeout and retry mechanism
  Future<void> _loadInitialData() async {
    setState(() => _isLoading = true);

    try {
      // Load data in parallel with optimized timeout
      await Future.wait([
        _loadUserData(),
        _loadDropdownData(),
      ]).timeout(const Duration(seconds: 8), onTimeout: () {
        throw TimeoutException('Data loading timeout');
      });
    } catch (e) {
      debugPrint('Error loading initial data: $e');
      if (mounted) {
        if (e is TimeoutException) {
          _showErrorSnackBar('Koneksi lambat. Silakan refresh halaman.');
        } else {
          _showErrorSnackBar('Gagal memuat data. Silakan coba lagi.');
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
            _positionOptions = List<Map<String, dynamic>>.from(results[0]['data']);
          }
          if (results[1]['success']) {
            _outletOptions = List<Map<String, dynamic>>.from(results[1]['data']);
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
      final result = await UserService.getCurrentUser()
          .timeout(const Duration(seconds: 6));

      if (result['success'] && mounted) {
        final userData = result['data'];

        setState(() {
          _userData = userData;
          _fullNameController.text = userData['full_name']?.toString() ?? '';
          _employeeIdController.text = userData['employee_id']?.toString() ?? '';
          _emailController.text = userData['email']?.toString() ?? '';
          _phoneController.text = userData['phone']?.toString() ?? '';

          _selectedOutletId = userData['store_location']?['store_location_id']?.toString();
          _selectedPositionId = userData['position']?['position_id']?.toString();
          _selectedAreaId = userData['area']?['area_id']?.toString();
        });

        // Load profile image efficiently
        _loadProfileImage(userData);
      } else if (mounted) {
        if (result['retry'] == true) {
          _showErrorSnackBar('Koneksi lambat. Silakan coba lagi.');
        } else {
          _showErrorSnackBar('Gagal memuat data user: ${result['message'] ?? 'Unknown error'}');
        }
      }
    } catch (e) {
      debugPrint('Error loading user data: $e');
      if (mounted) {
        if (e is TimeoutException) {
          _showErrorSnackBar('Koneksi timeout. Silakan refresh.');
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
  void _processSelectedImage(XFile image, String source) {
    if (!mounted) return;

    setState(() {
      _isImageLoading = true;
      _selectedImage = image;
      _hasAvatarChanges = true;
      _isAvatarDeleted = false; // Reset deletion status when new image is selected
    });

    // Show preview immediately without uploading to database
    _showImagePreviewModal(image, source);
  }

  /// Confirm image selection and prepare for saving
  void _confirmImageSelection(XFile image) {
    setState(() {
      _selectedImage = image;
      _hasAvatarChanges = true;
      _isAvatarDeleted = false;
      _isImageLoading = false;
    });

    // Show success message
    _showSuccessSnackBar('Gambar dipilih! Klik "Save Changes" untuk menyimpan perubahan.');
    
    // Close image picker modal if open
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }

  /// Upload image to server without saving to database yet
  Future<void> _uploadImageToServer() async {
    if (_selectedImage == null) return;

    setState(() => _isSaving = true);

    // Optimized retry mechanism for image upload
    int retryCount = 0;
    const maxRetries = 1; // Only retry once for image upload
    const baseTimeout = Duration(seconds: 20);

    while (retryCount <= maxRetries) {
      try {
        final timeout = Duration(seconds: baseTimeout.inSeconds * (retryCount + 1));
        
        final result = await UserService.updateProfileImage(_selectedImage)
            .timeout(timeout);

        if (result['success'] && mounted) {
          _showSuccessSnackBar('Foto berhasil diupload! Klik "Save Changes" untuk menyimpan.');

        if (result['data'] != null && result['data']['photo_profile'] != null) {
          final newImagePath = result['data']['photo_profile'];
          final newImageUrl = UserService.getProfileImageUrl(newImagePath);

          setState(() {
            _imageUrl = newImageUrl;
              _selectedImage = null;
              _isImageLoading = false;
          });

            // Update local preview but don't save to database yet
          updateProfileImage(newImagePath);
            
            // Close modal automatically after successful upload
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            }
          }
          break;
        } else if (mounted) {
          _showErrorSnackBar(result['message'] ?? 'Gagal mengupload foto');
          break;
        }
      } catch (e) {
        debugPrint('Exception during upload (attempt ${retryCount + 1}): $e');
        
        if (e is TimeoutException) {
          retryCount++;
          if (retryCount <= maxRetries) {
            if (mounted) {
              _showInfoSnackBar('Upload lambat, mencoba lagi...', duration: 1);
            }
            await Future.delayed(Duration(milliseconds: 1000 * retryCount));
            continue;
      } else {
            if (mounted) {
              _showErrorSnackBar('Upload timeout. Silakan coba lagi.');
            }
          }
        } else {
          if (mounted) {
            _showErrorSnackBar('Error mengupload gambar: $e');
          }
        }
        break;
      }
    }

    if (mounted) {
      setState(() => _isSaving = false);
    }
  }

    /// Enhanced profile update with optimized timeout and retry mechanism
  Future<void> _updateProfile() async {
    if (_isSaving) return;

    // Check if there are any changes to save
    bool hasTextChanges = _fullNameController.text.trim() != (_userData?['full_name']?.toString() ?? '') ||
                         _emailController.text.trim() != (_userData?['email']?.toString() ?? '') ||
                         _phoneController.text.trim() != (_userData?['phone']?.toString() ?? '');
    
    bool hasImageChanges = _imageUrl != null && _imageUrl != UserService.getProfileImageUrl(_userData?['photo_profile']?.toString() ?? '');
    
    if (!hasTextChanges && !hasImageChanges) {
      _showInfoSnackBar('Tidak ada perubahan untuk disimpan');
      return;
    }

    // Validate input before sending
    if (_fullNameController.text.trim().isEmpty) {
      _showErrorSnackBar('Nama lengkap tidak boleh kosong');
      return;
    }

    if (_emailController.text.trim().isEmpty) {
      _showErrorSnackBar('Email tidak boleh kosong');
      return;
    }

    setState(() {
      _isSaving = true;
    });

    // Optimized retry mechanism with exponential backoff
    int retryCount = 0;
    const maxRetries = 2;
    const baseTimeout = Duration(seconds: 5);

    while (retryCount <= maxRetries) {
      try {
        final timeout = Duration(seconds: baseTimeout.inSeconds * (retryCount + 1));
        
        final result = await UserService.updateProfile(
          fullName: _fullNameController.text.trim(),
          email: _emailController.text.trim(),
          phone: _phoneController.text.trim(),
          positionId: _selectedPositionId,
          storeLocationId: _selectedOutletId,
          areaId: _selectedAreaId,
        ).timeout(timeout);

        if (result['success'] && mounted) {
          _showSuccessSnackBar('Profile berhasil disimpan ke database');
          
          // Update local user data
          _updateLocalUserData();
          
          // If there was an image change, notify other components
          if (hasImageChanges) {
            ProfileImageManager().refreshProfileImage();
          }
          
          // Reset changes flag
          _hasChanges = false;
          break;
        } else if (mounted) {
          _showErrorSnackBar(result['message'] ?? 'Gagal menyimpan profile');
          break;
        }
      } catch (e) {
        debugPrint('Error updating profile (attempt ${retryCount + 1}): $e');
        
        if (e is TimeoutException) {
          retryCount++;
          if (retryCount <= maxRetries) {
            if (mounted) {
              _showInfoSnackBar('Mencoba lagi... (${retryCount}/${maxRetries})', duration: 1);
            }
            await Future.delayed(Duration(milliseconds: 500 * retryCount));
            continue;
        } else {
            if (mounted) {
              _showErrorSnackBar('Koneksi lambat. Silakan coba lagi.');
            }
          }
        } else {
          if (mounted) {
            _showErrorSnackBar('Error menyimpan profile: $e');
          }
        }
        break;
      }
    }

    if (mounted) {
      setState(() => _isSaving = false);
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

    if (_userData != null && _userData!['full_name'] != null) {
      final fullName = _userData!['full_name'].toString().trim();
      if (fullName.isNotEmpty) {
        final nameParts = fullName.split(' ').where((p) => p.isNotEmpty).toList();
        if (nameParts.length > 1) {
          _cachedAvatarCircle = '${nameParts[0][0]}${nameParts[1][0]}'.toUpperCase();
        } else if (nameParts.isNotEmpty && nameParts[0].isNotEmpty) {
          _cachedAvatarCircle = nameParts[0][0].toUpperCase();
        }
      }
    }

    if (_cachedAvatarCircle == null && _fullNameController.text.trim().isNotEmpty) {
      final nameParts = _fullNameController.text.trim().split(' ').where((p) => p.isNotEmpty).toList();
      if (nameParts.length > 1) {
        _cachedAvatarCircle = '${nameParts[0][0]}${nameParts[1][0]}'.toUpperCase();
      } else if (nameParts.isNotEmpty && nameParts[0].isNotEmpty) {
        _cachedAvatarCircle = nameParts[0][0].toUpperCase();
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
          items: _outletOptions.map((outlet) => DropdownMenuItem<String>(
                  value: outlet['store_location_id'] as String,
                  child: Text(outlet['store_name'] as String),
          )).toList(),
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
          items: _positionOptions.map((position) => DropdownMenuItem<String>(
                  value: position['position_id'] as String,
                  child: Text(position['position_name'] as String),
          )).toList(),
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
          label: 'Tutup',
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

  /// Mark image for deletion (requires Save Changes to confirm)
  void _markImageForDeletion() {
    setState(() {
      _isAvatarDeleted = true;
      _hasAvatarChanges = true;
      _selectedImage = null;
    });
    _showSuccessSnackBar('Avatar akan dihapus! Klik "Save Changes" untuk mengkonfirmasi.');
  }

  /// Reset avatar changes
  void _resetAvatarChanges() {
    setState(() {
      _hasAvatarChanges = false;
      _isAvatarDeleted = false;
      _selectedImage = null;
    });
    _showInfoSnackBar('Perubahan avatar dibatalkan.');
  }

  /// Save all changes (avatar and form data)
  Future<void> _saveChanges() async {
    if (!mounted) return;

    setState(() => _isSaving = true);

    try {
      // Handle avatar changes first if any
      if (_hasAvatarChanges) {
        await _handleAvatarChanges();
      }

      // Handle form changes if any
      if (_hasChanges) {
        await _handleFormChanges();
      }

      // Reload user data to ensure consistency
      await _loadInitialData();

      // Reset all change tracking
      setState(() {
        _hasAvatarChanges = false;
        _isAvatarDeleted = false;
        _selectedImage = null;
        _hasChanges = false;
      });

      _showSuccessSnackBar('Semua perubahan berhasil disimpan!');
    } catch (e) {
      _showErrorSnackBar('Error menyimpan perubahan: $e');
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  /// Handle avatar changes (delete or update)
  Future<void> _handleAvatarChanges() async {
    try {
      if (_isAvatarDeleted) {
        // Delete avatar
        final result = await UserService.deleteProfileImage();
        if (!result['success']) {
          throw Exception(result['message'] ?? 'Gagal menghapus avatar');
        }
      } else if (_selectedImage != null) {
        // Update avatar
        final result = await UserService.updateProfileImage(_selectedImage);
        if (!result['success']) {
          throw Exception(result['message'] ?? 'Gagal mengupdate avatar');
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
        fullName: _fullNameController.text,
        email: _emailController.text,
        phone: _phoneController.text,
      );
      if (!result['success']) {
        throw Exception(result['message'] ?? 'Gagal mengupdate data');
      }
    } catch (e) {
      rethrow;
    }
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

  /// Optimized image picker modal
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

  /// Optimized delete image dialog
  void _showDeleteImageDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Profile Image'),
          content: const Text(
            'Are you sure you want to delete your profile image? This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _deleteProfileImage();
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  /// Optimized profile image deletion
  Future<void> _deleteProfileImage() async {
    try {
      setState(() => _isImageLoading = true);

      final result = await UserService.deleteProfileImage();

      if (result['success'] && mounted) {
        _showSuccessSnackBar('Profile image deleted successfully');

        setState(() {
          _imageUrl = null;
          _selectedImage = null;
          _isImageLoading = false;
        });
        updateProfileImage(null);

        await _loadUserData();
      } else if (mounted) {
        _showErrorSnackBar(result['message'] ?? 'Failed to delete profile image');
      }
    } catch (e) {
      debugPrint('Exception during deletion: $e');
      if (mounted) {
        _showErrorSnackBar('Error deleting image: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isImageLoading = false);
      }
    }
  }

  /// Show image preview modal for confirmation - Web & Mobile Compatible
  void _showImagePreviewModal(XFile image, String source) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Preview Image'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Preview gambar yang akan diupload:'),
              const SizedBox(height: 16),
              Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(100),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(100),
                  child: kIsWeb 
                    ? FutureBuilder<Uint8List>(
                        future: image.readAsBytes(),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState == ConnectionState.waiting) {
                            return Container(
                              color: Colors.grey.shade200,
                              child: const Center(
                                child: CircularProgressIndicator(),
                              ),
                            );
                          }
                          if (snapshot.hasData && snapshot.data != null) {
                            return Image.memory(
                              snapshot.data!,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  color: Colors.grey.shade200,
                                  child: const Icon(Icons.image, size: 50, color: Colors.grey),
                                );
                              },
                            );
                          }
                          return Container(
                            color: Colors.grey.shade200,
                            child: const Icon(Icons.image, size: 50, color: Colors.grey),
                          );
                        },
                      )
                    : Image.file(
                        File(image.path),
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.grey.shade200,
                            child: const Icon(Icons.image, size: 50, color: Colors.grey),
                          );
                        },
                      ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Gambar akan disimpan setelah Anda mengklik "Save Changes"',
                style: TextStyle(fontSize: 12, color: Colors.grey),
                textAlign: TextAlign.center,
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
                backgroundColor: const Color(0xFFC73480),
                foregroundColor: Colors.white,
              ),
              child: const Text('Use This Image'),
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
                  ProfileImageBuilder.accountSettings(
                    radius: isTablet ? 45 : 50,
                    imagePath: currentProfileImage,
                    fallbackInitials: _getAvatarCircle(),
                    backgroundColor: const Color(0xFFC73480),
                    onTap: _isSaving ? null : _showImagePickerModal,
                  ),
                  if (_isSaving && _selectedImage != null)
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
                    onPressed: _isSaving ? null : _showImagePickerModal,
                     icon: _isSaving 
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
                      _isSaving ? 'Uploading...' : 'Change Photo',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFC73480),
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
                  if (hasProfileImage && !_isImageLoading)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: TextButton.icon(
                        onPressed: _isImageLoading ? null : _showDeleteImageDialog,
                        icon: const Icon(
                          Icons.delete,
                          color: Colors.red,
                          size: 14,
                        ),
                        label: const Text(
                          'Delete Photo',
                          style: TextStyle(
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
          
                     // Optimized save button with change indicator
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton(
              onPressed: _isSaving ? null : _updateProfile,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFC73480),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                       minimumSize: const Size(120, 44), // Ensure consistent button size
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
                          if (_hasChanges || (_imageUrl != null && _imageUrl != UserService.getProfileImageUrl(_userData?['photo_profile']?.toString() ?? '')))
                            Container(
                              margin: const EdgeInsets.only(left: 8),
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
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
          ),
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
    UserService.dispose();
    super.dispose();
  }
}
