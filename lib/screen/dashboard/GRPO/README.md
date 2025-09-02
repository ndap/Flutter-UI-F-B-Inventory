# GRPO Module

Modul GRPO (Goods Receipt Purchase Order) untuk mengelola penerimaan barang dari purchase order.

## 📁 Struktur File

```
lib/screen/dashboard/GRPO/
├── grpo_screen.dart              # Screen utama GRPO
├── add_grpo_dialog.dart          # Dialog untuk menambah GRPO baru
├── grpo_detail.dart              # Dialog detail GRPO
├── grpo_utils.dart               # Utility functions
├── grpo_form_utils.dart          # Form utility functions
├── widgets/                      # Komponen UI yang dapat digunakan kembali
│   ├── index.dart                # Export semua widget
│   ├── grpo_table.dart           # Tabel GRPO
│   ├── tabs.dart                 # Tab navigation
│   ├── search_bar.dart           # Search bar
│   ├── form_fields.dart          # Form field components
│   ├── action_buttons.dart       # Action button components
│   ├── dialog_header.dart        # Dialog header
│   ├── pagination.dart           # Pagination widget
│   ├── info_section.dart         # Info section component
│   ├── header.dart               # Header component
│   ├── grpo_card.dart            # GRPO card untuk tablet view
│   ├── dialog_actions.dart       # Dialog action buttons
│   ├── table_components.dart     # Table component helpers
│   ├── status_badge.dart         # Status badge component
│   └── empty_state.dart          # Empty state component
├── index.dart                    # Module exports
├── grpo.dart                     # Module entry point
└── README.md                     # Dokumentasi ini
```

## 🚀 Fitur Utama

### 1. **GRPO Screen** (`grpo_screen.dart`)

- Tampilan utama dengan tab Pending dan Received
- Responsive design untuk desktop dan tablet
- Search dan filter functionality
- Pagination untuk data yang besar

### 2. **Add GRPO Dialog** (`add_grpo_dialog.dart`)

- Form untuk menambah GRPO baru
- Dynamic item management
- File upload untuk packing slip
- Validation dan error handling

### 3. **GRPO Detail Dialog** (`grpo_detail.dart`)

- Detail lengkap purchase order
- Informasi supplier dan items
- Action buttons untuk approval/rejection
- Responsive layout

### 4. **Widget Components** (`widgets/`)

- Reusable UI components
- Consistent styling dan behavior
- Modular design untuk maintainability

## 🛠️ Penggunaan

### Import Module

```dart
import 'package:your_app/screen/dashboard/GRPO/grpo.dart';
```

### Navigasi ke GRPO Screen

```dart
Navigator.push(
  context,
  MaterialPageRoute(builder: (context) => const GRPOScreen()),
);
```

### Menampilkan Add GRPO Dialog

```dart
showDialog(
  context: context,
  builder: (context) => const AddGRPODialog(),
);
```

### Menampilkan GRPO Detail

```dart
showDialog(
  context: context,
  builder: (context) => GRPODetailDialog(purchaseOrder: po),
);
```

## 📱 Responsive Design

### Desktop Layout

- Sidebar navigation
- Full table view
- Advanced filtering options
- Pagination controls

### Tablet Layout

- Card-based view
- Touch-friendly interface
- Optimized spacing
- Swipe gestures

## 🎨 UI Components

### Form Fields

- `GRPOFormField`: Text input field
- `GRPODateField`: Date picker field
- `GRPODropdownField`: Dropdown selection
- `GRPOFileUploadField`: File upload field

### Data Display

- `GRPOTable`: Data table component
- `GRPOCard`: Card view component
- `StatusBadge`: Status indicator
- `InfoSection`: Information display

### Navigation

- `GRPOTabs`: Tab navigation
- `GRPOPagination`: Pagination controls
- `GRPOHeader`: Search dan action buttons

## 🔧 Konfigurasi

### Theme Colors

```dart
// Primary colors
AppTheme.primaryColor
AppTheme.secondaryColor

// Status colors
Color(0xFF10B981)  // Success/Green
Color(0xFFEF4444)  // Error/Red
Color(0xFFF59E0B)  // Warning/Orange
Color(0xFF3B82F6)  // Info/Blue
```

### Spacing

```dart
// Standard spacing
const SizedBox(height: 8)   // Small
const SizedBox(height: 16)  // Medium
const SizedBox(height: 24)  // Large
const SizedBox(height: 32)  // Extra Large
```

## 📊 Data Models

### PurchaseOrder

```dart
class PurchaseOrder {
  final String id;
  final String noPo;
  final String supplier;
  final String date;
  final String status;
  final String? shipper;
  final List<POItem> items;
}
```

### POItem

```dart
class POItem {
  final String itemCode;
  final String itemName;
  final String qty;
  final String unit;
}
```

## 🚦 Status Management

### Status Types

- `pending`: Menunggu approval
- `shipping`: Dalam pengiriman
- `received`: Sudah diterima
- `rejected`: Ditolak

### Status Flow

```
Pending → Shipping → Received
    ↓
  Rejected
```

## 🔍 Search & Filter

### Search Fields

- Purchase Order Number
- Supplier Name
- Item Code/Name
- Status

### Filter Options

- Date Range
- Status
- Supplier
- Item Category

## 📄 File Upload

### Supported Formats

- JPG/JPEG
- PNG
- PDF

### File Size Limit

- Maximum: 5MB

### Upload Fields

- Packing Slip
- Delivery Note
- Invoice

## 🧪 Testing

### Unit Tests

```bash
flutter test test/screen/dashboard/GRPO/
```

### Widget Tests

```bash
flutter test test/screen/dashboard/GRPO/widgets/
```

### Integration Tests

```bash
flutter drive --target=test_driver/app.dart
```

## 🐛 Troubleshooting

### Common Issues

1. **Tab Controller Error**

   - Pastikan `SingleTickerProviderStateMixin` sudah ditambahkan
   - Check `TabController` initialization

2. **File Upload Error**

   - Verify file permissions
   - Check file size limits
   - Ensure supported file formats

3. **State Management Issues**
   - Verify `setState` calls
   - Check widget lifecycle
   - Ensure proper disposal

### Debug Mode

```dart
// Enable debug prints
debugPrint('Debug message');

// Check mounted state
if (mounted) {
  // Safe to call setState
}
```

## 📚 Best Practices

### Code Organization

1. **Separation of Concerns**: UI logic terpisah dari business logic
2. **Component Reusability**: Widget components dapat digunakan kembali
3. **Consistent Naming**: Gunakan naming convention yang konsisten
4. **Error Handling**: Implement proper error handling dan user feedback

### Performance

1. **Lazy Loading**: Load data sesuai kebutuhan
2. **Memory Management**: Dispose controllers dan listeners
3. **Widget Optimization**: Gunakan `const` constructors
4. **Image Caching**: Implement image caching untuk file uploads

### Accessibility

1. **Semantic Labels**: Gunakan semantic labels untuk screen readers
2. **Color Contrast**: Pastikan contrast ratio memenuhi standar
3. **Touch Targets**: Ukuran touch target minimal 44x44 pixels
4. **Keyboard Navigation**: Support keyboard navigation

## 🔄 Maintenance

### Regular Updates

- Update dependencies secara berkala
- Review dan update UI components
- Optimize performance berdasarkan feedback
- Update documentation sesuai perubahan

### Code Review

- Review code sebelum merge
- Check code quality metrics
- Ensure test coverage
- Validate responsive behavior

## 📞 Support

Untuk pertanyaan atau bantuan teknis, silakan hubungi:

- **Developer**: Tim Development
- **Email**: dev@company.com
- **Documentation**: [Internal Wiki](https://wiki.company.com/grpo)

---

**Last Updated**: ${new Date().toLocaleDateString('id-ID')}
**Version**: 1.0.0
**Flutter Version**: 3.16.0+
