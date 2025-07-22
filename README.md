# 📦 HAUS Inventory Management System

<div align="center">
  <img src="https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter">
  <img src="https://img.shields.io/badge/Laravel-FF2D20?style=for-the-badge&logo=laravel&logoColor=white" alt="Laravel">
  <img src="https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart">
  <img src="https://img.shields.io/badge/API-REST-green?style=for-the-badge" alt="REST API">
</div>

<div align="center">
  <h3>🎯 Comprehensive Inventory Management Solution</h3>
  <p>Aplikasi manajemen inventori modern yang dibangun dengan Flutter dan Laravel API, dirancang untuk mengelola stok barang, pembelian, transfer, dan operasi inventori lainnya secara efisien.</p>
</div>

---

## 🌟 Fitur Utama

### 🔐 **Autentikasi & Keamanan**
- Login dan registrasi dengan validasi
- JWT token authentication
- Role-based access control
- Session management dengan SharedPreferences

### 📊 **Dashboard Interaktif**
- Overview statistik inventori real-time
- Quick access ke semua modul
- Responsive design untuk desktop dan mobile
- Animasi dan transisi yang smooth

### 💰 **Direct Purchase Management**
- Pembuatan purchase order langsung
- Multi-level approval workflow
- Tracking status pembelian real-time
- Detail management supplier dan item
- Export dan print functionality

### 📦 **GRPO (Goods Receipt Purchase Order)**
- Penerimaan barang dari purchase order
- Validasi quantity dan quality control
- Automatic inventory update
- Integration dengan purchase order system
- Barcode scanning support

### 🔄 **Transfer Stock Management**
- **Transfer In**: Penerimaan barang dari lokasi lain
- **Transfer Out**: Pengiriman barang ke lokasi lain
- Real-time tracking dan monitoring
- Multi-location inventory management
- Approval workflow untuk transfer

### 📋 **Material Request System**
- Permintaan material dari berbagai departemen
- Automated approval workflow
- Stock availability checking
- Priority-based request handling

### 📊 **Stock Opname**
- Physical stock counting tools
- Variance analysis dan reporting
- Automatic stock adjustment
- Discrepancy tracking dan resolution

### 🗑️ **Waste Management**
- Tracking barang rusak dan expired
- Waste disposal documentation
- Cost analysis dan reporting
- Environmental compliance tracking

### 📈 **Inventory Reports & Analytics**
- Comprehensive stock level reports
- Movement history dan trends
- Financial analysis dan costing
- Export ke Excel, PDF, dan CSV
- Custom report builder

### 🧮 **Material Calculate**
- Advanced kalkulasi kebutuhan material
- Cost estimation dan budgeting
- Planning tools dan forecasting
- BOM (Bill of Materials) management

### 📱 **Inbound MTP (Material Transfer Planning)**
- Material Transfer Planning system
- Inbound logistics management
- Route optimization
- Delivery scheduling

### ⚙️ **Account & Settings**
- User profile management
- Application preferences
- Notification settings
- Theme customization

### ❓ **Help & Support**
- Comprehensive user documentation
- Interactive FAQ section
- In-app support chat
- Video tutorials

---

## 🛠️ Teknologi yang Digunakan

### **Frontend (Flutter)**
```yaml
Flutter SDK: ^3.8.1
Dependencies:
  - http: ^0.13.5              # API communication
  - shared_preferences: ^2.0.15 # Local storage
  - file_picker: ^8.0.0+1      # File handling
  - image_picker: ^0.8.4+4     # Image handling
  - cached_network_image: ^3.2.0 # Image caching
  - intl: ^0.19.0              # Internationalization
  - cupertino_icons: ^1.0.8    # iOS style icons
```

### **Backend**
- **Laravel API** (http://192.168.1.12:8000)
- RESTful API architecture
- JSON data exchange
- MySQL database

### **Design Patterns**
- **MVC Architecture**
- **Service Layer Pattern**
- **Repository Pattern**
- **Responsive Design**
- **State Management**

---

## 📁 Struktur Project

```
haus/
├── 📱 lib/
│   ├── 🔧 api.dart                    # API configuration
│   ├── 🚀 main.dart                   # Entry point aplikasi
│   ├── 📋 config/
│   │   └── routes.dart                # Route definitions
│   ├── 📊 models/                     # Data models
│   │   ├── direct_purchase.dart       # Direct purchase model
│   │   ├── grpo.dart                  # GRPO model
│   │   └── transfer.dart              # Transfer model
│   ├── 🖥️ screen/                     # UI Screens
│   │   ├── auth/                      # Authentication screens
│   │   │   └── login.dart
│   │   └── dashboard/                 # Main application screens
│   │       ├── dashboard.dart         # Main dashboard
│   │       ├── direct_purchase.dart   # Direct purchase screen
│   │       ├── grpo.dart             # GRPO screen
│   │       ├── transfer_stock.dart    # Transfer stock screen
│   │       ├── material_request.dart  # Material request screen
│   │       ├── stock_opname.dart     # Stock opname screen
│   │       ├── waste.dart            # Waste management screen
│   │       ├── inventory_report.dart # Inventory reports
│   │       ├── material_calculate.dart # Material calculator
│   │       ├── inbound_mtp.dart      # Inbound MTP
│   │       ├── account_and_setting.dart # Settings
│   │       └── help.dart             # Help & support
│   ├── 🔧 services/                   # Business logic services
│   │   ├── auth_service.dart          # Authentication service
│   │   ├── direct_purchase_service.dart # Direct purchase service
│   │   └── grpo_service.dart          # GRPO service
│   ├── 🛠️ utils/                      # Utility functions
│   │   ├── number_utils.dart          # Number formatting
│   │   └── responsive.dart            # Responsive utilities
│   └── 🎨 widgets/                    # Reusable widgets
│       └── dashboard/                 # Dashboard widgets
├── 📱 android/                        # Android configuration
├── 🍎 ios/                           # iOS configuration
├── 🌐 web/                           # Web configuration
├── 🖥️ windows/                       # Windows configuration
├── 🐧 linux/                         # Linux configuration
├── 🍎 macos/                         # macOS configuration
└── 📄 pubspec.yaml                   # Dependencies
```

---

## 🚀 Instalasi dan Setup

### **Prerequisites**
- Flutter SDK (^3.8.1)
- Dart SDK
- Android Studio / VS Code
- Laravel backend server
- Git

### **Langkah Instalasi**

1. **Clone Repository**
   ```bash
   git clone [repository-url]
   cd haus
   ```

2. **Install Dependencies**
   ```bash
   flutter pub get
   ```

3. **Konfigurasi API**
   
   Edit file `lib/api.dart`:
   ```dart
   class Api {
     static const String baseUrl = 'http://your-backend-url:8000/api';
   }
   ```

4. **Setup Backend**
   
   Pastikan Laravel backend berjalan dengan endpoint:
   ```
   POST /api/register          # User registration
   POST /api/login             # User authentication
   GET  /api/direct-purchases  # Get direct purchases
   POST /api/direct-purchases  # Create direct purchase
   GET  /api/grpo             # Get GRPO data
   POST /api/grpo             # Create GRPO
   GET  /api/transfers        # Get transfers
   POST /api/transfers        # Create transfer
   ```

5. **Run Aplikasi**
   ```bash
   # Development mode
   flutter run
   
   # Release mode
   flutter run --release
   
   # Specific platform
   flutter run -d chrome      # Web
   flutter run -d windows     # Windows
   ```

---

## 📱 Platform Support

| Platform | Status | Notes |
|----------|--------|---------|
| 📱 Android | ✅ Supported | API 21+ |
| 🍎 iOS | ✅ Supported | iOS 11+ |
| 🌐 Web | ✅ Supported | Modern browsers |
| 🖥️ Windows | ✅ Supported | Windows 10+ |
| 🍎 macOS | ✅ Supported | macOS 10.14+ |
| 🐧 Linux | ✅ Supported | Ubuntu 18.04+ |

---

## 🎨 Fitur UI/UX

### **Responsive Design**
- **Mobile First Approach**
- **Tablet Optimized Layout**
- **Desktop Full Experience**
- **Adaptive Navigation**
- **Dynamic Sidebar**

### **Theme Support**
- Light theme (default)
- Dark theme
- System theme following
- Custom color schemes

### **Accessibility**
- Screen reader support
- High contrast mode
- Font size adjustment
- Keyboard navigation

---

## 🔧 Development

### **Code Structure**
```dart
// Example service implementation
class DirectPurchaseService {
  final String baseUrl = Api.baseUrl;
  
  Future<List<DirectPurchase>> getDirectPurchases() async {
    // Implementation
  }
  
  Future<DirectPurchase> createDirectPurchase(DirectPurchase purchase) async {
    // Implementation
  }
}
```

### **State Management**
- StatefulWidget untuk local state
- Provider pattern untuk global state
- SharedPreferences untuk persistent data

### **API Integration**
- HTTP package untuk REST API calls
- JSON serialization/deserialization
- Error handling dan retry logic
- Caching untuk offline support

---

## 🤝 Kontribusi

1. **Fork Repository**
2. **Create Feature Branch**
   ```bash
   git checkout -b feature/amazing-feature
   ```
3. **Commit Changes**
   ```bash
   git commit -m 'Add some amazing feature'
   ```
4. **Push to Branch**
   ```bash
   git push origin feature/amazing-feature
   ```
5. **Create Pull Request**

### **Coding Standards**
- Follow Dart/Flutter style guide
- Use meaningful variable names
- Add comments untuk complex logic
- Write unit tests untuk new features

---

## 📄 Lisensi

Project ini menggunakan [MIT License](LICENSE).

---

## 👥 Tim Pengembang

- **Frontend Developer**: Flutter Development Team
- **Backend Developer**: Laravel API Team
- **UI/UX Designer**: Design Team
- **QA Engineer**: Quality Assurance Team

---

## 📞 Kontak & Support

- 📧 **Email**: support@haus-inventory.com
- 🌐 **Website**: [haus-inventory.com](https://haus-inventory.com)
- 📱 **WhatsApp**: +62 xxx-xxxx-xxxx
- 💬 **Telegram**: @haus_support

---

<div align="center">
  <h3>🎯 HAUS Inventory Management System</h3>
  <p><em>Solusi lengkap untuk manajemen inventori modern dan efisien</em></p>
  
  <img src="https://img.shields.io/badge/Made%20with-❤️-red?style=for-the-badge" alt="Made with Love">
  <img src="https://img.shields.io/badge/Flutter-Powered-blue?style=for-the-badge" alt="Flutter Powered">
</div>
