import 'dart:io';
import 'package:flutter/material.dart';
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
  File? _imageFile;
  final ImagePicker _picker = ImagePicker();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  bool _isSaving = false;
  bool _isLoading = true;
  Map<String, dynamic>? _userData;

  // Data untuk dropdown dari backend
  List<Map<String, dynamic>> _outletOptions = [];
  List<Map<String, dynamic>> _positionOptions = [];
  List<Map<String, dynamic>> _areaOptions = [];
  String? _selectedOutletId;
  String? _selectedPositionId;
  String? _selectedAreaId;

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

    // Load areas
    final areasResult = await DropdownService.getAreas();
    if (areasResult['success']) {
      setState(() {
        _areaOptions = List<Map<String, dynamic>>.from(areasResult['data']);
      });
    }
  }

  Future<void> _loadUserData() async {
    final result = await UserService.getCurrentUser();
    if (result['success']) {
      final userData = result['data'];
      setState(() {
        _userData = userData;
        _fullNameController.text = userData['full_name'] ?? '';
        _employeeIdController.text = userData['employee_id'] ?? '';
        _emailController.text = userData['email'] ?? '';
        _phoneController.text = userData['phone'] ?? '';
        
        // Perbaiki: gunakan _selectedOutletId dan _selectedPositionId
        _selectedOutletId = userData['store_location']?['store_location_id']?.toString();
        _selectedPositionId = userData['position']?['position_id']?.toString();
        _selectedAreaId = userData['area']?['area_id']?.toString();
      });
    }
  }

  void _showImageSourceActionSheet() {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Choose from Gallery'),
                onTap: () {
                  _getImage(ImageSource.gallery);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera),
                title: const Text('Take a Photo'),
                onTap: () {
                  _getImage(ImageSource.camera);
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _getImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
      _uploadProfilePicture();
    }
  }

  Future<void> _uploadProfilePicture() async {
    if (_imageFile == null) return;

    setState(() => _isSaving = true);

    final result = await UserService.updateProfile(
      profileImage: _imageFile,
    );

    if (result['success']) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile picture updated successfully')),
      );
      // Reload user data to get updated profile
      await _loadUserData();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'] ?? 'Failed to update profile picture')),
      );
    }

    setState(() => _isSaving = false);
  }

  ImageProvider? _getProfileImage() {
    // First check if there's a local file selected
    if (_imageFile != null) {
      return FileImage(_imageFile!);
    }
    
    // Then check if user has a profile image from server
    if (_userData != null && _userData!['photo_profile'] != null) {
      final imageUrl = UserService.getProfileImageUrl(_userData!['photo_profile']);
      if (imageUrl != null) {
        return NetworkImage(imageUrl);
      }
    }
    
    return null;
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
              GestureDetector(
                onTap: _showImageSourceActionSheet,
                child: CircleAvatar(
                  radius: isMobile ? 40 : 50,
                  backgroundColor: const Color(0xFFC73480),
                  backgroundImage: _getProfileImage(),
                  child: _getProfileImage() == null
                      ? Text(
                          _getInitials(),
                          style: TextStyle(
                            fontSize: isMobile ? 24 : 30,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        )
                      : null,
                ),
              ),
              const SizedBox(width: 16),
              TextButton.icon(
                onPressed: _showImageSourceActionSheet,
                icon: const Icon(Icons.edit, size: 16),
                label: const Text('Change Picture'),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFFC73480),
                  side: const BorderSide(color: Color(0xFFC73480)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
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
    // Disable untuk semua user
    bool isDisabled = true;
    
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
          icon: const SizedBox.shrink(), // Hapus icon dropdown sepenuhnya
          items: _outletOptions
              .map(
                (outlet) => DropdownMenuItem<String>(
                  value: outlet['store_location_id'] as String,
                  child: Text(outlet['store_name'] as String),
                ),
              )
              .toList(),
          onChanged: isDisabled ? null : (val) => setState(() => _selectedOutletId = val), // Disable untuk semua user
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
              borderSide: BorderSide(color: isDisabled ? Colors.grey[400]! : Colors.grey[300]!), // Ubah warna border jika disabled
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE91E63)),
            ),
            contentPadding: const EdgeInsets.symmetric(
              vertical: 16.0,
              horizontal: 20.0,
            ),
            filled: isDisabled, // Tambahkan background abu-abu jika disabled
            fillColor: isDisabled ? Colors.grey[100] : null,
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownFieldPosition() {
    // Disable untuk semua user
    bool isDisabled = true;
    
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
          icon: const SizedBox.shrink(), // Hapus icon dropdown sepenuhnya
          items: _positionOptions
              .map(
                (position) => DropdownMenuItem<String>(
                  value: position['position_id'] as String,
                  child: Text(position['position_name'] as String),
                ),
              )
              .toList(),
          onChanged: isDisabled ? null : (val) => setState(() => _selectedPositionId = val), // Disable untuk semua user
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
              borderSide: BorderSide(color: isDisabled ? Colors.grey[400]! : Colors.grey[300]!), // Ubah warna border jika disabled
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE91E63)),
            ),
            contentPadding: const EdgeInsets.symmetric(
              vertical: 16.0,
              horizontal: 20.0,
            ),
            filled: isDisabled, // Tambahkan background abu-abu jika disabled
            fillColor: isDisabled ? Colors.grey[100] : null,
          ),
        ),
      ],
    );
  }

  String _getInitials() {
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
            userInitials: _getInitials(),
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
            userInitials: _getInitials(),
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
                  userInitials: _getInitials(),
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
                  // ...password card, etc...
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
