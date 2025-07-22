import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../services/auth_service.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../api.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../widgets/dashboard/top_nav_bar.dart';
import '../../../widgets/dashboard/sidebar.dart';
import '../../../widgets/dashboard/mobile_drawer.dart';
import '../../../utils/responsive.dart';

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

  bool _isLoading = true;
  bool _isSaving = false;
  Map<String, dynamic>? _userData;
  final AuthService _authService = AuthService();

  // Dropdown data from API
  List<Map<String, dynamic>> _outletOptions = [];
  List<String> _positionOptions = [];
  String? _selectedOutlet;
  String? _selectedPosition;

  @override
  void initState() {
    super.initState();
    _loadOptionsAndUser();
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

    try {
      final result = await _authService.updateProfilePicture(_imageFile!);
      if (result['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile picture updated successfully')),
        );
        // Refresh user data to get the new profile picture URL
        await _loadUserData();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result['message'] ?? 'Failed to update profile picture',
            ),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error updating profile picture: $e')),
      );
    } finally {
      setState(() => _isSaving = false);
    }
  }

  ImageProvider? _getProfileImage() {
    if (_imageFile != null) {
      return FileImage(_imageFile!);
    } else if (_userData != null &&
        _userData!['user'] != null &&
        _userData!['user']['profile_picture'] != null) {
      return CachedNetworkImageProvider(
        _userData!['user']['profile_picture'],
        // Add a unique key to force refresh
        cacheKey: 'profile_${DateTime.now().millisecondsSinceEpoch}',
      );
    }
    return null;
  }

  Future<void> _loadOptionsAndUser() async {
    setState(() => _isLoading = true);
    await Future.wait([_fetchOutletOptions(), _fetchPositionOptions()]);
    await _loadUserData();
    setState(() => _isLoading = false);
  }

  Future<void> _fetchOutletOptions() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      final response = await http.get(
        Uri.parse('${Api.baseUrl}/outlet-options'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );
      final data = json.decode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        setState(() {
          _outletOptions = (data['data'] as List)
              .map((e) => e as Map<String, dynamic>)
              .toList();
        });
      }
    } catch (_) {}
  }

  Future<void> _fetchPositionOptions() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      final response = await http.get(
        Uri.parse('${Api.baseUrl}/position-options'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );
      final data = json.decode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        setState(() {
          _positionOptions = List<String>.from(data['data']);
        });
      }
    } catch (_) {}
  }

  Future<void> _loadUserData() async {
    try {
      final result = await _authService.getProfile();
      if (result['success'] == true && result['data'] != null) {
        final userData = result['data'];
        final user = userData['user'] ?? {};
        setState(() {
          _userData = userData;
          _fullNameController.text = user['name'] ?? '';
          _employeeIdController.text = user['employee_id'] ?? '';
          _emailController.text = user['email'] ?? '';
          _phoneController.text = user['phone'] ?? '';
          _selectedOutlet =
              userData['outlet_name'] ?? user['outlet']?['name'] ?? '';
          _selectedPosition = user['position'] ?? '';
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Gagal mengambil data profile'),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error loading user data: $e')));
    }
  }

  Future<void> _updateProfile() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);

    if (_selectedPosition == null ||
        !_positionOptions.contains(_selectedPosition)) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Posisi tidak valid')));
      setState(() => _isSaving = false);
      return;
    }
    if (_selectedOutlet == null || _selectedOutlet!.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Outlet tidak ditemukan')));
      setState(() => _isSaving = false);
      return;
    }

    try {
      final result = await _authService.updateProfile(
        name: _fullNameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        position: _selectedPosition!,
        outletName: _selectedOutlet!,
      );
      if (result['success'] == true) {
        // Upload profile picture if it has been changed
        if (_imageFile != null) {
          await _uploadProfilePicture();
        }
        // Refresh user data
        await _loadUserData();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated successfully')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Failed to update profile'),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error updating profile: $e')));
    } finally {
      setState(() => _isSaving = false);
    }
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
      child: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFFC73480)),
            )
          : Column(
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
                  alignment: isMobile
                      ? Alignment.center
                      : Alignment.centerRight,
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
                              height: 20,
                              width: 20,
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
          value: _selectedOutlet != '' ? _selectedOutlet : null,
          items: _outletOptions
              .where((outlet) => outlet['name'] != null)
              .map(
                (outlet) => DropdownMenuItem<String>(
                  value: outlet['name'] as String,
                  child: Text(outlet['name'] as String),
                ),
              )
              .toList(),
          onChanged: (val) => setState(() => _selectedOutlet = val),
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
            contentPadding: const EdgeInsets.symmetric(
              vertical: 16.0,
              horizontal: 20.0,
            ),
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
          value: _selectedPosition != '' ? _selectedPosition : null,
          items: _positionOptions
              .map(
                (pos) => DropdownMenuItem(
                  value: pos,
                  child: Text(pos[0].toUpperCase() + pos.substring(1)),
                ),
              )
              .toList(),
          onChanged: (val) => setState(() => _selectedPosition = val),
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
            contentPadding: const EdgeInsets.symmetric(
              vertical: 16.0,
              horizontal: 20.0,
            ),
          ),
        ),
      ],
    );
  }

  String _getInitials() {
    if (_userData == null || _fullNameController.text.trim().isEmpty) {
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
                : (_userData?['user']?['name'] ?? _userData?['name']),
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
                : (_userData?['user']?['name'] ?? _userData?['name']),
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
                      : (_userData?['user']?['name'] ?? _userData?['name']),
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
      padding: EdgeInsets.all(isMobile ? 16 : 24),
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
