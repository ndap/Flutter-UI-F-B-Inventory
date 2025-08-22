# Manage Area Outlets

Folder ini berisi halaman dan komponen untuk mengelola area outlets dalam sistem admin. **UI dibuat mirip dan konsisten dengan halaman approveUser.**

## Struktur File

```
manageAreaOutlets/
├── manage_area_outlets.dart          # Halaman utama area outlets
├── outlet_locations_page.dart        # Halaman outlet locations
├── index.dart                        # Export file
├── README.md                         # Dokumentasi ini
└── widgets/                          # Komponen widget
    ├── area_outlet_stats_cards.dart  # Kartu statistik area outlets
    ├── area_outlet_search_bar.dart   # Bar pencarian area outlets
    ├── mobile_area_outlet_card.dart  # Kartu mobile area outlets
    ├── desktop_area_outlet_table.dart # Tabel desktop area outlets
    ├── area_outlet_dialog.dart       # Dialog form area outlets
    ├── outlet_location_stats_cards.dart # Kartu statistik outlet locations
    ├── outlet_location_search_bar.dart  # Bar pencarian outlet locations
    ├── mobile_outlet_location_card.dart # Kartu mobile outlet locations
    ├── desktop_outlet_location_table.dart # Tabel desktop outlet locations
    └── outlet_location_dialog.dart      # Dialog form outlet locations
```

## Fitur Utama

### 1. Manage Area Outlets Page

- **Dashboard Statistik**: Menampilkan total area outlets
- **Pencarian**: Fitur pencarian berdasarkan nama, kode, atau manager area
- **CRUD Operations**: Create, Read, Update area outlets
- **Status Management**: Semua area outlet selalu dalam status active
- **Responsive Design**: Mendukung desktop dan mobile
- **Data Dummy**: 7 area outlets dengan data lengkap untuk testing
- **UI Konsisten**: Menggunakan styling yang sama dengan approveUser

### 2. Outlet Locations Page (NEW!)

- **Navigasi dari Area Outlets**: Klik area outlet untuk melihat outlet locations
- **Dashboard Statistik**: Menampilkan total outlet locations per area
- **Pencarian**: Fitur pencarian berdasarkan nama, alamat, manager, phone, atau email
- **CRUD Operations**: Create, Read, Update outlet locations
- **Data Dummy**: Outlet locations berdasarkan area yang dipilih
- **Responsive Design**: Mendukung desktop dan mobile
- **UI Konsisten**: Menggunakan styling yang sama dengan approveUser

## Data Dummy

### Area Outlets (semua active):

- **Jakarta Central** (JKT-CENT) - 12 outlets - Ahmad Rizki
- **Jakarta South** (JKT-SOUTH) - 8 outlets - Siti Nurhaliza
- **Bandung West** (BDG-WEST) - 15 outlets - Budi Santoso
- **Surabaya East** (SBY-EAST) - 10 outlets - Dewi Sartika
- **Medan Central** (MDN-CENT) - 6 outlets - Rudi Hartono
- **Palembang Central** (PLB-CENT) - 7 outlets - Rina Marlina
- **Denpasar South** (DPS-SOUTH) - 9 outlets - Wayan Suteja

### Outlet Locations per Area:

#### Jakarta Central (JKT-CENT) - 12 outlets:

- Menteng Plaza, Tanah Abang Center, Gambir Station Mall
- Senen Market, Cikini Plaza, Kemayoran Center
- Pasar Baru Mall, Mangga Dua Square, Kota Tua Heritage
- Monas Park Mall, Thamrin Business Center, Sudirman CBD

#### Jakarta South (JKT-SOUTH) - 8 outlets:

- Blok M Plaza, Mall Taman Anggrek, Central Park Mall
- Mall Kelapa Gading, Mall Artha Gading, Mall Taman Palem
- Mall Puri Indah, Mall Taman Sari

## Navigasi dan Interaksi

### Dari Area Outlets ke Outlet Locations:

1. **Klik Area Outlet**: Klik pada nama area outlet di table atau mobile card
2. **Button "View Outlets"**: Klik tombol "View Outlets" di detail dialog
3. **Icon Store**: Klik icon store di action buttons

### Fitur Navigasi:

- **Back Button**: Kembali ke halaman area outlets
- **Breadcrumb**: Menampilkan area yang sedang dilihat
- **Context Aware**: Data outlet locations menyesuaikan area yang dipilih

## Widget Components

### Area Outlets Widgets:

#### 1. AreaOutletStatsCards

Menampilkan statistik total area outlets dalam bentuk kartu dengan styling yang konsisten dengan approveUser.

**Fitur:**

- Total Areas (Biru #3B82F6)
- Layout single card yang clean
- Icon trending_up di kartu
- Styling yang konsisten dengan approveUser

**Props:**

- `totalAreas`: Jumlah total area outlets
- `isMobile`: Boolean untuk layout mobile

#### 2. AreaOutletSearchBar

Bar pencarian dengan fitur clear yang konsisten dengan approveUser.

**Fitur:**

- Pencarian real-time
- Clear button otomatis muncul
- Styling yang konsisten dengan approveUser
- Shadow dan border radius yang sama

#### 3. MobileAreaOutletCard

Kartu untuk tampilan mobile dengan informasi lengkap dan styling yang konsisten.

**Fitur:**

- Informasi area outlet (nama, kode, manager area, outlet count)
- Action buttons (View Outlets, Detail, Edit)
- Layout yang responsif untuk mobile
- Styling yang konsisten dengan approveUser

**Props:**

- `areaOutlet`: Data area outlet
- `onEdit`: Callback untuk edit
- `onViewDetails`: Callback untuk view details
- `onViewOutlets`: Callback untuk view outlet locations

#### 4. DesktopAreaOutletTable

Tabel untuk tampilan desktop dengan kolom lengkap dan styling yang konsisten.

**Fitur:**

- Header dengan background abu-abu (#F9FAFB)
- Kolom: Area Outlet, Manager Area, Outlet Count, Actions
- Action icons dengan tooltip (View Outlets, Detail, Edit)
- Styling yang konsisten dengan approveUser
- Border bottom untuk setiap row

**Props:**

- `areaOutlets`: List data area outlets
- `onEdit`: Callback untuk edit
- `onViewDetails`: Callback untuk view details
- `onViewOutlets`: Callback untuk view outlet locations
- `onAddNew`: Callback untuk tambah baru

#### 5. AreaOutletDialog

Dialog untuk form tambah/edit area dengan styling yang konsisten.

**Fitur:**

- Form input untuk nama, kode, dan manager area
- Validasi required fields
- Styling yang konsisten dengan approveUser
- Header dengan icon dan warna pink (#E91E63)
- Status otomatis active (tidak bisa diubah)

### Outlet Locations Widgets:

#### 1. OutletLocationStatsCards

Menampilkan statistik total outlet locations dalam bentuk kartu dengan styling yang konsisten.

**Fitur:**

- Total Outlets (Biru #3B82F6)
- Layout single card yang clean
- Icon trending_up di kartu
- Styling yang konsisten dengan approveUser

#### 2. OutletLocationSearchBar

Bar pencarian untuk outlet locations dengan fitur clear yang konsisten.

**Fitur:**

- Pencarian real-time berdasarkan nama, alamat, manager, phone, email
- Clear button otomatis muncul
- Styling yang konsisten dengan approveUser

#### 3. MobileOutletLocationCard

Kartu untuk tampilan mobile outlet locations dengan informasi lengkap.

**Fitur:**

- Informasi outlet (nama, alamat, phone, manager, opening hours)
- Action buttons (Detail, Edit)
- Layout yang responsif untuk mobile
- Styling yang konsisten dengan approveUser

#### 4. DesktopOutletLocationTable

Tabel untuk tampilan desktop outlet locations dengan kolom lengkap.

**Fitur:**

- Header dengan background abu-abu (#F9FAFB)
- Kolom: Outlet Name, Address, Manager, Opening Hours, Actions
- Action icons dengan tooltip (Detail, Edit)
- Styling yang konsisten dengan approveUser

#### 5. OutletLocationDialog

Dialog untuk form tambah/edit outlet location dengan styling yang konsisten.

**Fitur:**

- Form input untuk nama, alamat, phone, email, manager, opening hours
- Validasi required fields dan email format
- Area info display di bagian atas
- Styling yang konsisten dengan approveUser

## Struktur Data

### Area Outlet:

```dart
{
  'id': '1',
  'name': 'Jakarta Central',
  'code': 'JKT-CENT',
  'manager_area': 'Ahmad Rizki',
  'status': 'active', // Selalu 'active'
  'created_at': '2024-01-15',
  'outlet_count': 12,
}
```

### Outlet Location:

```dart
{
  'id': '1',
  'name': 'Menteng Plaza',
  'address': 'Jl. Menteng Raya No. 25, Menteng, Jakarta Pusat',
  'phone': '+62-21-1234-5678',
  'email': 'menteng@outlet.com',
  'manager': 'Budi Santoso',
  'status': 'active',
  'opening_hours': '08:00 - 22:00',
  'created_at': '2024-01-15',
  'area_code': 'JKT-CENT',
  'area_name': 'Jakarta Central',
}
```

## Service

Menggunakan `AreaOutletService` untuk operasi API (saat ini menggunakan data dummy):

- `getAllAreaOutlets()` - Ambil semua area
- `getAreaOutletById(id)` - Ambil area berdasarkan ID
- `createAreaOutlet(data)` - Buat area baru
- `updateAreaOutlet(id, data)` - Update area
- `deleteAreaOutlet(id)` - Hapus area

## Penggunaan

### 1. Import halaman utama:

```dart
import 'package:your_app/screen/admin_settings/manageAreaOutlets/manage_area_outlets.dart';
```

### 2. Import outlet locations page:

```dart
import 'package:your_app/screen/admin_settings/manageAreaOutlets/outlet_locations_page.dart';
```

### 3. Gunakan dalam routing:

```dart
// Area Outlets Page
MaterialPageRoute(
  builder: (context) => const ManageAreaOutletsPage(),
)

// Outlet Locations Page
MaterialPageRoute(
  builder: (context) => OutletLocationsPage(areaOutlet: selectedArea),
)
```

## Fitur Demo

- **Loading State**: Simulasi loading 1 detik
- **CRUD Operations**: Create, Read, Update dengan data dummy
- **Search**: Pencarian berdasarkan berbagai field
- **Responsive**: Otomatis menyesuaikan ukuran layar
- **Refresh**: Tombol refresh untuk reload data
- **Navigation**: Navigasi antar halaman yang seamless

## UI Consistency dengan approveUser

Halaman ini menggunakan styling yang **100% konsisten** dengan approveUser:

- **Warna**: Pink (#E91E63) untuk primary, biru (#3B82F6) untuk info
- **Shadow**: `Colors.black.withOpacity(0.1), blurRadius: 4, offset: Offset(0, 2)`
- **Border Radius**: 8px untuk cards
- **Typography**: Font size dan weight yang sama
- **Layout**: Struktur header, search, stats yang identik
- **Components**: Stats cards dengan styling yang sama

## Perubahan dari Versi Sebelumnya

- **Tab Bar dihapus**: Tidak ada lagi pemisahan Active/Inactive
- **Status Toggle dihapus**: Semua area outlet selalu active
- **Data Inactive dihapus**: Hanya menyimpan area outlet active
- **UI disederhanakan**: Fokus pada manajemen area outlet active saja
- **Stats Cards disederhanakan**: Hanya menampilkan total areas
- **Kolom Status dihapus**: Tidak ada lagi kolom status di table
- **Outlet Locations Page ditambahkan**: Halaman baru untuk melihat outlet locations per area
- **Navigasi antar halaman**: Fitur untuk berpindah dari area outlets ke outlet locations

## Catatan

- Data dummy tersedia untuk testing tanpa perlu API
- Semua operasi CRUD menggunakan simulasi delay
- Responsive design otomatis menyesuaikan ukuran layar
- Halaman ini memerlukan autentikasi user (dapat di-bypass untuk demo)
- **UI dibuat benar-benar mirip dengan approveUser untuk konsistensi**
- **Semua area outlet selalu dalam status active**
- **Stats cards hanya menampilkan total areas**
- **Table tidak memiliki kolom status**
- **Outlet locations page tersedia untuk setiap area outlet**
- **Navigasi seamless antar halaman area outlets dan outlet locations**
