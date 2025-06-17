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
      drawer: LayoutBuilder(
        builder: (context, constraints) {
          bool isMobile = constraints.maxWidth <= 768;
          return isMobile ? const Sidebar() : const SizedBox.shrink();
        },
      ),
      body: SafeArea(
        child: LayoutBuilder(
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
                          padding: EdgeInsets.all(isMobile ? 12 : 24),
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 1200),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Page Title with enhanced styling
                                  Container(
                                    width: double.infinity,
                                    padding: EdgeInsets.symmetric(
                                      vertical: isMobile ? 16 : 20,
                                      horizontal: isMobile ? 4 : 8,
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Account & Settings',
                                          style: TextStyle(
                                            fontSize: isMobile ? 26 : 32,
                                            fontWeight: FontWeight.bold,
                                            color: const Color(0xFF333333),
                                            letterSpacing: -0.5,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          'Manage your profile information and security settings',
                                          style: TextStyle(
                                            fontSize: isMobile ? 14 : 16,
                                            color: Colors.grey[600],
                                            fontWeight: FontWeight.w400,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 8),

                                  // Profile Information Card
                                  _buildProfileInformationCard(isMobile, isTablet),
                                  const SizedBox(height: 24),

                                  // Change Password Card
                                  _buildChangePasswordCard(isMobile, isTablet),
                                  
                                  // Bottom spacing for mobile
                                  SizedBox(height: isMobile ? 80 : 40),
                                ],
                              ),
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
      ),
    );
  }

  Widget _buildTopNavBar(BuildContext context, bool isMobile) {
    return Container(
      height: isMobile ? 60 : 70,
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 8 : 24,
        vertical: isMobile ? 4 : 8,
      ),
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
            Container(
              margin: const EdgeInsets.only(right: 8),
              child: IconButton(
                icon: const Icon(Icons.menu, size: 22),
                onPressed: () {
                  Scaffold.of(context).openDrawer();
                },
                padding: const EdgeInsets.all(8),
                constraints: const BoxConstraints(
                  minWidth: 40,
                  minHeight: 40,
                ),
              ),
            ),

          // Search Bar
          Expanded(
            child: Container(
              height: isMobile ? 36 : 40,
              margin: EdgeInsets.only(
                left: isMobile ? 4 : 0,
                right: isMobile ? 8 : 16,
              ),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(isMobile ? 18 : 20),
                border: Border.all(
                  color: Colors.grey[200]!,
                  width: 1,
                ),
              ),
              child: TextField(
                decoration: InputDecoration(
                  hintText: isMobile ? 'Search...' : 'Search transactions',
                  hintStyle: TextStyle(
                    color: Colors.grey[400],
                    fontSize: isMobile ? 14 : 16,
                  ),
                  prefixIcon: Icon(
                    Icons.search,
                    color: Colors.grey[400],
                    size: isMobile ? 20 : 24,
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    vertical: isMobile ? 8 : 10,
                    horizontal: 4,
                  ),
                ),
                style: TextStyle(fontSize: isMobile ? 14 : 16),
              ),
            ),
          ),

          // Notification Icons
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildNotificationIcon(Icons.notifications_outlined, '2', isMobile),
              if (!isMobile) const SizedBox(width: 4),
              _buildNotificationIcon(Icons.mail_outline, '1', isMobile),
              SizedBox(width: isMobile ? 4 : 12),

              // User Profile
              if (!isMobile)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: const Color(0xFFE91E63),
                      child: const Text(
                        'JD',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'John Doe',
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              if (isMobile)
                CircleAvatar(
                  radius: 16,
                  backgroundColor: const Color(0xFFE91E63),
                  child: const Text(
                    'JD',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationIcon(IconData icon, String count, bool isMobile) {
    return Stack(
      children: [
        IconButton(
          icon: Icon(
            icon,
            size: isMobile ? 20 : 24,
            color: Colors.grey[600],
          ),
          onPressed: () {},
          padding: EdgeInsets.all(isMobile ? 6 : 8),
          constraints: BoxConstraints(
            minWidth: isMobile ? 32 : 40,
            minHeight: isMobile ? 32 : 40,
          ),
        ),
        Positioned(
          right: isMobile ? 6 : 8,
          top: isMobile ? 6 : 8,
          child: Container(
            padding: EdgeInsets.all(isMobile ? 1.5 : 2),
            decoration: BoxDecoration(
              color: const Color(0xFFE91E63),
              borderRadius: BorderRadius.circular(isMobile ? 5 : 6),
            ),
            constraints: BoxConstraints(
              minWidth: isMobile ? 12 : 14,
              minHeight: isMobile ? 12 : 14,
            ),
            child: Text(
              count,
              style: TextStyle(
                color: Colors.white,
                fontSize: isMobile ? 7 : 8,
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
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 20 : 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: Colors.grey[100]!,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFE91E63).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.person_outline,
                  color: const Color(0xFFE91E63),
                  size: isMobile ? 20 : 24,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Profile Information',
                style: TextStyle(
                  fontSize: isMobile ? 20 : 22,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF333333),
                ),
              ),
            ],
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
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFE91E63).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.lock_outline,
                  color: const Color(0xFFE91E63),
                  size: isMobile ? 20 : 24,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Change Password',
                style: TextStyle(
                  fontSize: isMobile ? 20 : 22,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF333333),
                ),
              ),
            ],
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