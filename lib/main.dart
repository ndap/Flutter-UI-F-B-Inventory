import 'package:flutter/material.dart';
import './screen/auth/login.dart'; // Add this line to import the LoginPage

void main() {
  runApp(Haus());
}

class Haus extends StatelessWidget {
  const Haus({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(title: 'Haus', home: LoginPage());
  }
}
