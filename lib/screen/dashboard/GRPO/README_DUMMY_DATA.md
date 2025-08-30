# GRPO - Data Dummy Implementation

## Overview

GRPO (Goods Receipt Purchase Order) telah diubah untuk menggunakan data dummy sepenuhnya dan tidak terhubung ke service API backend. Semua data yang ditampilkan adalah data dummy yang di-generate secara otomatis.

## Perubahan yang Dilakukan

### 1. Service Dummy (`grpo_service.dart`)

- **Lokasi**: `lib/services/grpo_service.dart`
- **Fungsi**: Menggantikan semua panggilan API dengan data dummy
- **Fitur**:
  - Generate 50 data dummy dengan status bervariasi (pending, shipping, received)
  - Simulasi delay API (500-1000ms)
  - Support untuk semua operasi CRUD
  - Pagination dan filtering
  - Search functionality
  - Statistics

### 2. Screen Modifikasi (`grpo_screen.dart`)

- **Import**: Menggunakan `PurchaseOrderService` dari service dummy
- **Load Data**: Menggunakan service dummy untuk memuat data
- **Error Handling**: Fallback ke data dummy jika service gagal

### 3. Detail Dialog (`grpo_detail.dart`)

- **Service Integration**: Menggunakan service dummy untuk detail dan operasi
- **Error Handling**: Fallback ke data dummy jika service gagal

### 4. Add Dialog (`add_grpo_dialog.dart`)

- **Service Integration**: Menggunakan service dummy untuk operasi create
- **Validation**: Tetap menggunakan validasi yang sama

## Data Dummy yang Dihasilkan

### Status Variasi

- **Pending**: ~17 data
- **Shipping**: ~17 data
- **Received**: ~16 data

### Informasi yang Dihasilkan

- **ID**: PO-XXX format (PO-001, PO-002, dst)
- **Supplier**: 10 supplier berbeda (PT Supplier Utama, CV Mitra Jaya, dst)
- **Shipper**: 10 shipper berbeda (JNE Express, SiCepat, dst)
- **Date**: Random dalam 90 hari terakhir
- **Items**: 1-5 items per purchase order
- **Item Details**: Item code, name, quantity, unit

### Supplier List

1. PT Supplier Utama
2. CV Mitra Jaya
3. UD Maju Bersama
4. PT Global Supply
5. CV Sukses Mandiri
6. PT Maju Bersama
7. CV Prima Jaya
8. UD Sejahtera
9. PT Mitra Abadi
10. CV Berkah Jaya

### Shipper List

1. JNE Express
2. SiCepat
3. J&T Express
4. Tiki
5. Wahana Express
6. Lion Parcel
7. Ninja Express
8. SAP Express
9. Pandu Logistics
10. Dakota Cargo

## Workflow Status Dummy

### 1. Pending

- **Status**: `pending`
- **Description**: Purchase order yang sudah dibuat tapi belum dikirim

### 2. Shipping

- **Status**: `shipping`
- **Description**: Purchase order yang sedang dalam pengiriman

### 3. Received

- **Status**: `received`
- **Description**: Purchase order yang sudah diterima

## Fitur yang Tetap Berfungsi

### ✅ Berfungsi Penuh

- [x] List semua purchase orders
- [x] Filtering berdasarkan status (Pending/Received)
- [x] Search functionality
- [x] Pagination
- [x] Detail view
- [x] Add new GRPO
- [x] Status badges
- [x] Responsive design (Desktop/Tablet)
- [x] Refresh functionality
- [x] Empty state handling

### ⚠️ Simulasi

- [x] API delay (500-1000ms)
- [x] Error handling
- [x] Loading states
- [x] Success/error messages

## Cara Menggunakan

### 1. List View

```dart
// Data akan otomatis dimuat dari service dummy
GRPOScreen()
```

### 2. Detail View

```dart
// Detail akan diambil dari service dummy
GRPODetailDialog(purchaseOrder: po)
```

### 3. Add New

```dart
// Data akan disimpan ke dummy service
AddGRPODialog()
```

### 4. Service Methods

```dart
// Fetch all purchase orders
await PurchaseOrderService.fetchPendingPO()

// Get by ID
await PurchaseOrderService.getPurchaseOrderById(1)

// Get by status
await PurchaseOrderService.getPurchaseOrdersByStatus('pending')

// Search
await PurchaseOrderService.searchPurchaseOrders('PO-001')

// Create new
await PurchaseOrderService.createPurchaseOrder(
  supplier: 'PT Supplier Utama',
  items: [
    {'itemCode': 'ITEM-001', 'itemName': 'Item 1', 'qty': '10', 'unit': 'PCS'}
  ],
  shipper: 'JNE Express'
)

// Update status
await PurchaseOrderService.updatePurchaseOrderStatus(1, 'received')

// Delete
await PurchaseOrderService.deletePurchaseOrder(1)

// Get statistics
await PurchaseOrderService.getPurchaseOrderStatistics()

// Get with pagination
await PurchaseOrderService.getPurchaseOrdersWithPagination(
  page: 1,
  perPage: 15,
  search: 'PO-001',
  status: 'pending'
)
```

## Keuntungan Implementasi Dummy

### 1. Development

- ✅ Tidak perlu backend untuk testing
- ✅ Data konsisten dan predictable
- ✅ Cepat untuk development UI/UX

### 2. Testing

- ✅ Mudah untuk testing berbagai scenario
- ✅ Data dapat di-reset dengan mudah
- ✅ Tidak ada dependency external

### 3. Demo

- ✅ Cocok untuk demo aplikasi
- ✅ Data selalu tersedia
- ✅ Tidak ada masalah koneksi

## Catatan Penting

### 1. Data Persistence

- Data dummy hanya tersimpan di memory
- Data akan hilang jika aplikasi di-restart
- Tidak ada persistence ke local storage

### 2. Real API Integration

- Untuk integrasi dengan API real, cukup ganti implementasi di `PurchaseOrderService`
- Interface tetap sama, hanya perlu ganti implementasi method

### 3. Performance

- Generate data dummy membutuhkan waktu saat pertama kali
- Setelah itu, data tersimpan di memory dan cepat diakses

## Troubleshooting

### 1. Data Tidak Muncul

- Pastikan `PurchaseOrderService` sudah di-import
- Check console untuk error messages
- Restart aplikasi jika diperlukan

### 2. Service Error

- Service dummy memiliki error handling
- Fallback ke data dummy jika service gagal
- Check console untuk detail error

### 3. Performance Issues

- Data dummy di-generate sekali saat pertama kali
- Jika terlalu banyak data, bisa kurangi jumlah di `_initializeDummyData()`

## Migration ke Real API

Untuk migrasi ke API real, cukup ganti implementasi di `PurchaseOrderService`:

```dart
// Ganti implementasi method dengan HTTP calls
static Future<List<PurchaseOrder>> fetchPendingPO() async {
  // Implementasi HTTP call ke API real
  final response = await http.get('/api/purchase-orders');
  // Parse response dan return
}
```

Interface dan penggunaan di UI tetap sama, hanya implementasi service yang berubah.

## Struktur Data Dummy

### PurchaseOrder Model

```dart
class PurchaseOrder {
  final int id;
  final String noPo;           // PO-001, PO-002, dst
  final String date;           // ISO 8601 format
  final String supplier;       // Nama supplier
  final String status;         // pending, shipping, received
  final String? shipper;       // Nama shipper
  final String createdAt;      // ISO 8601 format
  final String updatedAt;      // ISO 8601 format
  final List<POItem> items;    // List of items
}
```

### POItem Model

```dart
class POItem {
  final int id;
  final String purchaseOrderId;  // PO-XXX
  final String itemCode;         // ITEM-XXX-XX
  final String itemName;         // Item X-X
  final String qty;              // Quantity as string
  final String unit;             // PCS, KG, LITER, BOX, SET
  final String createdAt;        // ISO 8601 format
  final String updatedAt;        // ISO 8601 format
}
```

## Status Color Mapping

- **Pending**: Orange/Warning color
- **Shipping**: Blue/Info color
- **Received**: Green/Success color

## Responsive Design

- **Desktop**: Table view dengan pagination
- **Tablet**: Card view dengan ListView
- **Mobile**: Card view dengan ListView (same as tablet)

## Search & Filter

- **Search**: By PO number, supplier, status, item name/code
- **Filter**: By status (pending, shipping, received)
- **Sort**: By date (default desc), supplier, status
- **Pagination**: Configurable per page (default 15)
