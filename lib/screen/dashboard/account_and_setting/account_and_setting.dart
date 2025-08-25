import 'package:flutter/material.dart';
import 'package:haus/services/profile_service.dart';
import 'dart:io';
import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../widgets/top_nav_bar.dart';
import '../../../widgets/sidebar.dart';
import '../../../widgets/mobile_drawer.dart';
import '../../../utils/responsive.dart';
import '../../../services/user_service.dart';
import '../../../widgets/profile_widget.dart';
import '../../../services/dropdown_service.dart';


class AccountSettingsPage extends StatefulWidget {
  const AccountSettingsPage({super.key});

  @override
  State<AccountSettingsPage> createState() => _AccountSettingsPageState();
}

class _AccountSettingsPageState extends State<AccountSettingsPage> with ProfileImageListenerMixin {
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _employeeIdController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  bool _isSaving = false;
  bool _isLoading = true;
  bool _isImageLoading = false;
  Map<String, dynamic>? _userData;

  // Data untuk dropdown dari backend
  List<Map<String, dynamic>> _outletOptions = [];
  List<Map<String, dynamic>> _positionOptions = [];
  String? _selectedOutletId;
  String? _selectedPositionId;
  String? _selectedAreaId;

  // Image picker variables
  dynamic _selectedImage; // File for native, Uint8List for web
  String? _imageUrl;
  final ImagePicker _imagePicker = ImagePicker();
  
  bool get hasProfileImage => _imageUrl != null && _imageUrl!.isNotEmpty;

  @override
  void initState() {
    super.initState();
    initProfileImageListener(() {
      // Trigger rebuild when profile image changes
      if (mounted) {
        setState(() {});
      }
    });
    _loadInitialData();
  }



  Future<void> _loadInitialData() async {
    setState(() => _isLoading = true);
    
    await Future.wait([
      _loadUserData(),
      _loadDropdownData(),
    ]);
    
    setState(() => _isLoading = false);
  }

  Future<void> _loadDropdownData() async {
    // Load positions
    final positionsResult = await DropdownService.getPositions();
    if (positionsResult['success']) {
      setState(() {
        _positionOptions = List<Map<String, dynamic>>.from(positionsResult['data']);
      });
    }

    // Load store locations
    final storeLocationsResult = await DropdownService.getStoreLocations();
    if (storeLocationsResult['success']) {
      setState(() {
        _outletOptions = List<Map<String, dynamic>>.from(storeLocationsResult['data']);
      });
    }
  }

  Future<void> _loadUserData() async {
    try {
      final result = await UserService.getCurrentUser();
      print('User data result: $result'); // Debug log
      
      if (result['success']) {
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
        
        // Load existing profile image if available
        final imagePath = userData['photo_profile']?.toString();
        if (imagePath != null && imagePath.isNotEmpty) {
          final imageUrl = UserService.getProfileImageUrl(imagePath);
          setState(() {
            _imageUrl = imageUrl;
          });
          updateProfileImage(imageUrl); // Update mixin state
          print('Profile image loaded: $_imageUrl');
        } else {
          setState(() {
            _imageUrl = null;
          });
          updateProfileImage(null); // Update mixin state
          print('No profile image found');
        }
      } else {
        // Handle error case
        print('Failed to load user data: ${result['message']}');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Gagal memuat data user: ${result['message'] ?? 'Unknown error'}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      print('Error loading user data: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _pickImageFromGallery() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 80,
      );
      
      if (image != null) {
        print('Image selected from gallery: ${image.name}');
        
        // Convert to platform-appropriate format
        dynamic platformImage;
        if (kIsWeb) {
          platformImage = await image.readAsBytes();
        } else {
          platformImage = File(image.path);
        }
        
        setState(() {
          _selectedImage = platformImage;
        });
        
        print('Image converted for platform: ${kIsWeb ? "Web" : "Native"}');
        
        Navigator.pop(context); // Close modal
        
        // Show success message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Image selected! Uploading...'),
              duration: Duration(seconds: 2),
            ),
          );
        }
        
        // Automatically upload the image
        await _updateProfileImage();
      }
    } catch (e) {
      print('Error picking image from gallery: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error picking image: $e')),
        );
      }
    }
  }

  Future<void> _takePhotoWithCamera() async {
    try {
      print('Opening camera...');
      
      // Close the modal first to avoid conflicts
      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      }
      
      // Check camera permission first
      bool hasPermission = await _checkCameraPermission();
      if (!hasPermission) {
        print('Camera permission not granted');
        return;
      }
      
      // Add a small delay to ensure modal is closed before opening camera
      await Future.delayed(const Duration(milliseconds: 300));
      
      // Show loading indicator
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Opening camera...'),
            duration: Duration(seconds: 1),
          ),
        );
      }
      
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 80,
        preferredCameraDevice: CameraDevice.front,
      );
      
      if (image != null) {
        print('Photo taken: ${image.name}');
        
        // Convert to platform-appropriate format
        dynamic platformImage;
        if (kIsWeb) {
          platformImage = await image.readAsBytes();
        } else {
          platformImage = File(image.path);
        }
        
        setState(() {
          _selectedImage = platformImage;
        });
        
        print('Photo converted for platform: ${kIsWeb ? "Web" : "Native"}');
        
        // Show success message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Photo taken successfully! Uploading...'),
              duration: Duration(seconds: 2),
            ),
          );
        }
        
        // Automatically upload the image
        await _updateProfileImage();
      } else {
        print('No photo taken - user cancelled');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('No photo taken'),
              duration: Duration(seconds: 1),
            ),
          );
        }
      }
    } catch (e) {
      print('Error taking photo: $e');
      String errorMessage = 'Error taking photo';
      
      // Provide more specific error messages
      if (e.toString().contains('permission')) {
        errorMessage = 'Camera permission denied. Please enable camera access in settings.';
      } else if (e.toString().contains('camera')) {
        errorMessage = 'Camera error: $e';
      } else {
        errorMessage = 'Error taking photo: $e';
      }
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            duration: const Duration(seconds: 5),
            action: SnackBarAction(
              label: 'OK',
              onPressed: () {},
            ),
          ),
        );
      }
    }
  }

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
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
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
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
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

  // Method to update profile image
  Future<void> _updateProfileImage() async {
    if (_selectedImage == null) return;

    setState(() => _isSaving = true);

    try {
      print('Starting image upload...');
      print('Platform: ${kIsWeb ? "Web" : "Native"}');
      print('Image type: ${_selectedImage.runtimeType}');
      
      final result = await UserService.updateProfileImage(_selectedImage);

      if (result['success']) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile image updated successfully')),
        );
        
        // Update the image URL from the response and clear selected image
        if (result['data'] != null && result['data']['photo_profile'] != null) {
          final newImagePath = result['data']['photo_profile'];
          final newImageUrl = UserService.getProfileImageUrl(newImagePath);
          
          print('Image upload successful!');
          print('New image path from backend: $newImagePath');
          print('Constructed new image URL: $newImageUrl');
          
          // Immediately update state to show the image
          setState(() {
            _imageUrl = newImageUrl;
            _selectedImage = null; // Clear the selected image to show uploaded image
            _isImageLoading = false; // Ensure loading state is false
          });
          
          // Update mixin state with the new image path (not URL)
          updateProfileImage(newImagePath);
          print('Image state updated - should now display image instead of initials');
          
          // Force refresh the ProfileImageManager to notify all listeners
          await ProfileImageManager().refreshProfileImage();
          print('ProfileImageManager refreshed to notify all components');
        }
        
        // Reload user data to get the updated profile image
        await _loadUserData();
      } else {
        print('Upload failed: ${result['message']}');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message'] ?? 'Failed to update profile image')),
        );
      }
    } catch (e) {
      print('Exception during upload: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error uploading image: $e')),
      );
    } finally {
      setState(() => _isSaving = false);
    }
  }

  // Method to delete profile image
  Future<void> _deleteProfileImage() async {
    try {
      setState(() => _isImageLoading = true);
      
      final result = await UserService.deleteProfileImage();
      
      if (result['success']) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile image deleted successfully')),
        );
        
        setState(() {
          _imageUrl = null;
          _selectedImage = null;
          _isImageLoading = false;
        });
        updateProfileImage(null); // Update mixin state
        
        // Reload user data
        await _loadUserData();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message'] ?? 'Failed to delete profile image')),
        );
      }
    } catch (e) {
      print('Exception during deletion: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error deleting image: $e')),
      );
    } finally {
      setState(() => _isImageLoading = false);
    }
  }

  // Show confirmation dialog for deleting profile image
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
              style: TextButton.styleFrom(
                foregroundColor: Colors.red,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  // Helper method to check and request camera permissions
  Future<bool> _checkCameraPermission() async {
    if (kIsWeb) {
      // Web doesn't need camera permission
      return true;
    }
    
    try {
      // Check current permission status
      PermissionStatus status = await Permission.camera.status;
      
      if (status.isGranted) {
        print('Camera permission already granted');
        return true;
      }
      
      if (status.isDenied) {
        print('Camera permission denied, requesting...');
        status = await Permission.camera.request();
        
        if (status.isGranted) {
          print('Camera permission granted after request');
          return true;
        } else {
          print('Camera permission denied after request');
          return false;
        }
      }
      
      if (status.isPermanentlyDenied) {
        print('Camera permission permanently denied');
        // Show dialog to open app settings
        _showPermissionDialog();
        return false;
      }
      
      return false;
    } catch (e) {
      print('Error checking camera permission: $e');
      return false;
    }
  }

  // Show dialog to open app settings for camera permission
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

  String _getAvatarCircle() {
    // If we have user data, use the full name
    if (_userData != null && _userData!['full_name'] != null) {
      final fullName = _userData!['full_name'].toString().trim();
      if (fullName.isNotEmpty) {
        final nameParts = fullName
            .split(' ')
            .where((p) => p.isNotEmpty)
            .toList();
        if (nameParts.length > 1) {
          return '${nameParts[0][0]}${nameParts[1][0]}'.toUpperCase();
        } else if (nameParts.isNotEmpty && nameParts[0].isNotEmpty) {
          return nameParts[0][0].toUpperCase();
        }
      }
    }
    
    // Fallback to controller text if available
    if (_fullNameController.text.trim().isNotEmpty) {
      final nameParts = _fullNameController.text
          .trim()
          .split(' ')
          .where((p) => p.isNotEmpty)
          .toList();
      if (nameParts.length > 1) {
        return '${nameParts[0][0]}${nameParts[1][0]}'.toUpperCase();
      } else if (nameParts.isNotEmpty && nameParts[0].isNotEmpty) {
        return nameParts[0][0].toUpperCase();
      }
    }
    
    // Default fallback
    return 'U';
  }



  Future<void> _updateProfile() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);

    final result = await UserService.updateProfile(
      fullName: _fullNameController.text,
      email: _emailController.text,
      phone: _phoneController.text,
      positionId: _selectedPositionId,
      storeLocationId: _selectedOutletId,
      areaId: _selectedAreaId,
    );

    if (result['success']) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully')),
      );
      await _loadUserData();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'] ?? 'Failed to update profile')),
      );
    }

    setState(() => _isSaving = false);
  }

  Widget _buildProfileInformationCard(bool isMobile, bool isTablet) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 24),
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
              fontSize: isMobile ? 18 : 20,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF333333),
            ),
          ),
          const SizedBox(height: 24),
          
          // Avatar Circle and CTA Button
          Row(
            children: [
              Stack(
                children: [
                  ProfileImageBuilder.accountSettings(
                    radius: isMobile ? 40 : 50,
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
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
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
                    icon: const Icon(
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
          if (isMobile)
            Column(
              children: [
                _buildFormField('Full Name', _fullNameController),
                const SizedBox(height: 16),
                _buildFormField(
                  'Employee ID',
                  _employeeIdController,
                  enabled: false,
                ),
                const SizedBox(height: 16),
                _buildFormField('Email', _emailController),
                const SizedBox(height: 16),
                _buildFormField('Phone Number', _phoneController),
                const SizedBox(height: 16),
                _buildDropdownFieldOutlet(),
                const SizedBox(height: 16),
                _buildDropdownFieldPosition(),
              ],
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left Column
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
                // Right Column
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
          Align(
            alignment: isMobile ? Alignment.center : Alignment.centerRight,
            child: SizedBox(
              width: isMobile ? double.infinity : null,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _updateProfile,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFC73480),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: _isSaving
                    ? const SizedBox(
                        height: 48,
                        width: 48,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text('Save Changes'),
              ),
            ),
          ),
        ],
      ),
    );
  }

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

  @override
  Widget build(BuildContext context) {
    final bool isMobile = Responsive.isMobile(context);
    final bool isTablet = Responsive.isTablet(context);

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: isMobile ? const Color(0xFFF8FAFC) : Colors.white,
      drawer: isMobile || isTablet ? const MobileDrawer() : null,
      body: Responsive(
        mobile: _buildMobileLayout(),
        tablet: _buildTabletLayout(),
        desktop: _buildDesktopLayout(),
      ),
    );
  }

  Widget _buildMobileLayout() {
    return SafeArea(
      child: Column(
        children: [
          TopNavBar(
            isMobile: true,
            scaffoldKey: _scaffoldKey,
            showMenuButton: true,
            userData: _userData,
            userName: _fullNameController.text.isNotEmpty
                ? _fullNameController.text
                : 'User',
            userInitials: _getAvatarCircle(),
          ),
          Expanded(child: _buildAccountContent(true, false)),
        ],
      ),
    );
  }

  Widget _buildTabletLayout() {
    return SafeArea(
      child: Column(
        children: [
          TopNavBar(
            isMobile: false,
            scaffoldKey: _scaffoldKey,
            showMenuButton: true,
            userData: _userData,
            userName: _fullNameController.text.isNotEmpty
                ? _fullNameController.text
                : 'User',
            userInitials: _getAvatarCircle(),
          ),
          Expanded(child: _buildAccountContent(false, true)),
        ],
      ),
    );
  }

  Widget _buildDesktopLayout() {
    return SafeArea(
      child: Row(
        children: [
          const Sidebar(),
          Expanded(
            child: Column(
              children: [
                TopNavBar(
                  isMobile: false,
                  scaffoldKey: _scaffoldKey,
                  showMenuButton: false,
                  userData: _userData,
                  userName: _fullNameController.text.isNotEmpty
                      ? _fullNameController.text
                      : 'User',
                  userInitials: _getAvatarCircle(),
                ),
                Expanded(child: _buildAccountContent(false, false)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountContent(bool isMobile, bool isTablet) {
    return Container(
      color: const Color(0xFFF5F5F5),
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 20 : (isTablet ? 32 : 40),
        vertical: isMobile ? 16 : (isTablet ? 20 : 24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(
              bottom: isMobile ? 16 : (isTablet ? 20 : 24),
            ),
            child: Text(
              'Account & Settings',
              style: TextStyle(
                fontSize: isMobile ? 22 : (isTablet ? 24 : 28),
                fontWeight: FontWeight.bold,
                color: const Color(0xFF333333),
              ),
            ),
          ),
          _isLoading 
              ? const Expanded(
                  child: Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFFC73480),
                    ),
                  ),
                )
              : Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.only(
                      bottom: isMobile ? 16 : (isTablet ? 20 : 24),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildProfileInformationCard(isMobile, isTablet),
                        SizedBox(height: isMobile ? 16 : (isTablet ? 20 : 24)),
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
    _fullNameController.dispose();
    _employeeIdController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }
}
