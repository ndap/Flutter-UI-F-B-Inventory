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
        // Kiri - Logo + Ilustrasi
        Expanded(
          flex: 2,
          child: Column(
            children: [
              const SizedBox(height: 80),
              Image.asset('assets/haus.jpg', width: 250),
              const Spacer(),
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

        // Kanan - Form Login
        Expanded(
          flex: 3,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(40.0),
              child: _buildLoginForm(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMobileLayout() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 30),
          Image.asset('assets/haus.jpg', width: 150),
          const SizedBox(height: 20),
          _buildLoginForm(),
          const SizedBox(height: 20),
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
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text('HAUS Inventory', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
        SizedBox(height: 12),
        Text('Login\nHAUS Inventory Management System', style: TextStyle(fontSize: 14, color: Colors.grey[600])),
        SizedBox(height: 24),

        TextFormField(
          controller: _usernameController,
          decoration: InputDecoration(
            labelText: 'EmployeeID/Email/Phone',
            suffixIcon: Icon(Icons.check_circle, color: Colors.pink),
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
            Checkbox(value: true, onChanged: (_) {}),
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
