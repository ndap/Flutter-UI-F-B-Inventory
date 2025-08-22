import 'package:flutter/material.dart';

class AreaOutletDialog extends StatefulWidget {
  final Map<String, dynamic>? areaOutlet;
  final bool isEditing;

  const AreaOutletDialog({super.key, this.areaOutlet, required this.isEditing});

  @override
  State<AreaOutletDialog> createState() => _AreaOutletDialogState();
}

class _AreaOutletDialogState extends State<AreaOutletDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _codeController;
  late TextEditingController _managerAreaController;

  bool _isLoading = false;
  bool _isNameValid = true;
  bool _isCodeValid = true;
  bool _isManagerValid = true;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.areaOutlet?['name'] ?? '',
    );
    _codeController = TextEditingController(
      text: widget.areaOutlet?['code'] ?? '',
    );
    _managerAreaController = TextEditingController(
      text: widget.areaOutlet?['manager_area'] ?? '',
    );

    // Add listeners for real-time validation
    _nameController.addListener(_validateName);
    _codeController.addListener(_validateCode);
    _managerAreaController.addListener(_validateManager);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    _managerAreaController.dispose();
    super.dispose();
  }

  void _validateName() {
    setState(() {
      _isNameValid = _nameController.text.trim().isNotEmpty;
    });
  }

  void _validateCode() {
    setState(() {
      _isCodeValid = _codeController.text.trim().isNotEmpty;
    });
  }

  void _validateManager() {
    setState(() {
      _isManagerValid = _managerAreaController.text.trim().isNotEmpty;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with pure primary color
              Container(
                decoration: BoxDecoration(
                  color: Colors.pink,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                padding: const EdgeInsets.all(24),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        widget.isEditing
                            ? Icons.edit_location
                            : Icons.add_location,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.isEditing
                                ? 'Edit Area Outlet'
                                : 'Add New Area Outlet',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.isEditing
                                ? 'Update area outlet information'
                                : 'Create a new area outlet',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white.withOpacity(0.9),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Form Content
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    // Area Name Field
                    _buildEnhancedTextField(
                      controller: _nameController,
                      label: 'Area Name',
                      hint: 'Enter area name (e.g., Jakarta Selatan)',
                      icon: Icons.location_on,
                      isValid: _isNameValid,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Area name is required';
                        }
                        if (value.trim().length < 3) {
                          return 'Area name must be at least 3 characters';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),

                    // Area Code Field
                    _buildEnhancedTextField(
                      controller: _codeController,
                      label: 'Area Code',
                      hint: 'Enter area code (e.g., JKS)',
                      icon: Icons.qr_code,
                      isValid: _isCodeValid,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Area code is required';
                        }
                        if (value.trim().length < 2) {
                          return 'Area code must be at least 2 characters';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),

                    // Manager Area Field
                    _buildEnhancedTextField(
                      controller: _managerAreaController,
                      label: 'Manager Area',
                      hint: 'Enter manager name for this area',
                      icon: Icons.person_pin,
                      isValid: _isManagerValid,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Manager area is required';
                        }
                        if (value.trim().length < 2) {
                          return 'Manager name must be at least 2 characters';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),

              // Enhanced Action Buttons
              Container(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                child: Row(
                  children: [
                    Expanded(child: _buildCancelButton()),
                    const SizedBox(width: 16),
                    Expanded(child: _buildSubmitButton()),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEnhancedTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required bool isValid,
    required String? Function(String?) validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade700,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
            prefixIcon: Icon(
              icon,
              color: isValid ? Colors.pink.shade400 : Colors.grey.shade400,
            ),
            suffixIcon: isValid && controller.text.isNotEmpty
                ? Icon(
                    Icons.check_circle,
                    color: Colors.green.shade400,
                    size: 20,
                  )
                : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide(
                color: isValid ? Colors.grey.shade300 : Colors.red.shade300,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide(
                color: isValid ? Colors.grey.shade300 : Colors.red.shade300,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide(
                color: isValid ? Colors.pink.shade400 : Colors.red.shade400,
                width: 2,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide(color: Colors.red.shade400, width: 2),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide(color: Colors.red.shade400, width: 2),
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 16,
            ),
          ),
          validator: validator,
          onChanged: (value) {
            // Trigger validation on change
            setState(() {});
          },
        ),
      ],
    );
  }

  Widget _buildCancelButton() {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: TextButton(
        onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
        style: TextButton.styleFrom(
          foregroundColor: Colors.grey.shade700,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        child: const Text(
          'Cancel',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        gradient: LinearGradient(
          colors: _isLoading
              ? [Colors.grey.shade400, Colors.grey.shade500]
              : [Colors.pink.shade400, Colors.pink.shade600],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.pink.shade200.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: _isLoading ? null : _submitForm,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        child: _isLoading
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Processing...',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              )
            : Text(
                widget.isEditing ? 'Update Area' : 'Create Area',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      // Simulate API call delay
      await Future.delayed(const Duration(milliseconds: 1500));

      if (mounted) {
        setState(() {
          _isLoading = false;
        });

        final data = {
          'name': _nameController.text.trim(),
          'code': _codeController.text.trim(),
          'manager_area': _managerAreaController.text.trim(),
        };

        // Show success feedback
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white, size: 20),
                const SizedBox(width: 12),
                Text(
                  widget.isEditing
                      ? 'Area outlet updated successfully!'
                      : 'Area outlet created successfully!',
                ),
              ],
            ),
            backgroundColor: Colors.green.shade600,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );

        // Close dialog
        Navigator.of(context).pop(data);
      }
    }
  }
}
