import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../../../widgets/dashboard/top_nav_bar.dart';
import '../../../widgets/dashboard/sidebar.dart';
import '../../../widgets/dashboard/mobile_drawer.dart';
import '../../../utils/responsive.dart';
import '../../../services/user_service.dart';
import '../../../services/dropdown_service.dart';

class AccountSettingsPage extends StatefulWidget {
  const AccountSettingsPage({super.key});

  @override
  State<AccountSettingsPage> createState() => _AccountSettingsPageState();
}

class _AccountSettingsPageState extends State<AccountSettingsPage> {
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _employeeIdController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  bool _isSaving = false;
  bool _isLoading = true;
  Map<String, dynamic>? _userData;

  // Data untuk dropdown dari backend
  List<Map<String, dynamic>> _outletOptions = [];
  List<Map<String, dynamic>> _positionOptions = [];
  String? _selectedOutletId;
  String? _selectedPositionId;
  String? _selectedAreaId;

  // Image picker variables
  File? _selectedImage;
  String? _imageUrl;
  final ImagePicker _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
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
    final result = await UserService.getCurrentUser();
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
        
        // Load existing profile image if available
        _imageUrl = userData['profile_image']?.toString();
      });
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
        setState(() {
          _selectedImage = File(image.path);
        });
        Navigator.pop(context); // Close modal
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error picking image: $e')),
      );
    }
  }

  Future<void> _takePhotoWithCamera() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 80,
      );
      
      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
        });
        Navigator.pop(context); // Close modal
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error taking photo: $e')),
      );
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
      profileImage: _selectedImage, // Add this parameter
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

  @override
  void dispose() {
    _fullNameController.dispose();
    _employeeIdController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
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
          Row(
            children: [
              Stack(
                children: [
                  CircleAvatar(
                    radius: isMobile ? 40 : 50,
                    backgroundColor: const Color(0xFFC73480),
                    backgroundImage: _selectedImage != null
                        ? FileImage(_selectedImage!)
                        : (_imageUrl != null ? NetworkImage(_imageUrl!) as ImageProvider : null),
                    child: _selectedImage == null && _imageUrl == null
                        ? Text(
                            _getAvatarCircle(),
                            style: TextStyle(
                              fontSize: isMobile ? 24 : 30,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          )
                        : null,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: GestureDetector(
                      onTap: _showImagePickerModal,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFC73480),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Icon(
                          Icons.camera_alt,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 16),
              Text(
                'Profile Picture',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                  fontStyle: FontStyle.italic,
                ),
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

  String _getAvatarCircle() {
    if (_fullNameController.text.trim().isEmpty) {
      return 'U';
    }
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
    return 'U';
  }

  @override
  Widget build(BuildContext context) {
    final bool isMobile = Responsive.isMobile(context);
    final bool isTablet = Responsive.isTablet(context);

    if (_isLoading) {
      return Scaffold(
        backgroundColor: isMobile ? const Color(0xFFF8FAFC) : Colors.white,
        body: const Center(
          child: CircularProgressIndicator(
            color: Color(0xFFC73480),
          ),
        ),
      );
    }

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
                : 'John Doe',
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
                : 'John Doe',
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
                      : 'John Doe',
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: Text(
              'Account & Settings',
              style: TextStyle(
                fontSize: isMobile ? 24 : (isTablet ? 24 : 28),
                fontWeight: FontWeight.bold,
                color: const Color(0xFF333333),
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildProfileInformationCard(isMobile, isTablet),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
