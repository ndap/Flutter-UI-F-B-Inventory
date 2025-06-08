import 'package:flutter/material.dart';
import '../../widgets/dashboard/sidebar.dart';

class AccountSettingsPage extends StatefulWidget {
  const AccountSettingsPage({super.key});

  @override
  State<AccountSettingsPage> createState() => _AccountSettingsPageState();
}

class _AccountSettingsPageState extends State<AccountSettingsPage> {
  // Form controllers
  final TextEditingController _fullNameController = TextEditingController(
    text: 'John Doe',
  );
  final TextEditingController _employeeIdController = TextEditingController(
    text: 'HM001',
  );
  final TextEditingController _emailController = TextEditingController(
    text: 'johndoe@haus.co.id',
  );
  final TextEditingController _phoneController = TextEditingController(
    text: '0812-3456-7890',
  );
  final TextEditingController _storeLocationController = TextEditingController(
    text: 'HAUS Jakarta',
  );
  final TextEditingController _positionController = TextEditingController(
    text: 'Manager',
  );

  // Password controllers
  final TextEditingController _currentPasswordController =
      TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController(text: '1234abcd');

  // Password visibility toggles
  bool _currentPasswordVisible = false;
  bool _newPasswordVisible = false;
  bool _confirmPasswordVisible = false;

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: LayoutBuilder(
        builder: (context, constraints) {
          bool isDesktop = constraints.maxWidth > 1200;
          bool isTablet = constraints.maxWidth > 768 && constraints.maxWidth <= 1200;
          bool isMobile = constraints.maxWidth <= 768;

          return Row(
            children: [
              // Sidebar - only show on desktop
              if (isDesktop) const Sidebar(),

              // Main Content
              Expanded(
                child: Column(
                  children: [
                    // Top Navigation Bar
                    _buildTopNavBar(context, isMobile),

                    // Settings Content
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.all(isMobile ? 16 : 24),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1200),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Page Title
                              Text(
                                'Account and Settings',
                                style: TextStyle(
                                  fontSize: isMobile ? 24 : 28,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF333333),
                                ),
                              ),
                              const SizedBox(height: 24),

                              // Profile Information Card
                              _buildProfileInformationCard(isMobile, isTablet),
                              const SizedBox(height: 24),

                              // Change Password Card
                              _buildChangePasswordCard(isMobile, isTablet),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTopNavBar(BuildContext context, bool isMobile) {
    return Container(
      height: 70,
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Menu button for mobile
          if (isMobile)
            IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () {
                Scaffold.of(context).openDrawer();
              },
            ),

          // Search Bar
          Expanded(
            child: Container(
              height: 40,
              margin: EdgeInsets.only(left: isMobile ? 8 : 0),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(20),
              ),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search transactions',
                  hintStyle: TextStyle(color: Colors.grey[400]),
                  prefixIcon: Icon(Icons.search, color: Colors.grey[400]),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                ),
              ),
            ),
          ),

          // Notification Icons
          Row(
            children: [
              _buildNotificationIcon(Icons.notifications_outlined, '2'),
              _buildNotificationIcon(Icons.mail_outline, '1'),
              SizedBox(width: isMobile ? 8 : 16),

              // User Profile
              if (!isMobile)
                Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: const Color(0xFFE91E63),
                      child: const Text(
                        'JD',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'John Doe',
                      style: TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              if (isMobile)
                CircleAvatar(
                  radius: 18,
                  backgroundColor: const Color(0xFFE91E63),
                  child: const Text(
                    'JD',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationIcon(IconData icon, String count) {
    return Stack(
      children: [
        IconButton(
          icon: Icon(icon),
          onPressed: () {},
        ),
        Positioned(
          right: 8,
          top: 8,
          child: Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: Colors.red,
              borderRadius: BorderRadius.circular(6),
            ),
            constraints: const BoxConstraints(
              minWidth: 14,
              minHeight: 14,
            ),
            child: Text(
              count,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 8,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ],
    );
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

          // Profile Picture
          Row(
            children: [
              CircleAvatar(
                radius: isMobile ? 40 : 50,
                backgroundColor: const Color(0xFFE91E63),
                child: Text(
                  'JD',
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
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Profile updated successfully')),
                  );
                },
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
                child: const Text('Save Changes'),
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
              _buildPasswordRequirement('Minimum 8 characters'),
              const SizedBox(height: 8),
              _buildPasswordRequirement('Use combination of uppercase and lowercase letters'),
              const SizedBox(height: 8),
              _buildPasswordRequirement('Use of special characters (e.g., !, @, #, %)'),
            ],
          ),
          const SizedBox(height: 32),

          // Update Password Button
          Align(
            alignment: isMobile ? Alignment.center : Alignment.centerRight,
            child: SizedBox(
              width: isMobile ? double.infinity : null,
              child: ElevatedButton(
                onPressed: () {
                  if (_confirmPasswordController.text.length < 8) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Password must be at least 8 characters'),
                      ),
                    );
                    return;
                  }

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Password updated successfully'),
                    ),
                  );
                },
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
                child: const Text('Update Password'),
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

  Widget _buildPasswordRequirement(String text) {
    return Row(
      children: [
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: const Color(0xFFE91E63).withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(
            Icons.check,
            size: 14,
            color: Color(0xFFE91E63),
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
}