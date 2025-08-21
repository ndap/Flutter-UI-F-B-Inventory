import 'package:flutter/material.dart';
import 'user_detail_dialog.dart';

// Contoh penggunaan UserDetailDialog dengan form input reason
class ExampleUsage extends StatelessWidget {
  const ExampleUsage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('User Detail Dialog Example'),
      ),
      body: Center(
        child: ElevatedButton(
          onPressed: () => _showUserDetailDialog(context),
          child: const Text('Show User Detail Dialog'),
        ),
      ),
    );
  }

  void _showUserDetailDialog(BuildContext context) {
    // Sample user data
    final Map<String, dynamic> sampleUser = {
      'name': 'John Doe',
      'email': 'john.doe@example.com',
      'phone': '+62 812 3456 7890',
      'position': 'Manager',
      'outlet': 'Jakarta Store',
      'registeredDate': '2024-01-15',
      'status': 'pending',
      'avatar': 'JD',
    };

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return UserDetailDialog(
          user: sampleUser,
          onApprove: () {
            Navigator.of(context).pop();
            _handleApprove(context, sampleUser);
          },
          onReject: (String reason) {
            _handleReject(context, sampleUser, reason);
          },
        );
      },
    );
  }

  void _handleApprove(BuildContext context, Map<String, dynamic> user) {
    // Implementasi logika approve user
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('User ${user['name']} has been approved'),
        backgroundColor: Colors.green,
      ),
    );
    
    // TODO: Panggil API untuk approve user
    // await userService.approveUser(user['id']);
  }

  void _handleReject(BuildContext context, Map<String, dynamic> user, String reason) {
    // Implementasi logika reject user dengan reason
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('User ${user['name']} has been rejected\nReason: $reason'),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 4),
      ),
    );
    
    // TODO: Panggil API untuk reject user dengan reason
    // await userService.rejectUser(user['id'], reason);
  }
}