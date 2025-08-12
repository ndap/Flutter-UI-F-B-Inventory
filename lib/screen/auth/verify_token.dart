import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'forgot_password.dart';
import 'reset_password.dart';
import '../../services/password_reset_service.dart';
import '../../models/password_reset.dart'; // PASTIKAN IMPORT INI ADA
import '../../utils/responsive.dart';

class VerifyTokenPage extends StatefulWidget {
  final String email;

  const VerifyTokenPage({super.key, required this.email});

  @override
  State<VerifyTokenPage> createState() => _VerifyTokenPageState();
}

class _VerifyTokenPageState extends State<VerifyTokenPage> {
  final _formKey = GlobalKey<FormState>();
  final _tokenController = TextEditingController();
  bool _isLoading = false;
  bool _isTokenValid = false;
  bool _isResending = false; // Tambahan untuk loading state resend

  @override
  void initState() {
    super.initState();
    _tokenController.addListener(() {
      setState(() {
        _isTokenValid = PasswordResetService.isValidToken(
          _tokenController.text,
        );
      });
    });
  }

  @override
  void dispose() {
    _tokenController.dispose();
    super.dispose();
  }

  void _clearToken() {
    _tokenController.clear();
    setState(() {
      _isTokenValid = false;
    });
  }

  // Tambahan fungsi untuk resend token
  Future<void> _resendToken() async {
    setState(() {
      _isResending = true;
    });

    try {
      final response = await PasswordResetService.forgotPassword(
        email: widget.email,
      );

      setState(() {
        _isResending = false;
      });

      if (response.status) {
        if (mounted) {
          _showCustomAlert(
            title: 'Kode Terkirim',
            message: 'Kode verifikasi baru telah dikirim ke email Anda.',
            isError: false,
          );
        }
      } else {
        if (mounted) {
          _showCustomAlert(
            title: 'Gagal Mengirim',
            message: response.message,
            isError: true,
          );
        }
      }
    } catch (e) {
      setState(() {
        _isResending = false;
      });

      if (mounted) {
        _showCustomAlert(
          title: 'Kesalahan Koneksi',
          message: 'Tidak dapat terhubung ke server. Silakan periksa koneksi internet Anda dan coba lagi.',
          isError: true,
        );
      }
    }
  }

  Future<void> _verifyToken() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    HapticFeedback.selectionClick();

    setState(() {
      _isLoading = true;
    });

    try {
      // Validasi dengan backend
      final response = await PasswordResetService.verifyToken(
        email: widget.email,
        token: _tokenController.text,
      );

      setState(() {
        _isLoading = false;
      });

      if (response.status) {
        HapticFeedback.heavyImpact();
        if (mounted) {
          _showCustomAlert(
            title: 'Token Valid',
            message: 'Kode verifikasi Anda valid. Silakan buat kata sandi baru.',
            isError: false,
            onOkPressed: () {
              Navigator.of(context).pop();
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
        if (mounted) {
          _showCustomAlert(
            title: 'Token Tidak Valid',
            message: response.message,
            isError: true,
          );
        }
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });

      if (mounted) {
        _showCustomAlert(
          title: 'Kesalahan Koneksi',
          message: 'Tidak dapat terhubung ke server. Silakan periksa koneksi internet Anda dan coba lagi.',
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
                              : const Color(0xFF2E7D32),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Text(
                        message,
                        style: const TextStyle(
                          fontSize: 16,
                          color: Color(0xFF424242),
                          height: 1.5,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: onOkPressed ?? () => Navigator.of(context).pop(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFD23F8D),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'OK',
                            style: TextStyle(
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

  Widget _buildDesktopLayout() {
    return Stack(
      children: [
        Row(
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
            // Right side with form
            Expanded(
              flex: 3,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Center(
                  child: SingleChildScrollView(child: _buildForm()),
                ),
              ),
            ),
          ],
        ),
        // Back button positioned at top left
        Positioned(
          top: 40,
          left: 40,
          child: GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.2),
                    spreadRadius: 2,
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.arrow_back_ios_new,
                color: Color(0xFFD23F8D),
                size: 20,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMobileLayout() {
    return Stack(
      children: [
        SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
            child: Column(
              children: [
                const SizedBox(height: 60), // Space for back button
                // Logo
                Container(
                  height: 160,
                  width: 160,
                  padding: const EdgeInsets.all(16),
                  child: Image.asset('assets/haus.jpg', fit: BoxFit.contain),
                ),
                const SizedBox(height: 40),
                // Form Container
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
                  child: _buildForm(),
                ),
                const SizedBox(height: 40),
                // Illustration
                Image.asset(
                  'assets/tanganBawah.png',
                  height: 150,
                  fit: BoxFit.contain,
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
        // Back button positioned at top left
        Positioned(
          top: 40,
          left: 24,
          child: GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.2),
                    spreadRadius: 2,
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.arrow_back_ios_new,
                color: Color(0xFFD23F8D),
                size: 20,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title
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
          'Enter the 6-digit verification code sent to ${widget.email}',
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey[600],
            height: 1.4,
          ),
        ),
        const SizedBox(height: 40),
        // Form
        Form(
          key: _formKey,
          child: Column(
            children: [
              // Token field
              Container(
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: _isTokenValid
                        ? const Color(0xFFD23F8D)
                        : Colors.grey.withOpacity(0.1),
                  ),
                ),
                child: TextFormField(
                  controller: _tokenController,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 8,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Verification Code',
                    prefixIcon: const Icon(
                      Icons.security,
                      color: Color(0xFFD23F8D),
                    ),
                    suffixIcon: _tokenController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(
                              Icons.clear,
                              color: Colors.grey,
                            ),
                            onPressed: _clearToken,
                          )
                        : null,
                    border: InputBorder.none,
                    counterText: '',
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 15,
                    ),
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter the verification code';
                    }
                    if (!PasswordResetService.isValidToken(value)) {
                      return 'Code must be exactly 6 digits';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(height: 32),
              // Verify button
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _verifyToken,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD23F8D),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          'Verify Code',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 24),
              // Resend code - DIPERBAIKI
              Center(
                child: RichText(
                  text: TextSpan(
                    text: 'Didn\'t receive the code? ',
                    style: TextStyle(color: Colors.grey[600], fontSize: 15),
                    children: [
                      TextSpan(
                        text: _isResending ? 'Sending...' : 'Resend',
                        style: TextStyle(
                          color: _isResending 
                              ? Colors.grey[400] 
                              : const Color(0xFFD23F8D),
                          fontWeight: FontWeight.bold,
                        ),
                        recognizer: _isResending 
                            ? null 
                            : (TapGestureRecognizer()
                                ..onTap = _resendToken),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Responsive.isMobile(context)
            ? _buildMobileLayout()
            : _buildDesktopLayout(),
      ),
    );
  }
}
