import 'package:flutter/material.dart';
import './register.dart';
import 'package:flutter/gestures.dart';


class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _rememberMe = false;

  @override
  Widget build(BuildContext context) {
    bool isMobile = MediaQuery.of(context).size.width < 800;

    return Scaffold(
      backgroundColor: Colors.white,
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
                margin: EdgeInsets.only(top: 100),
                child: Image.asset(
                  'assets/haus.jpg',
                  fit: BoxFit.contain,
                ),
              ),
              SizedBox(height: 40),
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

      // Right side with login form
      Expanded(
        flex: 3,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 40),
          child: Center(
            child: SingleChildScrollView(
              child: _buildLoginForm(),
            ),
          ),
        ),
      ),
    ],
  );
}

// Mobile Layout (Stacked)
Widget _buildMobileLayout() {
  return SingleChildScrollView(
    child: Column(
      children: [
        // Logo
        Container(
          height: 150,
          width: 150,
          padding: EdgeInsets.all(20),
          child: Image.asset(
            'assets/haus.jpg',
            fit: BoxFit.contain,
          ),
        ),
        // Login Form
        Padding(
          padding: EdgeInsets.all(24),
          child: _buildLoginForm(),
        ),
        // Small illustration at bottom
        Container(
          height: 150,
          child: Image.asset(
            'assets/tanganBawah.png',
            fit: BoxFit.contain,
            alignment: Alignment.bottomCenter,
          ),
        ),
      ],
    ),
  );
}

  Widget _buildLoginForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('HAUS Inventory', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
        SizedBox(height: 12),
        SizedBox(height: 16),
        // Register title
        Text(
          'Login',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.grey[800],
          ),
        ),
        Text('HAUS Inventory Management System', style: TextStyle(fontSize: 14, color: Colors.grey[600])),
        SizedBox(height: 24),

        TextFormField(
          controller: _usernameController,
          decoration: InputDecoration(
            labelText: 'EmployeeID/Email/Phone',
          ),
        ),
        SizedBox(height: 16),

        TextFormField(
          controller: _passwordController,
          obscureText: _obscurePassword,
          decoration: InputDecoration(
            labelText: 'Password',
            suffixIcon: IconButton(
              icon: Icon(_obscurePassword ? Icons.visibility : Icons.visibility_off),
              onPressed: () {
                setState(() => _obscurePassword = !_obscurePassword);
              },
            ),
          ),
        ),

        SizedBox(height: 12),
        Row(
          children: [
            Checkbox(
              value: _rememberMe,
              onChanged: (value) {
                setState(() {
                  _rememberMe = value ?? false;
                });
              },
            ),
            Text('Remember me ?'),
            Spacer(),
            TextButton(
              onPressed: () {},
              child: Text('Forget Password', style: TextStyle(color: Colors.pink)),
            ),
          ],
        ),

        SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFFD23F8D),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            ),
            onPressed: () {
              
              // Login logic bisa ditambahkan di sini
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Logging in...')));
            },
            child: Text('Sign In', style: TextStyle(fontSize: 16, color: Colors.white)),
          ),
        ),
        SizedBox(height: 20),
        Center(
          child: RichText(
            text: TextSpan(
              text: 'Don\'t have account? ',
              style: const TextStyle(color: Colors.grey),
              children: [
                TextSpan(
                  text: 'Sign Up',
                  style: const TextStyle(
                    color: Colors.pink,
                    fontWeight: FontWeight.bold,
                  ),
                  recognizer: TapGestureRecognizer()
                    ..onTap = () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => RegisterPage()),
                      );
                    },
                ),
                  ],
                ),
              ),
            ),

              ],
            );
          }
        }
