# WeCare.ai Deployment Guide

This guide provides comprehensive instructions for deploying the WeCare.ai platform across all components: Admin Dashboard (Firebase Hosting), Flutter Mobile App (iOS/Android), and Backend (Firebase/Cloud Functions).

## Table of Contents
1. [Prerequisites](#prerequisites)
2. [Firebase Project Setup](#firebase-project-setup)
3. [Admin Dashboard Deployment](#admin-dashboard-deployment)
4. [Flutter Mobile App Deployment](#flutter-mobile-app-deployment)
5. [Backend Deployment](#backend-deployment)
6. [Post-Deployment](#post-deployment)

---

## Prerequisites

### Required Tools
- **Firebase CLI**: `npm install -g firebase-tools`
- **Flutter SDK**: Version 3.22.0 or higher
- **Node.js**: Version 18+ (for admin dashboard)
- **Xcode**: Latest version (for iOS deployment)
- **Android Studio**: Latest version with SDK setup
- **CocoaPods**: For iOS dependency management

### Required Accounts
- Google Cloud/Firebase Account with billing enabled
- Apple Developer Account (for iOS deployment)
- Google Play Developer Account (for Android deployment)

### Verification Steps
```bash
# Check Firebase CLI
firebase --version

# Check Flutter
flutter --version

# Check Node.js
node --version

# Check CocoaPods (macOS)
pod --version
```

---

## Firebase Project Setup

### 1. Create Firebase Project
1. Go to [Firebase Console](https://console.firebase.google.com)
2. Click "Add project" or "Create a project"
3. Name: `wecare-ai` (or your preference)
4. Accept the default settings and create the project
5. Wait for project initialization to complete

### 2. Set Up Firestore Database
1. In Firebase Console, go to **Firestore Database**
2. Click **Create Database**
3. Choose **Start in production mode** (or test mode for development)
4. Select region (recommended: closest to your users)
5. Click **Create**

### 3. Enable Authentication
1. Go to **Authentication** → **Sign-in method**
2. Enable **Email/Password**
3. Enable **Google** (recommended for user convenience)
4. Add authorized domains (your hosting domain)

### 4. Set Up Firebase Storage
1. Go to **Storage**
2. Click **Get started**
3. Choose **Start in production mode**
4. Select same region as Firestore
5. Create storage bucket

### 5. Create Service Account
1. Go to **Project Settings** → **Service Accounts**
2. Click **Generate New Private Key**
3. Save the JSON file securely (needed for cloud functions and deployment)
4. Store in `.env` or secure environment variables

### 6. Get Firebase Config
1. Go to **Project Settings** → **General**
2. Scroll down to "Your apps" section
3. Click the web app icon or create one if needed
4. Copy the Firebase config object

---

## Admin Dashboard Deployment

### 1. Update Firebase Configuration

Create [admin_dashboard/.env.production](admin_dashboard/.env.production):
```env
VITE_FIREBASE_API_KEY=your_api_key
VITE_FIREBASE_AUTH_DOMAIN=wecare-ai.firebaseapp.com
VITE_FIREBASE_PROJECT_ID=wecare-ai
VITE_FIREBASE_STORAGE_BUCKET=wecare-ai.appspot.com
VITE_FIREBASE_MESSAGING_SENDER_ID=your_sender_id
VITE_FIREBASE_APP_ID=your_app_id
```

Update [admin_dashboard/src/services/firebase.ts](admin_dashboard/src/services/firebase.ts):
```typescript
const firebaseConfig = {
  apiKey: import.meta.env.VITE_FIREBASE_API_KEY,
  authDomain: import.meta.env.VITE_FIREBASE_AUTH_DOMAIN,
  projectId: import.meta.env.VITE_FIREBASE_PROJECT_ID,
  storageBucket: import.meta.env.VITE_FIREBASE_STORAGE_BUCKET,
  messagingSenderId: import.meta.env.VITE_FIREBASE_MESSAGING_SENDER_ID,
  appId: import.meta.env.VITE_FIREBASE_APP_ID
};
```

### 2. Initialize Firebase in Admin Dashboard Directory

```bash
cd admin_dashboard

# Login to Firebase
firebase login

# Initialize Firebase
firebase init hosting

# Select your Firebase project when prompted
# Build directory: dist
# Configure as single-page app: yes
# Setup automatic builds: no
```

This creates `firebase.json` and `.firebaserc` files.

### 3. Build the Dashboard

```bash
cd admin_dashboard

# Install dependencies
npm install

# Build for production
npm run build

# Test build locally (optional)
npm run preview
```

### 4. Deploy to Firebase Hosting

```bash
cd admin_dashboard

# Deploy the dashboard
firebase deploy --project=wecare-ai

# Or deploy specific resource
firebase deploy --only hosting:wecare-ai-admin
```

**Verify Deployment:**
- Check Firebase Console → Hosting
- Your dashboard is now live at: `https://wecare-ai.web.app`

---

## Flutter Mobile App Deployment

### 1. Pre-Deployment Setup

#### Update App Configuration
Update [we_care_ai/pubspec.yaml](we_care_ai/pubspec.yaml):
```yaml
version: 1.0.0+1  # version+buildNumber
```

#### Update app name and icon
- **iOS**: [we_care_ai/ios/Runner/Info.plist](we_care_ai/ios/Runner/Info.plist)
- **Android**: [we_care_ai/android/app/src/main/AndroidManifest.xml](we_care_ai/android/app/src/main/AndroidManifest.xml)

### 2. iOS Deployment (App Store)

#### Prerequisites
- Apple Developer Account ($99/year)
- Certificates set up in Apple Developer Portal
- Provisioning profiles configured

#### Build Steps
```bash
cd we_care_ai

# Get dependencies
flutter pub get

# Clean previous builds
flutter clean

# Build iOS app
flutter build ios --release

# Create App Store Build
# In Xcode:
# 1. Open ios/Runner.xcworkspace (NOT .xcodeproj)
# 2. Select "Runner" target
# 3. Product → Archive
# 4. Click "Distribute App"
# 5. Follow App Store submission flow
```

#### Alternative: Using Flutter CLI
```bash
flutter build ipa --release
# This creates an ipa file that can be uploaded to App Store Connect
```

#### Submit to App Store
1. Go to [App Store Connect](https://appstoreconnect.apple.com)
2. Create new app
3. Upload build via Xcode or Transporter
4. Fill in app details, screenshots, privacy policy
5. Submit for review

### 3. Android Deployment (Google Play)

#### Prerequisites
- Google Play Developer Account ($25 one-time)
- Keystore file configured for signing
- Google Play Console access

#### Build Steps
```bash
cd we_care_ai

# Get dependencies
flutter pub get

# Clean previous builds
flutter clean

# Create release keystore (first time only)
keytool -genkey -v -keystore ~/key.jks -keyalgorithm RSA -keysize 2048 -validity 10000 -alias upload

# Configure signing in android/app/build.gradle or via Flutter
flutter build appbundle --release
# Or for direct APK:
flutter build apk --release
```

#### Submit to Google Play
1. Go to [Google Play Console](https://play.google.com/console)
2. Create new app
3. Upload app bundle (.aab) or APK
4. Fill in app details, screenshots, privacy policy
5. Submit for review

---

## Backend Deployment

### 1. Firestore Database Rules

Create `firestore.rules`:
```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users collection - authenticated access
    match /users/{userId} {
      allow read, write: if request.auth.uid == userId;
      allow read: if request.auth != null && get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'manager';
    }
    
    // Companies collection - company members
    match /companies/{companyId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && get(/databases/$(database)/documents/companies/$(companyId)).data.managers.contains(request.auth.uid);
    }
    
    // Tasks collection
    match /companies/{companyId}/tasks/{taskId} {
      allow read, write: if request.auth != null;
    }
  }
}
```

Deploy rules:
```bash
firebase deploy --only firestore:rules
```

### 2. Storage Rules

Create `storage.rules`:
```
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    // Allow authenticated users to upload to their directory
    match /users/{userId}/{allPaths=**} {
      allow read: if request.auth.uid == userId;
      allow write: if request.auth.uid == userId;
    }
  }
}
```

Deploy:
```bash
firebase deploy --only storage
```

### 3. Cloud Functions (Optional)

For image processing, notifications, etc., deploy Cloud Functions:
```bash
firebase deploy --only functions
```

---

## Post-Deployment

### 1. Testing
- [ ] Admin Dashboard: Test all features at production URL
- [ ] iOS App: Test on multiple iOS devices/simulators
- [ ] Android App: Test on multiple Android devices/emulators
- [ ] Firebase: Verify database rules and security

### 2. Monitoring
```bash
# View Firebase logs
firebase functions:log

# Monitor Firestore usage
# Go to Firebase Console → Firestore → Monitor
```

### 3. Continuous Deployment

#### Set up GitHub Actions (optional)
Create `.github/workflows/deploy.yml` for automated deployments on push to main branch.

#### Manual Deployment Commands
```bash
# Deploy everything
firebase deploy

# Deploy specific component
firebase deploy --only hosting
firebase deploy --only firestore
firebase deploy --only storage
firebase deploy --only functions
```

### 4. Backups
```bash
# Export Firestore data
gcloud firestore export gs://wecare-ai.appspot.com/backups/$(date +%Y%m%d)

# Schedule automatic backups via Cloud Console
```

---

## Troubleshooting

### Common Issues

#### Firebase Config Not Loading
- Verify `.env.production` file exists in admin_dashboard
- Check file permissions
- Rebuild with `npm run build`

#### iOS Build Issues
- Run `flutter pub get` to update dependencies
- Clean build: `flutter clean && flutter pub get`
- Check iOS deployment target matches Firebase SDK requirements

#### Android Build Issues
- Update Android SDK to API 33+
- Verify keystore path and password
- Check proguard rules for Firebase

#### Deployment Fails
- Verify Firebase credentials: `firebase login`
- Check project ID matches: `firebase projects:list`
- Ensure sufficient quota in Firebase project

---

## Next Steps

1. Set up monitoring and analytics
2. Configure custom domain for admin dashboard
3. Set up error tracking (Sentry, Firebase Crashlytics)
4. Create deployment checklist for team
5. Set up automated backups

---

## Support Resources

- [Firebase Documentation](https://firebase.google.com/docs)
- [Flutter Documentation](https://flutter.dev/docs)
- [Apple App Store Guidelines](https://developer.apple.com/app-store/review/guidelines/)
- [Google Play Policies](https://play.google.com/about/developer-content-policy/)
