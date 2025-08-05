# Sidebar Component

Komponen sidebar yang menyesuaikan tampilan berdasarkan status user (approved/pending).

## Fitur

### Status-based Menu Display

- **Approved Users**: Akses penuh ke semua menu
- **Pending Users**: Hanya menu terbatas (Dashboard, Account & Settings, Logout)

### Visual Indicators

- Badge "PENDING" untuk user dengan status pending
- Info box yang menunjukkan status akun pending
- Pesan error saat mencoba mengakses fitur yang dibatasi

## Menu yang Tersedia

### Untuk User Approved:

- ✅ Dashboard
- ✅ Purchasing
  - Direct Purchase
  - Inbound MTP
  - GRPO
- ✅ Stock Management
  - Transfer Stock
  - Material Request
  - Stock Opname
  - Material Calculate
  - Waste
- ✅ Inventory Report
- ✅ Account & Settings
- ✅ Help
- ✅ Logout

### Untuk User Pending:

- ✅ Dashboard
- ✅ Account & Settings
- ✅ Logout
- ❌ Semua menu lainnya (dengan pesan error)

## Implementasi

### Status Detection

```dart
// Check if user is pending
bool _isUserPending() {
  return _userStatus == 'pending';
}
```

### Conditional Menu Rendering

```dart
// Show full menu only for approved users
if (!_isUserPending()) ...[
  // All menu items for approved users
],
```

### Navigation Restriction

```dart
// For pending users, only allow navigation to specific routes
if (_isUserPending()) {
  final allowedRoutes = ['/dashboard', '/account_settings'];
  if (!allowedRoutes.contains(route)) {
    // Show restricted access message
    return;
  }
}
```

## Visual Elements

### Pending Status Badge

- Lokasi: User profile section
- Warna: Orange
- Text: "PENDING"

### Status Info Box

- Lokasi: Di bawah store info
- Warna: Orange dengan opacity
- Icon: info_outline
- Text: "Akun Pending" dan "Akses terbatas"

### Error Message

- Tampil saat user pending mencoba akses fitur terbatas
- Warna: Orange
- Icon: lock_outline
- Text: "Fitur ini hanya tersedia untuk akun yang sudah disetujui"

## Data Flow

1. **Load User Data**: Sidebar memuat data user dari AuthService
2. **Extract Status**: Mengambil status user dari response
3. **Conditional Rendering**: Menampilkan menu berdasarkan status
4. **Navigation Control**: Membatasi navigasi untuk user pending

## Error Handling

- Fallback ke status "approved" jika data tidak tersedia
- Graceful handling untuk data user yang tidak lengkap
- User-friendly error messages untuk akses terbatas

## Integrasi

Sidebar terintegrasi dengan:

- `AuthService` untuk data user
- `SharedPreferences` untuk data lokal
- Navigation system untuk routing
- SnackBar untuk feedback user
