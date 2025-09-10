import 'package:flutter/material.dart';
import 'snackbar_helper.dart';

/// Contoh penggunaan SnackBarHelper
/// File ini menunjukkan berbagai cara menggunakan SnackBarHelper
class SnackBarHelperExample extends StatelessWidget {
  const SnackBarHelperExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SnackBar Helper Examples')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Contoh Penggunaan SnackBarHelper',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            // Success SnackBar
            ElevatedButton(
              onPressed: () {
                // Menggunakan extension method (cara yang paling mudah)
                context.showSuccessSnackBar('Data berhasil disimpan!');
              },
              child: const Text('Show Success SnackBar'),
            ),
            const SizedBox(height: 10),

            // Error SnackBar
            ElevatedButton(
              onPressed: () {
                // Menggunakan extension method
                context.showErrorSnackBar(
                  'Terjadi kesalahan saat memproses data',
                );
              },
              child: const Text('Show Error SnackBar'),
            ),
            const SizedBox(height: 10),

            // Info SnackBar
            ElevatedButton(
              onPressed: () {
                // Menggunakan extension method
                context.showInfoSnackBar('Informasi: Data sedang diproses');
              },
              child: const Text('Show Info SnackBar'),
            ),
            const SizedBox(height: 10),

            // Warning SnackBar
            ElevatedButton(
              onPressed: () {
                // Menggunakan extension method
                context.showWarningSnackBar(
                  'Peringatan: Pastikan data sudah benar',
                );
              },
              child: const Text('Show Warning SnackBar'),
            ),
            const SizedBox(height: 10),

            // Loading SnackBar
            ElevatedButton(
              onPressed: () {
                // Menggunakan extension method
                context.showLoadingSnackBar('Memproses data...');
              },
              child: const Text('Show Loading SnackBar'),
            ),
            const SizedBox(height: 20),

            const Divider(),
            const SizedBox(height: 10),

            const Text(
              'Menggunakan SnackBarHelper secara langsung:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            // Custom SnackBar
            ElevatedButton(
              onPressed: () {
                // Menggunakan SnackBarHelper secara langsung
                SnackBarHelper.showCustom(
                  context,
                  message: 'Custom message dengan warna ungu',
                  backgroundColor: Colors.purple,
                  icon: Icons.star,
                );
              },
              child: const Text('Show Custom SnackBar'),
            ),
            const SizedBox(height: 10),

            // SnackBar dengan action
            ElevatedButton(
              onPressed: () {
                // SnackBar dengan action button
                context.showErrorSnackBar(
                  'Error dengan tombol action',
                  action: SnackBarAction(
                    label: 'Retry',
                    textColor: Colors.white,
                    onPressed: () {
                      context.showInfoSnackBar('Retry button diklik!');
                    },
                  ),
                );
              },
              child: const Text('Show SnackBar with Action'),
            ),
            const SizedBox(height: 10),

            // SnackBar dengan durasi custom
            ElevatedButton(
              onPressed: () {
                // SnackBar dengan durasi yang lebih lama
                context.showSuccessSnackBar(
                  'Success message dengan durasi 5 detik',
                  duration: const Duration(seconds: 5),
                );
              },
              child: const Text('Show SnackBar with Custom Duration'),
            ),
            const SizedBox(height: 20),

            const Divider(),
            const SizedBox(height: 10),

            const Text(
              'Contoh dalam operasi async:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            // Simulasi operasi async
            ElevatedButton(
              onPressed: () async {
                // Menampilkan loading
                context.showLoadingSnackBar('Mengirim data...');

                // Simulasi delay
                await Future.delayed(const Duration(seconds: 2));

                // Menampilkan hasil
                context.showSuccessSnackBar('Data berhasil dikirim!');
              },
              child: const Text('Simulate Async Operation'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Contoh penggunaan dalam operasi CRUD
class CrudExample {
  static Future<void> createData(BuildContext context) async {
    try {
      // Simulasi API call
      await Future.delayed(const Duration(seconds: 1));

      // Success
      context.showSuccessSnackBar('Data berhasil dibuat!');
    } catch (e) {
      // Error
      context.showErrorSnackBar('Gagal membuat data: ${e.toString()}');
    }
  }

  static Future<void> updateData(BuildContext context) async {
    try {
      // Simulasi API call
      await Future.delayed(const Duration(seconds: 1));

      // Success
      context.showSuccessSnackBar('Data berhasil diperbarui!');
    } catch (e) {
      // Error
      context.showErrorSnackBar('Gagal memperbarui data: ${e.toString()}');
    }
  }

  static Future<void> deleteData(BuildContext context) async {
    try {
      // Simulasi API call
      await Future.delayed(const Duration(seconds: 1));

      // Success
      context.showSuccessSnackBar('Data berhasil dihapus!');
    } catch (e) {
      // Error
      context.showErrorSnackBar('Gagal menghapus data: ${e.toString()}');
    }
  }
}

/// Contoh penggunaan dalam form validation
class FormValidationExample {
  static void validateForm(
    BuildContext context,
    String email,
    String password,
  ) {
    if (email.isEmpty) {
      context.showErrorSnackBar('Email tidak boleh kosong');
      return;
    }

    if (password.isEmpty) {
      context.showErrorSnackBar('Password tidak boleh kosong');
      return;
    }

    if (password.length < 6) {
      context.showWarningSnackBar('Password minimal 6 karakter');
      return;
    }

    if (!email.contains('@')) {
      context.showErrorSnackBar('Format email tidak valid');
      return;
    }

    // Jika semua validasi berhasil
    context.showSuccessSnackBar('Form valid, data dapat disimpan');
  }
}
