import 'package:flutter/material.dart';
import 'login.dart';
import '/services/auth_service.dart'; // Make sure this path is correct
import 'package:http/http.dart' as http; // Added for API testing
import '/api.dart'; // Added for API testing
import 'dart:convert'; // Added for jsonDecode

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'HAUSSSS Inventory',
      theme: ThemeData(
        primarySwatch: Colors.pink,
        fontFamily: 'Poppins',
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(color: Colors.grey[300]!),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(color: Colors.grey[300]!),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(color: Colors.pink[300]!),
          ),
          contentPadding: EdgeInsets.symmetric(
            vertical: 16.0,
            horizontal: 20.0,
          ),
        ),
      ),
      home: LoginPage(),
    );
  }
}

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});
  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  bool _isLoading = false;

  final _employeeIdController = TextEditingController();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _storeLocationController = TextEditingController();
  final _areaController = TextEditingController();
  final _positionController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // State untuk mengontrol enabled/disabled field
  bool _isStoreLocationEnabled = true;
  bool _isAreaEnabled = true;

  // Method untuk mengupdate state field enabled/disabled berdasarkan position
  void _updateFieldStatesByPosition() {
    setState(() {
      if (_selectedPosition == 'User Outlet') {
        // User Outlet: Disable Area, Enable Store Location
        _isAreaEnabled = false;
        _isStoreLocationEnabled = true;
        // Clear area selection jika ada
        if (_selectedArea != null) {
          _selectedArea = null;
          _areaController.clear();
        }
      } else if (_selectedPosition == 'Area Manager') {
        // Area Manager: Disable Store Location, Enable Area
        _isStoreLocationEnabled = false;
        _isAreaEnabled = true;
        // Clear store location selection jika ada
        if (_selectedStoreLocation != null) {
          _selectedStoreLocation = null;
          _storeLocationController.clear();
        }
      } else {
        // Position kosong: Enable keduanya
        _isStoreLocationEnabled = true;
        _isAreaEnabled = true;
      }
    });
  }

  // Data untuk dropdown Store Location
  List<String> _storeLocationOptions = [
    '', // Empty option
  ];

  // Data untuk dropdown Area
  List<String> _areaOptions = [
    '', // Empty option
  ];

  // Data untuk dropdown Position
  List<String> _positionOptions = [
    '', // Empty option
  ];

  // Selected values untuk dropdown
  String? _selectedStoreLocation;
  String? _selectedArea;
  String? _selectedPosition;

  // Loading states untuk dropdown
  bool _isLoadingPositions = false;
  bool _isLoadingAreas = false;
  bool _isLoadingStoreLocations = false;

  @override
  void initState() {
    super.initState();
    // Add listener to password controller to update UI when password changes
    _passwordController.addListener(() {
      setState(() {});
    });

    // Add listeners untuk store location dan area
    _storeLocationController.addListener(_updateFieldStates);
    _areaController.addListener(_updateFieldStates);

    // Test API connection first
    _testApiConnection();

    // Load data from API
    _loadDropdownData();
  }

  // Method untuk test koneksi API
  Future<void> _testApiConnection() async {
    try {
      debugPrint('Testing API connection...');

      // Test positions endpoint
      final positionsResponse = await http
          .get(
            Uri.parse('${Api.baseUrl}/positions'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 5));

      debugPrint(
        'Positions API Test - Status: ${positionsResponse.statusCode}',
      );
      debugPrint('Positions API Test - Body: ${positionsResponse.body}');

      // Parse response untuk debugging
      if (positionsResponse.statusCode == 200) {
        final data = jsonDecode(positionsResponse.body);
        debugPrint('Positions API Test - Parsed data: $data');
        if (data is List) {
          debugPrint(
            'Positions API Test - Data is List with ${data.length} items',
          );
          for (int i = 0; i < data.length; i++) {
            debugPrint('Positions API Test - Item $i: ${data[i]}');
          }
        }
      }

      // Test areas endpoint
      final areasResponse = await http
          .get(
            Uri.parse('${Api.baseUrl}/areas'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 5));

      debugPrint('Areas API Test - Status: ${areasResponse.statusCode}');
      debugPrint('Areas API Test - Body: ${areasResponse.body}');

      // Test store locations endpoint
      final storeLocationsResponse = await http
          .get(
            Uri.parse('${Api.baseUrl}/store-locations'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 5));

      debugPrint(
        'Store Locations API Test - Status: ${storeLocationsResponse.statusCode}',
      );
      debugPrint(
        'Store Locations API Test - Body: ${storeLocationsResponse.body}',
      );
    } catch (e) {
      debugPrint('API Test - Error: $e');
    }
  }

  // Method untuk memuat data dropdown dari API
  Future<void> _loadDropdownData() async {
    debugPrint('Starting to load dropdown data...');
    final authService = AuthService();

    setState(() {
      _isLoadingPositions = true;
      _isLoadingAreas = true;
      _isLoadingStoreLocations = true;
    });

    try {
      // Load positions
      debugPrint('Loading positions...');
      final positions = await authService.getPositions();
      debugPrint('Received positions: $positions');
      debugPrint('Positions length: ${positions.length}');

      setState(() {
        // Deduplikasi positions dan filter null/empty values
        final uniquePositions = positions
            .where((position) => position.isNotEmpty)
            .toSet()
            .toList();
        debugPrint('Unique positions after filtering: $uniquePositions');
        debugPrint('Unique positions count: ${uniquePositions.length}');

        // Jika data dari API kosong, gunakan fallback data
        if (uniquePositions.isEmpty) {
          _positionOptions = ['', 'User Outlet', 'Area Manager'];
          debugPrint('Using fallback positions: $_positionOptions');
        } else {
          _positionOptions = ['', ...uniquePositions];
          debugPrint('Using API positions: $_positionOptions');
        }
        _isLoadingPositions = false;
      });
      debugPrint('Updated _positionOptions: $_positionOptions');

      // Load areas
      debugPrint('Loading areas...');
      final areas = await authService.getAreas();
      debugPrint('Received areas: $areas');
      setState(() {
        // Deduplikasi areas dan filter null/empty values
        final uniqueAreas = areas
            .where((area) => area.isNotEmpty)
            .toSet()
            .toList();
        debugPrint('Unique areas after filtering: $uniqueAreas');

        // Jika data dari API kosong, gunakan fallback data
        if (uniqueAreas.isEmpty) {
          _areaOptions = ['', 'Jakarta', 'Bandung', 'Surabaya'];
          debugPrint('Using fallback areas: $_areaOptions');
        } else {
          _areaOptions = ['', ...uniqueAreas];
          debugPrint('Using API areas: $_areaOptions');
        }
        _isLoadingAreas = false;
      });
      debugPrint('Updated _areaOptions: $_areaOptions');

      // Load store locations
      debugPrint('Loading store locations...');
      final storeLocations = await authService.getStoreLocations();
      debugPrint('Received store locations: $storeLocations');
      setState(() {
        // Deduplikasi store locations dan filter null/empty values
        final uniqueStoreLocations = storeLocations
            .where((location) => location.isNotEmpty)
            .toSet()
            .toList();
        debugPrint(
          'Unique store locations after filtering: $uniqueStoreLocations',
        );

        // Jika data dari API kosong, gunakan fallback data
        if (uniqueStoreLocations.isEmpty) {
          _storeLocationOptions = [
            '',
            'Haus Jakarta 1',
            'Haus Bandung 1',
            'Haus Surabaya 1',
          ];
          debugPrint('Using fallback store locations: $_storeLocationOptions');
        } else {
          _storeLocationOptions = ['', ...uniqueStoreLocations];
          debugPrint('Using API store locations: $_storeLocationOptions');
        }
        _isLoadingStoreLocations = false;
      });
      debugPrint('Updated _storeLocationOptions: $_storeLocationOptions');
    } catch (e) {
      debugPrint('Error loading dropdown data: $e');
      // Set fallback data jika API gagal
      setState(() {
        _positionOptions = ['', 'User Outlet', 'Area Manager'];
        _areaOptions = ['', 'Jakarta', 'Bandung', 'Surabaya'];
        _storeLocationOptions = [
          '',
          'Haus Jakarta 1',
          'Haus Bandung 1',
          'Haus Surabaya 1',
        ];
        _isLoadingPositions = false;
        _isLoadingAreas = false;
        _isLoadingStoreLocations = false;
      });
    }
  }

  @override
  void dispose() {
    _employeeIdController.dispose();
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _storeLocationController.dispose();
    _areaController.dispose();
    _positionController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // Method untuk mengupdate state field enabled/disabled (mutual exclusive)
  void _updateFieldStates() {
    setState(() {
      // Hanya jalankan mutual exclusive logic jika position belum dipilih
      if (_selectedPosition == null || _selectedPosition!.isEmpty) {
        // Jika store location terisi, disable area
        if (_storeLocationController.text.isNotEmpty) {
          _isAreaEnabled = false;
          _isStoreLocationEnabled = true;
          // Clear area field jika store location terisi
          if (_areaController.text.isNotEmpty) {
            _areaController.clear();
          }
        }
        // Jika area terisi, disable store location
        else if (_areaController.text.isNotEmpty) {
          _isStoreLocationEnabled = false;
          _isAreaEnabled = true;
          // Clear store location field jika area terisi
          if (_storeLocationController.text.isNotEmpty) {
            _storeLocationController.clear();
          }
        }
        // Jika keduanya kosong, enable keduanya
        else {
          _isStoreLocationEnabled = true;
          _isAreaEnabled = true;
        }
      }
      // Jika position sudah dipilih, gunakan logika berdasarkan position
      else {
        _updateFieldStatesByPosition();
      }
    });
  }

  // Helper method to build password requirement indicators
  Widget _buildPasswordRequirement(
    String requirement,
    bool isMet, {
    bool isDesktop = true,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(
            isMet ? Icons.check_circle : Icons.radio_button_unchecked,
            size: isDesktop ? 16 : 14,
            color: isMet ? const Color(0xFF4CAF50) : Colors.grey[400],
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              requirement,
              style: TextStyle(
                fontSize: isDesktop ? 12 : 11,
                color: isMet ? const Color(0xFF4CAF50) : Colors.grey[600],
                fontWeight: isMet ? FontWeight.w500 : FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Method to show success dialog
  void _showSuccessDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: Colors.white,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Success Icon
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: const Color(0xFF4CAF50).withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle,
                    size: 50,
                    color: Color(0xFF4CAF50),
                  ),
                ),
                const SizedBox(height: 24),

                // Title
                const Text(
                  'Pendaftaran Berhasil!',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFD23F8D),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),

                // Message
                const Text(
                  'Pendaftaran akun Anda telah berhasil dan saat ini sedang menunggu persetujuan. Proses verifikasi akan dilakukan dalam waktu maksimal 1x24 jam',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),

                // OK Button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFD23F8D),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      elevation: 0,
                    ),
                    onPressed: () {
                      Navigator.of(context).pop(); // Close dialog
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => LoginPage()),
                      );
                    },
                    child: const Text(
                      'OK',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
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
    // Check if the screen width is less than 800 pixels (mobile view)
    bool isMobile = MediaQuery.of(context).size.width < 800;

    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: false, // Prevent overflow when keyboard appears
      body: SafeArea(
        child: isMobile ? _buildMobileLayout() : _buildDesktopLayout(),
      ),
    );
  }

  // Desktop/Tablet Layout (Side by Side)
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
                  margin: EdgeInsets.only(top: 100),
                  child: Image.asset(
                    'assets/haus.jpg', // Replace with your actual logo image
                    fit: BoxFit.contain,
                  ),
                ),
                SizedBox(height: 40),
                // Illustration
                Expanded(
                  child: Image.asset(
                    'assets/tanganBawah.png', // Replace with your actual illustration image
                    fit: BoxFit.contain,
                    alignment: Alignment.bottomCenter,
                  ),
                ),
              ],
            ),
          ),
        ),

        // Right side with registration form
        Expanded(
          flex: 3,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 40),
            child: SingleChildScrollView(
              child: _buildRegistrationForm(isDesktop: true),
            ),
          ),
        ),
      ],
    );
  }

  // Mobile Layout (Stacked)
  Widget _buildMobileLayout() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: MediaQuery.of(context).size.height,
          ),
          child: IntrinsicHeight(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  // Top spacing
                  const SizedBox(height: 30),

                  // Logo without animation and shadow
                  Container(
                    height: 140,
                    width: 140,
                    padding: const EdgeInsets.all(16),
                    child: Image.asset('assets/haus.jpg', fit: BoxFit.contain),
                  ),

                  const SizedBox(height: 30),

                  // Registration Form Container
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.08),
                          spreadRadius: 5,
                          blurRadius: 15,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: _buildRegistrationForm(isDesktop: false),
                  ),

                  // Spacer to push illustration to bottom
                  const Spacer(),

                  // Bottom illustration as part of scroll content
                  Container(
                    height: 120,
                    width: double.infinity,
                    margin: const EdgeInsets.only(top: 20),
                    child: Image.asset(
                      'assets/tanganBawah.png',
                      fit: BoxFit.contain,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Common Registration Form
  Widget _buildRegistrationForm({required bool isDesktop}) {
    return Column(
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
              Text(
                'Create Account',
                style: TextStyle(
                  fontSize: isDesktop ? 28 : 24,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFFD23F8D),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Join HAUS Inventory Management System',
                style: TextStyle(
                  fontSize: isDesktop ? 16 : 14,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),

        SizedBox(height: isDesktop ? 32 : 24),

        // Registration Form
        Form(
          key: _formKey,
          child: Column(
            children: [
              // Employee ID Field
              Container(
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.grey.withOpacity(0.1)),
                ),
                child: TextFormField(
                  controller: _employeeIdController,
                  decoration: InputDecoration(
                    labelText: 'Employee ID',
                    prefixIcon: const Icon(
                      Icons.badge_outlined,
                      color: Color(0xFFD23F8D),
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 15,
                    ),
                    labelStyle: TextStyle(color: Colors.grey[600]),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your Employee ID';
                    }
                    return null;
                  },
                ),
              ),

              SizedBox(height: isDesktop ? 20 : 16),

              // Full Name Field
              Container(
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.grey.withOpacity(0.1)),
                ),
                child: TextFormField(
                  controller: _fullNameController,
                  decoration: InputDecoration(
                    labelText: 'Full Name',
                    prefixIcon: const Icon(
                      Icons.person_outline,
                      color: Color(0xFFD23F8D),
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 15,
                    ),
                    labelStyle: TextStyle(color: Colors.grey[600]),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your full name';
                    }
                    return null;
                  },
                ),
              ),

              SizedBox(height: isDesktop ? 20 : 16),

              // Email Field
              Container(
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.grey.withOpacity(0.1)),
                ),
                child: TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: 'Email',
                    prefixIcon: const Icon(
                      Icons.email_outlined,
                      color: Color(0xFFD23F8D),
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 15,
                    ),
                    labelStyle: TextStyle(color: Colors.grey[600]),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your email';
                    }
                    if (!RegExp(
                      r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}',
                    ).hasMatch(value)) {
                      return 'Please enter a valid email';
                    }
                    return null;
                  },
                ),
              ),

              SizedBox(height: isDesktop ? 20 : 16),

              // Phone Number Field
              Container(
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.grey.withOpacity(0.1)),
                ),
                child: TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: 'Phone Number',
                    prefixIcon: const Icon(
                      Icons.phone_outlined,
                      color: Color(0xFFD23F8D),
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 15,
                    ),
                    labelStyle: TextStyle(color: Colors.grey[600]),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your phone number';
                    }
                    return null;
                  },
                ),
              ),

              SizedBox(height: isDesktop ? 20 : 16),

              // Store Location Field
              Container(
                decoration: BoxDecoration(
                  color: _isStoreLocationEnabled
                      ? Colors.grey[50]
                      : Colors.grey[200],
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.grey.withOpacity(0.1)),
                ),
                child: _isLoadingStoreLocations
                    ? Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 15,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.store_outlined,
                              color: _isStoreLocationEnabled
                                  ? const Color(0xFFD23F8D)
                                  : Colors.grey[400],
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Loading store locations...',
                              style: TextStyle(
                                color: _isStoreLocationEnabled
                                    ? Colors.grey[600]
                                    : Colors.grey[400],
                                fontSize: 16,
                              ),
                            ),
                            const Spacer(),
                            const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Color(0xFFD23F8D),
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    : DropdownButtonFormField<String>(
                        value: _selectedStoreLocation,
                        decoration: InputDecoration(
                          labelText: 'Store Location',
                          prefixIcon: Icon(
                            Icons.store_outlined,
                            color: _isStoreLocationEnabled
                                ? const Color(0xFFD23F8D)
                                : Colors.grey[400],
                          ),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 15,
                          ),
                          labelStyle: TextStyle(
                            color: _isStoreLocationEnabled
                                ? Colors.grey[600]
                                : Colors.grey[400],
                          ),
                        ),
                        items: _storeLocationOptions.map((String option) {
                          return DropdownMenuItem<String>(
                            value: option.isEmpty ? null : option,
                            child: Text(
                              option.isEmpty ? 'Select Store Location' : option,
                              style: TextStyle(
                                color: option.isEmpty
                                    ? Colors.grey[400]
                                    : Colors.black,
                              ),
                            ),
                          );
                        }).toList(),
                        onChanged: _isStoreLocationEnabled
                            ? (value) {
                                setState(() {
                                  _selectedStoreLocation = value;
                                  _storeLocationController.text = value ?? '';
                                  // Hanya jalankan mutual exclusive logic jika position belum dipilih
                                  if (_selectedPosition == null ||
                                      _selectedPosition!.isEmpty) {
                                    if (value != null && value.isNotEmpty) {
                                      _selectedArea = null;
                                      _areaController.clear();
                                      _isAreaEnabled = false;
                                    } else {
                                      _isAreaEnabled = true;
                                    }
                                  }
                                });
                              }
                            : null,
                        validator: (value) {
                          // Jika position adalah "User Outlet", Store Location wajib diisi
                          if (_selectedPosition == 'User Outlet') {
                            if (_selectedStoreLocation == null ||
                                _selectedStoreLocation!.isEmpty) {
                              return 'Please select a store location';
                            }
                          }
                          // Jika position adalah "Area Manager", Store Location tidak wajib
                          else if (_selectedPosition == 'Area Manager') {
                            return null; // Tidak wajib diisi
                          }
                          // Jika position belum dipilih, tetap wajib (untuk backward compatibility)
                          else {
                            if (_selectedStoreLocation == null ||
                                _selectedStoreLocation!.isEmpty) {
                              return 'Please select a store location';
                            }
                          }
                          return null;
                        },
                      ),
              ),

              SizedBox(height: isDesktop ? 20 : 16),

              // Area Field
              Container(
                decoration: BoxDecoration(
                  color: _isAreaEnabled ? Colors.grey[50] : Colors.grey[200],
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.grey.withOpacity(0.1)),
                ),
                child: _isLoadingAreas
                    ? Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 15,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.location_on_outlined,
                              color: _isAreaEnabled
                                  ? const Color(0xFFD23F8D)
                                  : Colors.grey[400],
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Loading areas...',
                              style: TextStyle(
                                color: _isAreaEnabled
                                    ? Colors.grey[600]
                                    : Colors.grey[400],
                                fontSize: 16,
                              ),
                            ),
                            const Spacer(),
                            const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Color(0xFFD23F8D),
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    : DropdownButtonFormField<String>(
                        value: _selectedArea,
                        decoration: InputDecoration(
                          labelText: 'Area',
                          prefixIcon: Icon(
                            Icons.location_on_outlined,
                            color: _isAreaEnabled
                                ? const Color(0xFFD23F8D)
                                : Colors.grey[400],
                          ),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 15,
                          ),
                          labelStyle: TextStyle(
                            color: _isAreaEnabled
                                ? Colors.grey[600]
                                : Colors.grey[400],
                          ),
                        ),
                        items: _areaOptions.map((String option) {
                          return DropdownMenuItem<String>(
                            value: option.isEmpty ? null : option,
                            child: Text(
                              option.isEmpty ? 'Select Area' : option,
                              style: TextStyle(
                                color: option.isEmpty
                                    ? Colors.grey[400]
                                    : Colors.black,
                              ),
                            ),
                          );
                        }).toList(),
                        onChanged: _isAreaEnabled
                            ? (value) {
                                setState(() {
                                  _selectedArea = value;
                                  _areaController.text = value ?? '';
                                  // Hanya jalankan mutual exclusive logic jika position belum dipilih
                                  if (_selectedPosition == null ||
                                      _selectedPosition!.isEmpty) {
                                    if (value != null && value.isNotEmpty) {
                                      _selectedStoreLocation = null;
                                      _storeLocationController.clear();
                                      _isStoreLocationEnabled = false;
                                    } else {
                                      _isStoreLocationEnabled = true;
                                    }
                                  }
                                });
                              }
                            : null,
                        validator: (value) {
                          // Jika position adalah "Area Manager", Area wajib diisi
                          if (_selectedPosition == 'Area Manager') {
                            if (_selectedArea == null ||
                                _selectedArea!.isEmpty) {
                              return 'Please select an area';
                            }
                          }
                          // Jika position adalah "User Outlet", Area tidak wajib
                          else if (_selectedPosition == 'User Outlet') {
                            return null; // Tidak wajib diisi
                          }
                          // Jika position belum dipilih, tetap wajib (untuk backward compatibility)
                          else {
                            if (_selectedArea == null ||
                                _selectedArea!.isEmpty) {
                              return 'Please select an area';
                            }
                          }
                          return null;
                        },
                      ),
              ),

              SizedBox(height: isDesktop ? 20 : 16),

              // Position Field
              Container(
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.grey.withOpacity(0.1)),
                ),
                child: _isLoadingPositions
                    ? Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 15,
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.work_outline,
                              color: Color(0xFFD23F8D),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Loading positions...',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 16,
                              ),
                            ),
                            const Spacer(),
                            const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Color(0xFFD23F8D),
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    : DropdownButtonFormField<String>(
                        value: _selectedPosition,
                        decoration: InputDecoration(
                          labelText: 'Position',
                          prefixIcon: const Icon(
                            Icons.work_outline,
                            color: Color(0xFFD23F8D),
                          ),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 15,
                          ),
                          labelStyle: TextStyle(color: Colors.grey[600]),
                        ),
                        items: _positionOptions.map((String option) {
                          return DropdownMenuItem<String>(
                            value: option.isEmpty ? null : option,
                            child: Text(
                              option.isEmpty ? 'Select Position' : option,
                              style: TextStyle(
                                color: option.isEmpty
                                    ? Colors.grey[400]
                                    : Colors.black,
                              ),
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedPosition = value;
                            _positionController.text = value ?? '';
                            _updateFieldStatesByPosition(); // Update field states based on selected position
                          });
                        },
                        validator: (value) {
                          if (_selectedPosition == null ||
                              _selectedPosition!.isEmpty) {
                            return 'Please select a position';
                          }
                          return null;
                        },
                      ),
              ),

              SizedBox(height: isDesktop ? 20 : 16),

              // Password Field
              Container(
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.grey.withOpacity(0.1)),
                ),
                child: TextFormField(
                  controller: _passwordController,
                  obscureText: !_isPasswordVisible,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(
                      Icons.lock_outline,
                      color: Color(0xFFD23F8D),
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _isPasswordVisible
                            ? Icons.visibility_off
                            : Icons.visibility,
                        color: Colors.grey[600],
                      ),
                      onPressed: () {
                        setState(() {
                          _isPasswordVisible = !_isPasswordVisible;
                        });
                      },
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 15,
                    ),
                    labelStyle: TextStyle(color: Colors.grey[600]),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your password';
                    }
                    if (value.length < 8) {
                      return 'Password must be at least 8 characters';
                    }

                    // Check for uppercase letter
                    if (!RegExp(r'[A-Z]').hasMatch(value)) {
                      return 'Password must contain at least one uppercase letter';
                    }

                    // Check for lowercase letter
                    if (!RegExp(r'[a-z]').hasMatch(value)) {
                      return 'Password must contain at least one lowercase letter';
                    }

                    // Check for number
                    if (!RegExp(r'[0-9]').hasMatch(value)) {
                      return 'Password must contain at least one number';
                    }

                    // Check for special character
                    if (!RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(value)) {
                      return 'Password must contain at least one special character';
                    }

                    return null;
                  },
                ),
              ),

              // Password Requirements Indicator
              if (_passwordController.text.isNotEmpty)
                Container(
                  margin: const EdgeInsets.only(top: 12),
                  padding: EdgeInsets.all(isDesktop ? 16 : 12),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.withOpacity(0.1)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Password Requirements:',
                        style: TextStyle(
                          fontSize: isDesktop ? 14 : 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[700],
                        ),
                      ),
                      const SizedBox(height: 8),
                      _buildPasswordRequirement(
                        'At least 8 characters',
                        _passwordController.text.length >= 8,
                        isDesktop: isDesktop,
                      ),
                      _buildPasswordRequirement(
                        'Contains uppercase letter (A-Z)',
                        RegExp(r'[A-Z]').hasMatch(_passwordController.text),
                        isDesktop: isDesktop,
                      ),
                      _buildPasswordRequirement(
                        'Contains lowercase letter (a-z)',
                        RegExp(r'[a-z]').hasMatch(_passwordController.text),
                        isDesktop: isDesktop,
                      ),
                      _buildPasswordRequirement(
                        'Contains number (0-9)',
                        RegExp(r'[0-9]').hasMatch(_passwordController.text),
                        isDesktop: isDesktop,
                      ),
                      _buildPasswordRequirement(
                        'Contains special character (!@#\$%^&*)',
                        RegExp(
                          r'[!@#\$%^&*(),.?":{}|<>]',
                        ).hasMatch(_passwordController.text),
                        isDesktop: isDesktop,
                      ),
                    ],
                  ),
                ),

              SizedBox(height: isDesktop ? 20 : 16),

              // Confirm Password Field
              Container(
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.grey.withOpacity(0.1)),
                ),
                child: TextFormField(
                  controller: _confirmPasswordController,
                  obscureText: !_isConfirmPasswordVisible,
                  decoration: InputDecoration(
                    labelText: 'Confirm Password',
                    prefixIcon: const Icon(
                      Icons.lock_outline,
                      color: Color(0xFFD23F8D),
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _isConfirmPasswordVisible
                            ? Icons.visibility_off
                            : Icons.visibility,
                        color: Colors.grey[600],
                      ),
                      onPressed: () {
                        setState(() {
                          _isConfirmPasswordVisible =
                              !_isConfirmPasswordVisible;
                        });
                      },
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 15,
                    ),
                    labelStyle: TextStyle(color: Colors.grey[600]),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please confirm your password';
                    }
                    if (value != _passwordController.text) {
                      return 'Passwords do not match';
                    }
                    return null;
                  },
                ),
              ),

              SizedBox(height: isDesktop ? 32 : 24),

              // Sign Up Button
              SizedBox(
                width: double.infinity,
                height: isDesktop ? 55 : 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD23F8D),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    elevation: 0,
                  ),
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      setState(() {
                        _isLoading = true;
                      });

                      final authService = AuthService();
                      // Validasi tambahan sebelum submit
                      String storeLocation = '';
                      String area = '';

                      // Set nilai berdasarkan position
                      if (_selectedPosition == 'User Outlet') {
                        storeLocation = _selectedStoreLocation ?? '';
                        area = ''; // Area tidak wajib untuk User Outlet
                      } else if (_selectedPosition == 'Area Manager') {
                        storeLocation =
                            ''; // Store Location tidak wajib untuk Area Manager
                        area = _selectedArea ?? '';
                      } else {
                        // Fallback untuk kasus position belum dipilih
                        storeLocation = _selectedStoreLocation ?? '';
                        area = _selectedArea ?? '';
                      }

                      final result = await authService.register(
                        employeeId: _employeeIdController.text,
                        name: _fullNameController.text,
                        email: _emailController.text,
                        phone: _phoneController.text,
                        storeLocation: storeLocation,
                        area: area,
                        position: _selectedPosition ?? '',
                        password: _passwordController.text,
                        passwordConfirmation: _confirmPasswordController.text,
                      );

                      setState(() {
                        _isLoading = false;
                      });

                      if (result['success']) {
                        // ignore: use_build_context_synchronously
                        _showSuccessDialog(context);
                      } else {
                        // ignore: use_build_context_synchronously
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              result['message'] ?? 'Registration failed',
                            ),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    }
                  },
                  child: _isLoading
                      ? const CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        )
                      : Text(
                          'Create Account',
                          style: TextStyle(
                            fontSize: isDesktop ? 18 : 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),

              SizedBox(height: isDesktop ? 24 : 20),

              // Already have an account
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Already have an account? ',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: isDesktop ? 14 : 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => LoginPage()),
                      );
                    },
                    child: Text(
                      'Sign In',
                      style: TextStyle(
                        color: const Color(0xFFD23F8D),
                        fontWeight: FontWeight.bold,
                        fontSize: isDesktop ? 14 : 13,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
