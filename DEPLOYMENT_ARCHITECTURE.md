# WeCare.ai Deployment Architecture & Flow

## Deployment Architecture

```
┌─────────────────────────────────────────────────────────────────────────┐
│                        WeCare.ai Deployment Stack                      │
└─────────────────────────────────────────────────────────────────────────┘

┌──────────────────────────────────────────────────────────────────────────┐
│                           CLIENT LAYER                                   │
├──────────────────────────────────────────────────────────────────────────┤
│                                                                          │
│  ┌─────────────────────────┐  ┌─────────────────────────────────────┐   │
│  │   Admin Dashboard       │  │    Mobile Application               │   │
│  │   (React + Vite)        │  │    (Flutter)                        │   │
│  │                         │  │                                     │   │
│  │  firebase.js ──────→ ┌──┼──────────────────────────────────────┤   │
│  │  (env vars)         │  │  │    firebase_core (pubspec.yaml)     │   │
│  │                    X   │  │                                     │   │
│  │  .env.production    │   │  │  └─────────────────────────────────┘   │
│  │                     │   │                                        │   │
│  └─────────────────────┼───┘  ┌─────────────────────────────────────┐   │
│                        │      │     iOS App                         │   │
│                        │      │ (App Store Connect)                 │   │
│                        │      └─────────────────────────────────────┘   │
│                        │                                              │   │
│                        │      ┌─────────────────────────────────────┐   │
│                        └─────→│     Android App                     │   │
│                               │ (Google Play Console)               │   │
│                               └─────────────────────────────────────┘   │
└──────────────────────────────────────────────────────────────────────────┘

┌──────────────────────────────────────────────────────────────────────────┐
│                        HOSTING LAYER                                     │
├──────────────────────────────────────────────────────────────────────────┤
│                                                                          │
│  ┌─────────────────────────┐           ┌─────────────────────────────┐  │
│  │  Firebase Hosting       │           │   App Store                 │  │
│  │  (Admin Dashboard)      │           │   ├─ iOS App Store         │  │
│  │                         │           │   └─ Google Play           │  │
│  │  .web.app domain        │           │                             │  │
│  └─────────────────────────┘           └─────────────────────────────┘  │
│                                                                          │
└──────────────────────────────────────────────────────────────────────────┘

┌──────────────────────────────────────────────────────────────────────────┐
│                      BACKEND LAYER (Firebase)                           │
├──────────────────────────────────────────────────────────────────────────┤
│                                                                          │
│  ┌──────────────────────────────────────────────────────────────────┐   │
│  │  Authentication (Firebase Auth)                                   │   │
│  │  ├─ Email/Password                                               │   │
│  │  └─ Google Sign-in                                               │   │
│  └──────────────────────────────────────────────────────────────────┘   │
│                                                                          │
│  ┌──────────────────────────────────────────────────────────────────┐   │
│  │  Firestore Database (Multi-tenant)                              │   │
│  │  ├─ Users Collection                                            │   │
│  │  ├─ Companies Collection                                        │   │
│  │  ├─ Tasks Collection                                           │   │
│  │  └─ firestore.rules (Security Rules)                           │   │
│  └──────────────────────────────────────────────────────────────────┘   │
│                                                                          │
│  ┌──────────────────────────────────────────────────────────────────┐   │
│  │  Cloud Storage (File Storage)                                    │   │
│  │  ├─ User Photos                                                 │   │
│  │  ├─ Company Documents                                           │   │
│  │  └─ storage.rules (Security Rules)                              │   │
│  └──────────────────────────────────────────────────────────────────┘   │
│                                                                          │
└──────────────────────────────────────────────────────────────────────────┘
```

## Deployment Flow

```
START: Deploy WeCare.ai
│
├─→ PHASE 1: Firebase Setup (30 min)
│   ├─ Create Firebase project
│   ├─ Enable Firestore
│   ├─ Enable Authentication
│   ├─ Enable Cloud Storage
│   └─ Get Firebase credentials
│
├─→ PHASE 2: Admin Dashboard (1-2 hrs)
│   ├─ Create .env.production with Firebase config
│   ├─ npm install
│   ├─ npm run build
│   ├─ firebase deploy --only hosting
│   └─ ✅ Dashboard live at .web.app URL
│
├─→ PHASE 3: iOS App (1-2 hrs build + 24-48 hrs review)
│   ├─ Create Apple Developer account
│   ├─ Download GoogleService-Info.plist
│   ├─ flutter build ios --release
│   ├─ flutter build ipa --release
│   ├─ Upload to App Store Connect
│   ├─ Submit for review
│   └─ ✅ App Store approval (1-2 days)
│
├─→ PHASE 4: Android App (1-2 hrs build + 2-5 hrs review)
│   ├─ Create Play Developer account
│   ├─ Create keystore for signing
│   ├─ Download google-services.json
│   ├─ flutter build appbundle --release
│   ├─ Upload to Google Play Console
│   ├─ Submit for review
│   └─ ✅ Google Play approval (few hours)
│
└─→ PHASE 5: Post-Deployment (Ongoing)
    ├─ Setup Analytics
    ├─ Configure Error Tracking
    ├─ Monitor Performance
    ├─ Collect User Feedback
    └─ Plan Next Release

END: WeCare.ai Deployed! 🎉
```

## Deployment File Dependencies

```
WeCare.ai Project
│
├─ firebase.json
│  └─ Tells Firebase CLI where to deploy
│
├─ .firebaserc
│  └─ References your Firebase project
│
├─ firestore.rules
│  └─ firebase.json → Deploy to Firestore
│     └─ Defines database security rules
│
├─ storage.rules
│  └─ firebase.json → Deploy to Cloud Storage
│     └─ Defines storage security rules
│
├─ admin_dashboard/
│  ├─ .env.production (you create this!)
│  │  └─ Contains Firebase credentials
│  ├─ src/services/firebase.ts
│  │  └─ Reads from .env.production
│  ├─ package.json
│  │  └─ Scripts: dev, build, deploy
│  └─ vite.config.ts
│     └─ Build configuration
│
├─ we_care_ai/ (Flutter)
│  ├─ pubspec.yaml
│  │  └─ Firebase dependencies
│  ├─ ios/
│  │  └─ GoogleService-Info.plist (you add this!)
│  │     └─ iOS Firebase config
│  ├─ android/app/
│  │  └─ google-services.json (you add this!)
│  │     └─ Android Firebase config
│  └─ Build outputs
│     ├─ build/ios/ipa/we_care_ai.ipa (iOS)
│     └─ build/app/outputs/bundle/release/app-release.aab (Android)
│
└─ Deployment Scripts
   ├─ deploy.sh (Interactive menu)
   └─ setup-deployment.sh (Initial setup)
```

## Data Flow Diagram

```
User (Admin Dashboard)
│
├─→ Login Page (Firebase Auth)
│   │
│   ├─→ Email/Password or Google Sign-in
│   │
│   └─→ Firebase Authentication
│       └─ Returns Auth Token
│
├─→ Dashboard (Authorized User)
│   │
│   ├─→ GET Companies Data
│   │   └─→ Firestore Query (with rules check)
│   │       └─→ Returns company-filtered data
│   │
│   ├─→ Upload Report/Photo
│   │   └─→ Cloud Storage (with security rules)
│   │       └─→ Returns download URL
│   │
│   └─→ View Analytics
│       └─→ Firestore Analytics Collection

User (Mobile App - Caregiver)
│
├─→ Login Page (Firebase Auth)
│   │
│   └─→ Firebase Authentication
│
├─→ Task List
│   │
│   ├─→ GET Tasks
│   │   └─→ Firestore Query
│   │       └─→ Returns user-assigned tasks
│   │
│   ├─→ Upload Photo (Task evidence)
│   │   └─→ Cloud Storage
│   │       └─→ Check size limits (security rules)
│   │       └─→ Store with metadata
│   │
│   └─→ Submit Task Completion
│       └─→ Update Firestore
│           └─→ Alert manager dashboard

Firebase Backend
│
├─ Firestore Database
│  ├─ Security Rules (firestore.rules)
│  │  ├─ Check authentication
│  │  ├─ Check user role
│  │  ├─ Check company access
│  │  └─ Either grant or deny access
│  │
│  └─ Data Collections
│     ├─ Users
│     ├─ Companies
│     ├─ Tasks
│     └─ Analytics
│
└─ Cloud Storage
   ├─ Security Rules (storage.rules)
   │  ├─ Check user ownership
   │  ├─ Check file size
   │  └─ Either permit or deny upload
   │
   └─ User/Company Media
      ├─ Photos
      ├─ Reports
      └─ Documents
```

## Deployment Checklist Visual

```
┌─────────────────────────────────────────────────────┐
│  Pre-Deployment: Create necessary accounts          │
├─────────────────────────────────────────────────────┤
│  1. Firebase Account                            ☐  │
│  2. Apple Developer Account                    ☐  │
│  3. Google Play Developer Account               ☐  │
│  4. Google Cloud Billing Enabled                ☐  │
└─────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────┐
│  Firebase Setup                                     │
├─────────────────────────────────────────────────────┤
│  1. Create Project                              ☐  │
│  2. Enable Firestore                            ☐  │
│  3. Enable Authentication                       ☐  │
│  4. Enable Cloud Storage                        ☐  │
│  5. Get Firebase Config                         ☐  │
└─────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────┐
│  Admin Dashboard (.web.app)                        │
├─────────────────────────────────────────────────────┤
│  1. Create .env.production                      ☐  │
│  2. npm install                                 ☐  │
│  3. npm run build                               ☐  │
│  4. firebase deploy                             ☐  │
│  5. Verify Live URL                             ☐  │
└─────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────┐
│  iOS App (App Store)                               │
├─────────────────────────────────────────────────────┤
│  1. Create App ID                               ☐  │
│  2. Download GoogleService-Info.plist           ☐  │
│  3. flutter build ios --release                 ☐  │
│  4. Upload to App Store Connect                 ☐  │
│  5. Submit for Review                           ☐  │
│  6. Wait for Approval (24-48 hrs)               ☐  │
└─────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────┐
│  Android App (Google Play)                         │
├─────────────────────────────────────────────────────┤
│  1. Create Keystore                             ☐  │
│  2. Download google-services.json               ☐  │
│  3. flutter build appbundle --release           ☐  │
│  4. Upload to Google Play Console               ☐  │
│  5. Submit for Review                           ☐  │
│  6. Wait for Approval (2-5 hrs)                 ☐  │
└─────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────┐
│  Post-Deployment                                   │
├─────────────────────────────────────────────────────┤
│  1. Setup Analytics                             ☐  │
│  2. Setup Error Tracking                        ☐  │
│  3. Monitor Performance                         ☐  │
│  4. Communicate with Users                      ☐  │
│  5. Collect Feedback                            ☐  │
└─────────────────────────────────────────────────────┘
```

## Environment & Security

```
Secrets (Never commit!)
│
├─ .env.production
│  ├─ VITE_FIREBASE_API_KEY
│  ├─ VITE_FIREBASE_AUTH_DOMAIN
│  ├─ VITE_FIREBASE_PROJECT_ID
│  └─ ... (other Firebase credentials)
│
├─ ~/key.jks (Android signing key)
│  ├─ Keystore password
│  ├─ Key password
│  └─ Alias name (upload)
│
├─ service-account-key.json
│  └─ Cloud Functions & automation
│
└─ .firebaserc (reference only)
   └─ Project ID (publicly visible)

Protected by:
├─ .gitignore (prevents accidental commits)
├─ GitHub Secrets (for CI/CD)
├─ Environment variables (in CI/CD only)
└─ Password manager (for credentials storage)
```

## Success Indicators

```
✅ Admin Dashboard Deployed
   ├─ URL: https://your-project.web.app
   ├─ All features working
   ├─ User can login
   └─ Data visible in Firestore

✅ iOS App Approved
   ├─ Available on App Store
   ├─ Users can download
   ├─ App runs on iOS devices
   └─ Can connect to Firebase backend

✅ Android App Approved
   ├─ Available on Google Play
   ├─ Users can download
   ├─ App runs on Android devices
   └─ Can connect to Firebase backend

✅ Backend Working
   ├─ Firestore data persisting
   ├─ Security rules enforcing access
   ├─ Cloud Storage handling uploads
   ├─ Authentication working
   └─ All users isolated by company
```

---

See [DEPLOYMENT_SUMMARY.md](DEPLOYMENT_SUMMARY.md) for next steps.
