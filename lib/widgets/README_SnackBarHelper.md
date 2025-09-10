# SnackBarHelper

Widget helper untuk menampilkan snackbar yang konsisten di seluruh aplikasi Flutter.

## Fitur

- ✅ Snackbar Success dengan styling yang konsisten
- ❌ Snackbar Error dengan tombol close otomatis
- ℹ️ Snackbar Info untuk informasi umum
- ⚠️ Snackbar Warning untuk peringatan
- 🔄 Snackbar Loading untuk operasi yang sedang berjalan
- 🎨 Snackbar Custom dengan parameter yang dapat disesuaikan
- 📱 Extension methods untuk kemudahan penggunaan

## Instalasi

Import SnackBarHelper di file yang akan menggunakannya:

```dart
import '../widgets/snackbar_helper.dart';
// atau
import '../widgets/index.dart'; // jika sudah di-export
```

## Penggunaan

### 1. Menggunakan Extension Methods (Direkomendasikan)

```dart
// Success SnackBar
context.showSuccessSnackBar('Data berhasil disimpan!');

// Error SnackBar
context.showErrorSnackBar('Terjadi kesalahan saat memproses data');

// Info SnackBar
context.showInfoSnackBar('Informasi: Data sedang diproses');

// Warning SnackBar
context.showWarningSnackBar('Peringatan: Pastikan data sudah benar');

// Loading SnackBar
context.showLoadingSnackBar('Memproses data...');

// Hide SnackBar
context.hideSnackBar();
```

### 2. Menggunakan SnackBarHelper secara langsung

```dart
// Success
SnackBarHelper.showSuccess(
  context,
  message: 'Data berhasil disimpan!',
  duration: Duration(seconds: 3),
);

// Error
SnackBarHelper.showError(
  context,
  message: 'Terjadi kesalahan',
  duration: Duration(seconds: 4),
);

// Custom
SnackBarHelper.showCustom(
  context,
  message: 'Custom message',
  backgroundColor: Colors.purple,
  icon: Icons.star,
);
```

### 3. SnackBar dengan Action Button

```dart
context.showErrorSnackBar(
  'Error dengan tombol action',
  action: SnackBarAction(
    label: 'Retry',
    textColor: Colors.white,
    onPressed: () {
      // Handle retry action
      context.showInfoSnackBar('Retry button diklik!');
    },
  ),
);
```

### 4. SnackBar dengan Durasi Custom

```dart
context.showSuccessSnackBar(
  'Success message dengan durasi 5 detik',
  duration: Duration(seconds: 5),
);
```

## Contoh Penggunaan dalam Operasi Async

```dart
Future<void> saveData() async {
  try {
    // Menampilkan loading
    context.showLoadingSnackBar('Menyimpan data...');

    // Simulasi API call
    await Future.delayed(Duration(seconds: 2));

    // Menampilkan hasil
    context.showSuccessSnackBar('Data berhasil disimpan!');
  } catch (e) {
    // Menampilkan error
    context.showErrorSnackBar('Gagal menyimpan data: ${e.toString()}');
  }
}
```

## Contoh Penggunaan dalam Form Validation

```dart
void validateForm(String email, String password) {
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
```

## Parameter yang Tersedia

### showSuccess()

- `message` (required): Pesan yang akan ditampilkan
- `duration`: Durasi tampil snackbar (default: 3 detik)
- `action`: Tombol action opsional

### showError()

- `message` (required): Pesan yang akan ditampilkan
- `duration`: Durasi tampil snackbar (default: 4 detik)
- `action`: Tombol action opsional (default: tombol "Tutup")

### showInfo()

- `message` (required): Pesan yang akan ditampilkan
- `duration`: Durasi tampil snackbar (default: 2 detik)
- `action`: Tombol action opsional

### showWarning()

- `message` (required): Pesan yang akan ditampilkan
- `duration`: Durasi tampil snackbar (default: 3 detik)
- `action`: Tombol action opsional

### showCustom()

- `message` (required): Pesan yang akan ditampilkan
- `backgroundColor` (required): Warna background
- `icon` (required): Icon yang akan ditampilkan
- `duration`: Durasi tampil snackbar (default: 3 detik)
- `action`: Tombol action opsional
- `iconColor`: Warna icon (default: putih)

### showLoading()

- `message` (required): Pesan yang akan ditampilkan

## Styling

SnackBarHelper menggunakan styling yang konsisten:

- **Success**: Warna primary dari AppTheme dengan icon check_circle
- **Error**: Warna merah dengan icon error_outline
- **Info**: Warna biru dengan icon info_outline
- **Warning**: Warna orange dengan icon warning_outlined
- **Loading**: Warna abu-abu dengan CircularProgressIndicator

Semua snackbar menggunakan:

- `SnackBarBehavior.floating`
- `borderRadius: 12`
- `margin: 16`
- Icon dan text dengan warna putih
- Font weight 600 untuk text

## Migration dari SnackBar Lama

### Sebelum:

```dart
ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(
    content: Text('Success message'),
    backgroundColor: Colors.green,
  ),
);
```

### Sesudah:

```dart
context.showSuccessSnackBar('Success message');
```

## Tips Penggunaan

1. **Gunakan extension methods** untuk kemudahan dan konsistensi
2. **Gunakan loading snackbar** untuk operasi yang membutuhkan waktu
3. **Gunakan error snackbar dengan action** untuk operasi yang bisa di-retry
4. **Sesuaikan durasi** berdasarkan pentingnya pesan
5. **Gunakan warning** untuk validasi form yang tidak critical
6. **Gunakan info** untuk informasi umum atau status

## File Terkait

- `snackbar_helper.dart` - File utama SnackBarHelper
- `snackbar_helper_example.dart` - Contoh penggunaan lengkap
- `expense_page.dart` - Contoh implementasi di halaman expense
