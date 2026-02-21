# WeCare.ai

A comprehensive SaaS platform for caregiver company management, designed to streamline operations, track employee performance, and ensure quality care delivery through advanced mobile and web applications.

## 🎯 Project Overview

WeCare.ai is a B2B SaaS solution that empowers caregiver company managers to efficiently manage their employee fleet and track service delivery quality. Our platform consists of two main components:

### 📱 Caregiver Mobile App
- **Target Users**: Caregiver employees (not direct employees of WeCare.ai)
- **Core Purpose**: Daily task management and service verification
- **Key Features**:
  - Daily task checklist management
  - Photo capture for service verification (medication, food prep, etc.)
  - AI-powered image recognition for automatic service validation
  - GPS tracking for location verification
  - Time tracking for service duration
  - Client interaction logs

### 💼 Manager Admin Dashboard
- **Target Users**: Caregiver company managers
- **Core Purpose**: Employee fleet management and performance tracking
- **Key Features**:
  - Real-time employee task completion tracking
  - Service verification through photo/image analysis
  - Performance analytics and reporting
  - Client assignment management
  - Compliance and audit trails
  - Multi-tenant data isolation

## 🏗️ Tech Stack

- **Frontend**: Flutter (Dart) - Cross-platform mobile development
- **State Management**: Provider/BLoC pattern
- **Backend**: Firebase (Authentication, Firestore, Cloud Functions)
- **Storage**: Firebase Storage for media files
- **Push Notifications**: Firebase Cloud Messaging
- **Analytics**: Firebase Analytics

## 📱 Features

### For Caregivers
- Daily task management and checklists
- Resident health monitoring
- Shift scheduling and time tracking
- Emergency alert system
- Communication with families

### For Families
- Real-time updates on loved ones
- Photo and video sharing
- Medication and appointment tracking
- Direct messaging with caregivers
- Emergency notifications

### For Administrators
- Staff management and scheduling
- Resident care plans
- Reporting and analytics
- Compliance tracking
- Facility management

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (latest version)
- Dart SDK (bundled with Flutter)
- Firebase project setup
- iOS/Android development environment

### Installation

1. **Clone the repository:**
   ```bash
   git clone https://github.com/95subodh/WeCare.ai.git
   cd WeCare.ai
   ```

2. **Install dependencies:**
   ```bash
   cd we_care_ai
   flutter pub get
   ```

3. **Set up Firebase:**
   - Create a Firebase project at [Firebase Console](https://console.firebase.google.com/)
   - Add iOS and Android apps to your Firebase project
   - Download `google-services.json` (Android) and `GoogleService-Info.plist` (iOS)
   - Place configuration files in appropriate directories:
     - Android: `we_care_ai/android/app/google-services.json`
     - iOS: `we_care_ai/ios/Runner/GoogleService-Info.plist`

4. **Run the application:**
   ```bash
   flutter run
   ```

## 📋 Project Structure

### 🏗️ System Architecture

```
WeCare.ai SaaS Platform
├── we_care_ai/ (Flutter Mobile App)
│   ├── lib/
│   │   ├── main.dart              # Application entry point
│   │   ├── models/                # Data models
│   │   │   ├── user.dart          # User base model
│   │   │   ├── caregiver.dart     # Caregiver employee model
│   │   │   ├── client.dart        # Client/Resident model
│   │   │   ├── task.dart          # Daily task model
│   │   │   ├── company.dart       # Company/Manager model
│   │   │   └── service_record.dart # Service verification records
│   │   ├── services/              # Business logic and API calls
│   │   │   ├── auth_service.dart  # Multi-tenant authentication
│   │   │   ├── firestore_service.dart # Database operations
│   │   │   ├── image_recognition_service.dart # AI image processing
│   │   │   ├── location_service.dart # GPS tracking
│   │   │   └── notification_service.dart
│   │   ├── screens/               # UI screens
│   │   │   ├── auth/              # Authentication flows
│   │   │   ├── caregiver/         # Caregiver dashboard
│   │   │   ├── client/            # Client management
│   │   │   ├── task_management/   # Task tracking
│   │   │   ├── image_capture/     # Photo verification
│   │   │   └── reports/           # Performance reports
│   │   ├── widgets/               # Reusable UI components
│   │   ├── utils/                 # Utility functions and constants
│   │   └── config/                # Configuration files
│   ├── assets/                    # Images, fonts, and other assets
│   ├── test/                      # Unit and widget tests
│   └── pubspec.yaml               # Dependencies and package configuration
├── admin_dashboard/ (Web Admin Panel - Future)
│   ├── src/
│   │   ├── components/            # React/Vue components
│   │   ├── services/              # API services
│   │   ├── pages/                 # Admin pages
│   │   └── utils/                 # Admin utilities
│   └── public/                    # Static assets
└── backend/ (Cloud Functions)
    ├── functions/                 # Firebase Cloud Functions
    │   ├── multi_tenant_auth.js   # Multi-tenant authentication
    │   ├── image_processing.js    # AI image recognition
    │   ├── analytics.js           # Performance analytics
    │   └── notifications.js       # Push notifications
    └── database/                  # Database schemas
```

### 🔐 Multi-Tenant Architecture

Each caregiver company gets:
- **Isolated Data**: Separate Firestore collections with company_id prefixes
- **Custom Branding**: Configurable app themes and logos
- **Role-Based Access**: Manager vs. Caregiver permissions
- **Billing Integration**: Subscription and usage tracking

## � Configuration

### Environment Variables
Create `.env` files for different environments:

- `.env.development`
- `.env.staging`
- `.env.production`

Required variables:
```
FIREBASE_API_KEY=your_api_key
FIREBASE_AUTH_DOMAIN=your_project_id.firebaseapp.com
FIREBASE_PROJECT_ID=your_project_id
FIREBASE_STORAGE_BUCKET=your_project_id.appspot.com
FIREBASE_MESSAGING_SENDER_ID=your_sender_id
FIREBASE_APP_ID=your_app_id
```

## 🧪 Testing

Run tests:
```bash
flutter test
flutter test --coverage
```

Run integration tests:
```bash
flutter drive --target=test_driver/integration_test.dart
```

## �📦 Building for Production

### Android
```bash
flutter build apk --release
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
```

## 🤝 Contributing

We welcome contributions! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🆘 Support

For support and questions:
- Create an issue on GitHub
- Join our Discord community
- Email us at support@wecare.ai

## 🙏 Acknowledgments

- Flutter Team for the amazing framework
- Firebase for backend services
- All contributors and testers

---

**WeCare.ai** - Making elderly care management easier, one app at a time.