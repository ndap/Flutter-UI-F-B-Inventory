# 📦 Branding Haus Inventory Management System

<div align="center">
  <img src="https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter">
  <img src="https://img.shields.io/badge/Laravel-FF2D20?style=for-the-badge&logo=laravel&logoColor=white" alt="Laravel">
  <img src="https://img.shields.io/badge/MySQL-005C84?style=for-the-badge&logo=mysql&logoColor=white" alt="MySQL">
  <img src="https://img.shields.io/badge/Docker-2496ED?style=for-the-badge&logo=docker&logoColor=white" alt="Docker">
</div>

<div align="center">
  <h3>🎯 Modern Inventory Management Solution for Creative Agencies</h3>
  <p>A comprehensive inventory management system built specifically for Branding Haus, featuring real-time tracking, analytics, and seamless workflow integration.</p>
</div>

---

## 🌟 Features

### 📱 Mobile Application (Flutter)
- **📊 Real-time Dashboard** - Live inventory metrics and analytics
- **🔍 Smart Search & Filter** - Advanced search with barcode scanning
- **📦 Inventory Tracking** - Add, edit, and manage inventory items
- **📈 Analytics & Reports** - Comprehensive reporting dashboard
- **🔔 Smart Notifications** - Low stock alerts and system notifications
- **👥 Multi-user Support** - Role-based access control
- **🌙 Dark/Light Theme** - Adaptive UI with theme switching
- **📱 Offline Support** - Works seamlessly without internet connection

### 🖥️ Backend API (Laravel)
- **🚀 RESTful API** - Clean and well-documented API endpoints
- **🔐 JWT Authentication** - Secure token-based authentication
- **📊 Advanced Analytics** - Detailed inventory insights and trends
- **📧 Email Notifications** - Automated alerts and reports
- **🔄 Real-time Sync** - Instant data synchronization
- **📋 Audit Logs** - Complete activity tracking
- **🔧 Admin Panel** - Web-based administration interface
- **📤 Export Features** - CSV, Excel, and PDF export options

---

## 🏗️ Architecture Overview

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│                 │    │                 │    │                 │
│  Flutter App    │◄──►│  Laravel API    │◄──►│    Database     │
│  (Mobile UI)    │    │   (Backend)     │    │    (MySQL)      │
│                 │    │                 │    │                 │
└─────────────────┘    └─────────────────┘    └─────────────────┘
```

### Tech Stack
- **Frontend**: Flutter 3.x, Dart
- **Backend**: Laravel 10.x, PHP 8.x
- **Database**: MySQL 8.0
- **Authentication**: JWT (JSON Web Tokens)
- **Storage**: Local Storage + Cloud Storage
- **Notifications**: Firebase Cloud Messaging
- **Containerization**: Docker

---

## 📋 Prerequisites

Before you begin, ensure you have the following installed:

- **Flutter**: >= 3.0.0 ([Installation Guide](https://flutter.dev/docs/get-started/install))
- **PHP**: >= 8.1
- **Composer**: Latest version
- **Node.js**: >= 16.x
- **MySQL**: >= 8.0
- **Git**: Latest version

---

## 🚀 Quick Start

### 1. Clone the Repository
```bash
git clone https://github.com/brandinghaus/inventory-management.git
cd inventory-management
```

### 2. Backend Setup (Laravel)
```bash
# Navigate to backend directory
cd backend

# Install PHP dependencies
composer install

# Copy environment file
cp .env.example .env

# Generate application key
php artisan key:generate

# Configure your database in .env file
# DB_DATABASE=brandinghaus_inventory
# DB_USERNAME=your_username
# DB_PASSWORD=your_password

# Run database migrations
php artisan migrate

# Seed the database with sample data
php artisan db:seed

# Generate JWT secret
php artisan jwt:secret

# Start the development server
php artisan serve
```

### 3. Frontend Setup (Flutter)
```bash
# Navigate to frontend directory
cd ../frontend

# Install Flutter dependencies
flutter pub get

# Configure API endpoint in lib/config/api_config.dart
# const String BASE_URL = 'http://your-api-url/api';

# Run the app
flutter run
```

---

## 🐳 Docker Setup

For a containerized setup:

```bash
# Clone and navigate to project
git clone https://github.com/brandinghaus/inventory-management.git
cd inventory-management

# Build and start containers
docker-compose up -d

# Run migrations
docker-compose exec backend php artisan migrate --seed

# Access the application
# API: http://localhost:8000
# Frontend: Use flutter run or build APK
```

---

## 📁 Project Structure

```
inventory-management/
├── 📱 frontend/                 # Flutter mobile application
│   ├── lib/
│   │   ├── config/             # Configuration files
│   │   ├── models/             # Data models
│   │   ├── services/           # API services
│   │   ├── screens/            # UI screens
│   │   ├── widgets/            # Reusable widgets
│   │   └── utils/              # Utility functions
│   ├── assets/                 # Images, fonts, etc.
│   └── pubspec.yaml           # Flutter dependencies
│
├── 🖥️ backend/                  # Laravel API backend
│   ├── app/
│   │   ├── Http/Controllers/   # API controllers
│   │   ├── Models/             # Eloquent models
│   │   ├── Services/           # Business logic
│   │   └── Middleware/         # Custom middleware
│   ├── database/
│   │   ├── migrations/         # Database migrations
│   │   └── seeders/            # Data seeders
│   ├── routes/                 # API routes
│   └── composer.json          # PHP dependencies
│
├── 🐳 docker/                   # Docker configuration
├── 📚 docs/                     # Documentation
└── 🔧 scripts/                  # Deployment scripts
```

---

## 🔌 API Endpoints

### Authentication
```http
POST   /api/auth/login          # User login
POST   /api/auth/register       # User registration
POST   /api/auth/logout         # User logout
GET    /api/auth/me             # Get current user
```

### Inventory Management
```http
GET    /api/inventory           # Get all inventory items
POST   /api/inventory           # Create new item
GET    /api/inventory/{id}      # Get specific item
PUT    /api/inventory/{id}      # Update item
DELETE /api/inventory/{id}      # Delete item
GET    /api/inventory/search    # Search items
```

### Analytics & Reports
```http
GET    /api/analytics/dashboard # Dashboard data
GET    /api/reports/inventory   # Inventory reports
GET    /api/reports/export      # Export data
```

For complete API documentation, visit: `http://your-api-url/api/documentation`

---

## 🧪 Testing

### Backend Testing
```bash
cd backend

# Run all tests
php artisan test

# Run specific test suite
php artisan test --testsuite=Feature

# Generate coverage report
php artisan test --coverage
```

### Frontend Testing
```bash
cd frontend

# Run unit tests
flutter test

# Run integration tests
flutter test integration_test/

# Generate coverage
flutter test --coverage
```

---

## 📦 Building for Production

### Android APK
```bash
cd frontend
flutter build apk --release
```

### iOS Build
```bash
cd frontend
flutter build ios --release
```

### Backend Deployment
```bash
cd backend

# Optimize for production
composer install --optimize-autoloader --no-dev
php artisan config:cache
php artisan route:cache
php artisan view:cache
```

---

## 🔧 Configuration

### Environment Variables

#### Backend (.env)
```env
APP_NAME="Branding Haus Inventory"
APP_ENV=production
APP_DEBUG=false
APP_URL=https://your-domain.com

DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=brandinghaus_inventory
DB_USERNAME=your_username
DB_PASSWORD=your_password

JWT_SECRET=your_jwt_secret
JWT_TTL=1440

MAIL_MAILER=smtp
MAIL_HOST=your_smtp_host
MAIL_PORT=587
MAIL_USERNAME=your_email
MAIL_PASSWORD=your_password
```

#### Frontend (lib/config/api_config.dart)
```dart
class ApiConfig {
  static const String baseUrl = 'https://your-api-domain.com/api';
  static const String appName = 'Branding Haus Inventory';
  static const Duration timeout = Duration(seconds: 30);
}
```

---

## 🤝 Contributing

We welcome contributions! Please follow these steps:

1. **Fork the repository**
2. **Create a feature branch**: `git checkout -b feature/amazing-feature`
3. **Commit your changes**: `git commit -m 'Add amazing feature'`
4. **Push to the branch**: `git push origin feature/amazing-feature`
5. **Open a Pull Request**

### Code Standards
- Follow [Laravel coding standards](https://laravel.com/docs/contributions#coding-style)
- Follow [Dart/Flutter style guide](https://dart.dev/guides/language/effective-dart/style)
- Write comprehensive tests for new features
- Update documentation for any API changes

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## 👥 Team

### Development Team
- **Project Manager**: [Name] - project.manager@brandinghaus.com
- **Backend Developer**: [Name] - backend.dev@brandinghaus.com  
- **Mobile Developer**: [Name] - mobile.dev@brandinghaus.com
- **UI/UX Designer**: [Name] - designer@brandinghaus.com

---

## 📞 Support

For support and questions:

- **📧 Email**: support@brandinghaus.com
- **💬 Slack**: #inventory-support
- **📱 Phone**: +62-xxx-xxxx-xxxx
- **🌐 Website**: [brandinghaus.com](https://brandinghaus.com)

---

## 🔄 Changelog

### v2.1.0 (Latest)
- ✨ Added dark mode support
- 🔍 Enhanced search functionality
- 📊 New analytics dashboard
- 🐛 Fixed inventory sync issues
- 🔐 Improved security measures

### v2.0.0
- 🎉 Complete UI/UX redesign
- 📱 Added offline support
- 🔔 Push notifications
- 📈 Advanced reporting features

### v1.0.0
- 🚀 Initial release
- 📦 Basic inventory management
- 👥 User authentication
- 📊 Simple reporting

---

## 🚀 Roadmap

### Q3 2025
- [ ] 📱 iOS version release
- [ ] 🔗 Third-party integrations (Shopify, WooCommerce)
- [ ] 🤖 AI-powered inventory predictions
- [ ] 📊 Advanced analytics dashboard

### Q4 2025
- [ ] 🌐 Web application
- [ ] 📦 Multi-warehouse support
- [ ] 🔄 Automated reordering
- [ ] 📱 Barcode generation

---

<div align="center">
  <p>Built with ❤️ by the Branding Haus Team</p>
  <p>© 2025 Branding Haus. All rights reserved.</p>
</div>
