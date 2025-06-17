import 'package:flutter/material.dart';
import '../../widgets/dashboard/sidebar.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../services/auth_service.dart';

class AccountSettingsPage extends StatefulWidget {
  const AccountSettingsPage({super.key});

  @override
  State<AccountSettingsPage> createState() => _AccountSettingsPageState();
}

class _AccountSettingsPageState extends State<AccountSettingsPage> {
  // Form controllers
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _employeeIdController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _storeLocationController = TextEditingController();
  final TextEditingController _positionController = TextEditingController();

  // Password controllers
  final TextEditingController _currentPasswordController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  // Password visibility toggles
  bool _currentPasswordVisible = false;
  bool _newPasswordVisible = false;
  bool _confirmPasswordVisible = false;
  
  // Loading state
  bool _isLoading = true;
  bool _isSaving = false;
  bool _isChangingPassword = false;
  
  // Auth service
  final AuthService _authService = AuthService();
  
  // User data
  Map<String, dynamic>? _userData;
  
  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  // Load user data from SharedPreferences
  Future<void> _loadUserData() async {
    setState(() {
      _isLoading = true;
    });
    
    try {
      // Get user data from AuthService
      final userData = await _authService.getCurrentUser();
      
      if (userData != null) {
        setState(() {
          _userData = userData;
          
          // Update controllers with user data
          _fullNameController.text = userData['name'] ?? '';
          _employeeIdController.text = userData['employee_id'] ?? '';
          _emailController.text = userData['email'] ?? '';
          _phoneController.text = userData['phone'] ?? '';
          _storeLocationController.text = userData['store_location'] ?? '';
          _positionController.text = userData['position'] ?? '';
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading user data: ${e.toString()}')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
  
  // Update profile information
  Future<void> _updateProfile() async {
    if (_isLoading || _isSaving) return;
    
    setState(() {
      _isSaving = true;
    });
    
    try {
      final token = await _getAuthToken();
      if (token.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Authentication error. Please login again.')),
        );
        setState(() {
          _isSaving = false;
        });
        return;
      }
      
      final response = await http.post(
        Uri.parse('${_authService.baseUrl}/update-profile'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'name': _fullNameController.text,
          'email': _emailController.text,
          'phone': _phoneController.text,
          'store_location': _storeLocationController.text,
        }),
      );
      
      print('Update Profile Response: ${response.body}');
      
      final responseData = jsonDecode(response.body);
      
      if (response.statusCode == 200 && responseData['success'] == true) {
        // Update local user data
        final prefs = await SharedPreferences.getInstance();
        if (responseData['data'] != null) {
          // Update the user data in SharedPreferences
          Map<String, dynamic> updatedUser = {
            ..._userData ?? {},
            'name': _fullNameController.text,
            'email': _emailController.text,
            'phone': _phoneController.text,
            'store_location': _storeLocationController.text,
          };
          
          await prefs.setString('user', jsonEncode(updatedUser));
          setState(() {
            _userData = updatedUser;
          });
        }
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated successfully')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(responseData['message'] ?? 'Failed to update profile')),
        );
      }
    } catch (e) {
      print('Error updating profile: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error updating profile: ${e.toString()}')),
      );
    } finally {
      setState(() {
        _isSaving = false;
      });
    }
  }
  
  // Change password
  Future<void> _changePassword() async {
    if (_isLoading || _isChangingPassword) return;
    
    // Validate passwords
    if (_currentPasswordController.text.isEmpty ||
        _newPasswordController.text.isEmpty ||
        _confirmPasswordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all password fields')),
      );
      return;
    }
    
    if (_newPasswordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('New password and confirmation do not match')),
      );
      return;
    }
    
    if (_newPasswordController.text.length < 8) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password must be at least 8 characters')),
      );
      return;
    }
    
    setState(() {
      _isChangingPassword = true;
    });
    
    try {
      final response = await http.post(
        Uri.parse('${_authService.baseUrl}/change-password'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${await _getAuthToken()}',
        },
        body: jsonEncode({
          'current_password': _currentPasswordController.text,
          'password': _newPasswordController.text,
          'password_confirmation': _confirmPasswordController.text,
        }),
      );
      
      final responseData = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        // Clear password fields
        _currentPasswordController.clear();
        _newPasswordController.clear();
        _confirmPasswordController.clear();
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Password updated successfully')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(responseData['message'] ?? 'Failed to update password')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error changing password: ${e.toString()}')),
      );
    } finally {
      setState(() {
        _isChangingPassword = false;
      });
    }
  }
  
  // Get auth token from SharedPreferences
  Future<String> _getAuthToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token') ?? '';
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _employeeIdController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _storeLocationController.dispose();
    _positionController.dispose();
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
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
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFFE91E63)),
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

                // Profile Picture
                Row(
                  children: [
                    CircleAvatar(
                      radius: isMobile ? 40 : 50,
                      backgroundColor: const Color(0xFFE91E63),
                      child: Text(
                        _getInitials(),
                        style: TextStyle(
                          fontSize: isMobile ? 24 : 30,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    TextButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.edit, size: 16),
                      label: const Text('Change Picture'),
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFFE91E63),
                        side: const BorderSide(color: Color(0xFFE91E63)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                // Form Fields
                if (isMobile)
                  Column(
                    children: [
                      _buildFormField('Full Name', _fullNameController),
                      const SizedBox(height: 16),
                      _buildFormField('Employee ID', _employeeIdController, enabled: false),
                      const SizedBox(height: 16),
                      _buildFormField('Email', _emailController),
                      const SizedBox(height: 16),
                      _buildFormField('Phone Number', _phoneController),
                      const SizedBox(height: 16),
                      _buildFormField('Store Location', _storeLocationController),
                      const SizedBox(height: 16),
                      _buildFormField('Position', _positionController, enabled: false),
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
                            _buildFormField('Store Location', _storeLocationController),
                          ],
                        ),
                      ),
                      const SizedBox(width: 24),

                      // Right Column
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildFormField('Employee ID', _employeeIdController, enabled: false),
                            const SizedBox(height: 20),
                            _buildFormField('Phone Number', _phoneController),
                            const SizedBox(height: 20),
                            _buildFormField('Position', _positionController, enabled: false),
                          ],
                        ),
                      ),
                    ],
                  ),

                const SizedBox(height: 32),

                // Save Button
                Align(
                  alignment: isMobile ? Alignment.center : Alignment.centerRight,
                  child: SizedBox(
                    width: isMobile ? double.infinity : null,
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _updateProfile,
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

  Widget _buildChangePasswordCard(bool isMobile, bool isTablet) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Change Password',
            style: TextStyle(
              fontSize: isMobile ? 18 : 20,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF333333),
            ),
          ),
          const SizedBox(height: 24),

          // Password Fields
          if (isMobile)
            Column(
              children: [
                _buildPasswordField(
                  'Current Password',
                  _currentPasswordController,
                  _currentPasswordVisible,
                  () => setState(() => _currentPasswordVisible = !_currentPasswordVisible),
                ),
                const SizedBox(height: 16),
                _buildPasswordField(
                  'New Password',
                  _newPasswordController,
                  _newPasswordVisible,
                  () => setState(() => _newPasswordVisible = !_newPasswordVisible),
                ),
                const SizedBox(height: 16),
                _buildPasswordField(
                  'Confirm New Password',
                  _confirmPasswordController,
                  _confirmPasswordVisible,
                  () => setState(() => _confirmPasswordVisible = !_confirmPasswordVisible),
                ),
              ],
            )
                    else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _buildPasswordField(
                    'Current Password',
                    _currentPasswordController,
                    _currentPasswordVisible,
                    () => setState(() => _currentPasswordVisible = !_currentPasswordVisible),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildPasswordField(
                    'New Password',
                    _newPasswordController,
                    _newPasswordVisible,
                    () => setState(() => _newPasswordVisible = !_newPasswordVisible),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildPasswordField(
                    'Confirm New Password',
                    _confirmPasswordController,
                    _confirmPasswordVisible,
                    () => setState(() => _confirmPasswordVisible = !_confirmPasswordVisible),
                  ),
                ),
              ],
            ),

          const SizedBox(height: 24),

          // Password Requirements
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildPasswordRequirement('Minimum 8 characters', 
                _newPasswordController.text.length >= 8),
              const SizedBox(height: 8),
              _buildPasswordRequirement(
                'Use combination of uppercase and lowercase letters',
                _newPasswordController.text.contains(RegExp(r'[A-Z]')) && 
                _newPasswordController.text.contains(RegExp(r'[a-z]')),
              ),
              const SizedBox(height: 8),
              _buildPasswordRequirement(
                'Use of special characters (e.g., !, @, #, %)',
                _newPasswordController.text.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]')),
              ),
            ],
          ),
          const SizedBox(height: 32),

          // Update Password Button
          Align(
            alignment: isMobile ? Alignment.center : Alignment.centerRight,
            child: SizedBox(
              width: isMobile ? double.infinity : null,
              child: ElevatedButton(
                onPressed: _isChangingPassword ? null : _changePassword,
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
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text('Update Password'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Helper method to get user initials for avatar
  String _getInitials() {
    if (_userData == null || _fullNameController.text.isEmpty) {
      return 'U';
    }
    
    final nameParts = _fullNameController.text.split(' ');
    if (nameParts.length > 1) {
      return '${nameParts[0][0]}${nameParts[1][0]}';
    } else if (nameParts.isNotEmpty) {
      return nameParts[0][0];
    }
    
    return 'U';
  }

  // Updated method to show password requirements with validation
  Widget _buildPasswordRequirement(String text, bool isMet) {
    return Row(
      children: [
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: isMet 
                ? const Color(0xFFE91E63).withOpacity(0.1)
                : Colors.grey.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            isMet ? Icons.check : Icons.close,
            size: 14,
            color: isMet ? const Color(0xFFE91E63) : Colors.grey,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[700],
            ),
          ),
        ),
      ],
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

  Widget _buildPasswordField(
    String label,
    TextEditingController controller,
    bool isVisible,
    VoidCallback toggleVisibility,
  ) {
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
          obscureText: !isVisible,
          onChanged: (value) {
            // Trigger rebuild to update password requirement indicators
            if (label.contains('New Password')) {
              setState(() {});
            }
          },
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
            suffixIcon: IconButton(
              icon: Icon(
                isVisible ? Icons.visibility : Icons.visibility_off,
                color: Colors.grey,
              ),
              onPressed: toggleVisibility,
            ),
          ),
        ),
      ],
    );
  }
  
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    final bool isMobile = MediaQuery.of(context).size.width < 600;
    final bool isTablet = MediaQuery.of(context).size.width >= 600 && MediaQuery.of(context).size.width < 1200;
    
    return Scaffold(
      key: _scaffoldKey,
      appBar: isMobile
          ? AppBar(
              title: const Text('Account & Settings'),
              backgroundColor: Colors.white,
              foregroundColor: Colors.black,
              elevation: 0,
            )
          : null,
      drawer: isMobile ? const Sidebar() : null,
      body: SafeArea(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Show sidebar for tablet and desktop
            if (!isMobile) const Sidebar(),
            
            // Main content
            Expanded(
              child: Container(
                color: const Color(0xFFF5F5F5),
                padding: EdgeInsets.all(isMobile ? 16 : 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    if (!isMobile)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 24),
                        child: Text(
                          'Account & Settings',
                          style: TextStyle(
                            fontSize: isTablet ? 24 : 28,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF333333),
                          ),
                        ),
                      ),
                    
                    // Content
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Profile Information Card
                            _buildProfileInformationCard(isMobile, isTablet),
                            
                            const SizedBox(height: 24),
                            
                            // Change Password Card
                            _buildChangePasswordCard(isMobile, isTablet),
                            
                            const SizedBox(height: 24),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildNotificationToggle(
    String title,
    String subtitle,
    bool initialValue,
    Function(bool) onChanged,
  ) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF333333),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
        Switch(
          value: initialValue,
          onChanged: onChanged,
          activeColor: const Color(0xFFE91E63),
        ),
      ],
    );
  }
}