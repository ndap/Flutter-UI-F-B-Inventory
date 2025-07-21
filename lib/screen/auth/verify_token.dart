import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'forgot_password.dart';
import 'reset_password.dart';
import '../../api.dart';

class VerifyTokenPage extends StatefulWidget {
  final String email;
  
  const VerifyTokenPage({super.key, required this.email});

  @override
  State<VerifyTokenPage> createState() => _VerifyTokenPageState();
}

class _VerifyTokenPageState extends State<VerifyTokenPage> {
  final String baseUrl = Api.baseUrl;
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _tokenController = TextEditingController();
  bool _isLoading = false;
  bool _isTokenValid = false;

  @override
  void dispose() {
    _tokenController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    // Add listener to update UI when text changes
    _tokenController.addListener(() {
      setState(() {});
    });
  }

  // Clear token input and reset validation state
  void _clearToken() {
    _tokenController.clear();
    setState(() {
      _isTokenValid = false;
    });
  }

  Future<void> _verifyToken() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Haptic feedback for button press
    HapticFeedback.selectionClick();

    setState(() {
      _isLoading = true;
    });

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/verify-token'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': widget.email,
          'token': _tokenController.text,
        }),
      );

      setState(() {
        _isLoading = false;
      });

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        // Success haptic feedback
        HapticFeedback.heavyImpact();
        if (mounted) {
          _showCustomAlert(
            title: 'Token Verified',
            message: 'Your reset code has been verified successfully. You can now create a new password.',
            isError: false,
            onOkPressed: () {
              Navigator.of(context).pop(); // Close dialog
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => ResetPasswordPage(
                    email: widget.email,
                    token: _tokenController.text,
                  ),
                ),
              );
            },
          );
        }
      } else {
        // Error haptic feedback
        HapticFeedback.heavyImpact();
        if (mounted) {
          _showCustomAlert(
            title: 'Invalid Code',
            message: data['message'] ?? 'The code you entered is invalid or has expired. Please check and try again.',
            isError: true,
          );
        }
      }
    } catch (e) {
      HapticFeedback.heavyImpact();
      setState(() {
        _isLoading = false;
      });
      
      if (mounted) {
        _showCustomAlert(
          title: 'Connection Error',
          message: 'Unable to verify the code. Please check your internet connection and try again.',
          isError: true,
        );
      }
    }
  }

  void _showCustomAlert({
    required String title,
    required String message,
    required bool isError,
    VoidCallback? onOkPressed,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          contentPadding: EdgeInsets.zero,
          content: Container(
            width: MediaQuery.of(context).size.width * 0.8,
            constraints: const BoxConstraints(maxWidth: 400),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: Colors.white,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header with icon
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: isError
                        ? const Color(0xFFFFEBEE)
                        : const Color(0xFFE8F5E8),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    ),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: isError
                              ? const Color(0xFFE57373)
                              : const Color(0xFF66BB6A),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isError
                              ? Icons.error_outline
                              : Icons.check_circle_outline,
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: isError
                              ? const Color(0xFFD32F2F)
                              : const Color(0xFF388E3C),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                // Message content
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Text(
                        message,
                        style: const TextStyle(
                          fontSize: 16,
                          color: Color(0xFF666666),
                          height: 1.5,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      // Action button
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isError
                                ? const Color(0xFFE91E63)
                                : const Color(0xFF4CAF50),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                          onPressed: onOkPressed ??
                              () {
                                Navigator.of(context).pop();
                              },
                          child: Text(
                            isError ? 'Try Again' : 'Continue',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isMobile = MediaQuery.of(context).size.width < 800;

    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: false, // Prevent overflow when keyboard appears
      body: SafeArea(
        child: isMobile ? _buildMobileLayout() : _buildDesktopLayout(),
      ),
    );
  }

  Widget _buildDesktopLayout() {
    return Row(
      children: [
        // Left side with logo and illustrations
        Expanded(
          flex: 2,
          child: Container(
            color: Colors.white,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo
                Container(
                  height: 400,
                  width: 400,
                  margin: const EdgeInsets.only(top: 100),
                  child: Image.asset('assets/haus.jpg', fit: BoxFit.contain),
                ),
                const SizedBox(height: 40),
                // Illustration
                Expanded(
                  child: Image.asset(
                    'assets/tanganBawah.png',
                    fit: BoxFit.contain,
                    alignment: Alignment.bottomCenter,
                  ),
                ),
              ],
            ),
          ),
        ),

        // Right side with verify token form
        Expanded(
          flex: 3,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Center(
              child: SingleChildScrollView(child: _buildEnhancedVerifyTokenForm()),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMobileLayout() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
        child: Column(
          children: [
            // Back button
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(
                  Icons.arrow_back_ios,
                  color: Color(0xFFD23F8D),
                  size: 24,
                ),
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xFFD23F8D).withOpacity(0.1),
                  padding: const EdgeInsets.all(12),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Logo
            Container(
              height: 160,
              width: 160,
              padding: const EdgeInsets.all(16),
              child: Image.asset('assets/haus.jpg', fit: BoxFit.contain),
            ),

            const SizedBox(height: 40),

            // Verify Token Form Container
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(25),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.08),
                    spreadRadius: 5,
                    blurRadius: 15,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: _buildEnhancedVerifyTokenForm(),
            ),

            const SizedBox(height: 40),

            // Illustration placed at the very bottom
            Image.asset(
              'assets/tanganBawah.png',
              height: 150,
              fit: BoxFit.contain,
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildEnhancedVerifyTokenForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Animated Welcome Text
          TweenAnimationBuilder(
            duration: const Duration(milliseconds: 600),
            tween: Tween<double>(begin: 0, end: 1),
            builder: (context, double value, child) {
              return Opacity(
                opacity: value,
                child: Transform.translate(
                  offset: Offset(0, 20 * (1 - value)),
                  child: child,
                ),
              );
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Verify Code',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFD23F8D),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Enter the 4-digit verification code sent to\n${widget.email}',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),

          // Enhanced Token Input Field
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: _tokenController.text.isEmpty
                    ? Colors.grey.withOpacity(0.1)
                    : _isTokenValid
                        ? Colors.green.withOpacity(0.5)
                        : _tokenController.text.isNotEmpty
                            ? Colors.red.withOpacity(0.5)
                            : Colors.grey.withOpacity(0.1),
                width: _tokenController.text.isNotEmpty ? 2 : 1,
              ),
              boxShadow: _isTokenValid
                  ? [
                      BoxShadow(
                        color: Colors.green.withOpacity(0.2),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : [],
            ),
            child: TextFormField(
              controller: _tokenController,
              keyboardType: TextInputType.number,
              maxLength: 4,
              textAlign: TextAlign.center,
              autofocus: true,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(4),
              ],
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                letterSpacing: 8,
              ),
              onChanged: (value) {
                  // Haptic feedback on each digit entry
                  if (value.isNotEmpty) {
                    HapticFeedback.lightImpact();
                  }
                  
                  setState(() {
                    _isTokenValid = value.length == 4 && RegExp(r'^[0-9]+$').hasMatch(value);
                  });
                  
                  // Haptic feedback when token is complete and valid
                  if (_isTokenValid) {
                    HapticFeedback.mediumImpact();
                  }
                  
                  // Auto-submit when 4 digits are entered and valid
                  if (_isTokenValid && _formKey.currentState!.validate()) {
                    // Small delay to show the complete input before submitting
                    Future.delayed(const Duration(milliseconds: 500), () {
                      if (!_isLoading && _tokenController.text.length == 4) {
                        _verifyToken();
                      }
                    });
                  }
                },
              decoration: InputDecoration(
                  labelText: '4-Digit Code',
                  hintText: '0000',
                  hintStyle: TextStyle(
                    color: Colors.grey[300],
                    letterSpacing: 8,
                  ),
                  prefixIcon: const Icon(
                    Icons.security,
                    color: Color(0xFFD23F8D),
                  ),
                  suffixIcon: _tokenController.text.isNotEmpty
                       ? Row(
                           mainAxisSize: MainAxisSize.min,
                           children: [
                             Icon(
                               _isTokenValid ? Icons.check_circle : Icons.error,
                               color: _isTokenValid ? Colors.green : Colors.red,
                             ),
                             const SizedBox(width: 8),
                             GestureDetector(
                               onTap: _clearToken,
                               child: Icon(
                                 Icons.clear,
                                 color: Colors.grey[600],
                                 size: 20,
                               ),
                             ),
                             const SizedBox(width: 8),
                           ],
                         )
                       : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 15,
                  ),
                  labelStyle: TextStyle(color: Colors.grey[600]),
                  counterText: '',
                ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter the verification code';
                }
                if (value.length != 4) {
                  return 'Code must be exactly 4 digits';
                }
                if (!RegExp(r'^[0-9]+$').hasMatch(value)) {
                  return 'Code must contain only numbers';
                }
                return null;
              },
            ),
          ),

          const SizedBox(height: 30),

          // Enhanced Verify Button
          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton(
              onPressed: (_isLoading || !_isTokenValid) ? null : _verifyToken,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD23F8D),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                elevation: 2,
                shadowColor: const Color(0xFFD23F8D).withOpacity(0.5),
              ),
              child: _isLoading
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        ),
                        SizedBox(width: 10),
                        Text(
                          'Verifying...',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    )
                  : const Text(
                      'Verify Code',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
            ),
          ),

          const SizedBox(height: 24),

          // Resend Code Link
          Center(
            child: RichText(
              text: TextSpan(
                text: "Didn't receive the code? ",
                style: TextStyle(color: Colors.grey[600], fontSize: 15),
                children: [
                  TextSpan(
                    text: 'Resend',
                    style: const TextStyle(
                      color: Color(0xFFD23F8D),
                      fontWeight: FontWeight.bold,
                    ),
                    recognizer: TapGestureRecognizer()
                      ..onTap = () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ForgotPasswordPage(),
                          ),
                        );
                      },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}