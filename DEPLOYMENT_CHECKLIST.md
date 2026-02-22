# Deployment Checklist for WeCare.ai

## Pre-Deployment Setup

### Firebase Project Setup
- [ ] Create Firebase project at console.firebase.google.com
- [ ] Enable Firestore Database
  - [ ] Select production mode
  - [ ] Choose appropriate region
- [ ] Enable Authentication
  - [ ] Enable Email/Password
  - [ ] Enable Google sign-in
  - [ ] Add authorized domains
- [ ] Enable Cloud Storage
  - [ ] Select production mode
  - [ ] Choose same region as Firestore
- [ ] Create Service Account key
- [ ] Copy Firebase config (from Project Settings)

### Local Environment Setup
- [ ] Install Firebase CLI: `npm install -g firebase-tools`
- [ ] Install Flutter SDK (3.22.0+)
- [ ] Install Node.js (18+)
- [ ] Install Xcode with Command Line Tools (macOS)
- [ ] Install Android Studio with SDK (for Android)
- [ ] Install CocoaPods: `sudo gem install cocoapods`
- [ ] Clone/setup your WeCare.ai project

### Development Team
- [ ] Register Apple Developer Account ($99/year)
- [ ] Register Google Play Developer Account ($25 one-time)
- [ ] Obtain admin access to Firebase console
- [ ] Share credentials securely with team

---

## Admin Dashboard Deployment

### Configuration
- [ ] Create `.env.production` in `admin_dashboard/` folder
- [ ] Copy values from `.env.production.example`
- [ ] Add your Firebase project credentials
  - [ ] API Key
  - [ ] Auth Domain
  - [ ] Project ID
  - [ ] Storage Bucket
  - [ ] Messaging Sender ID
  - [ ] App ID

### Building & Deployment
- [ ] Test build locally: `npm run build` (from admin_dashboard/)
- [ ] Test preview: `npm run preview`
- [ ] Login to Firebase: `firebase login`
- [ ] Build for production: `npm run build`
- [ ] Deploy to Firebase Hosting: `firebase deploy --only hosting`
- [ ] Test production dashboard URL
- [ ] Verify all features work (login, dashboard, reports)

### Post-Deployment
- [ ] Set up custom domain (optional)
- [ ] Configure SSL certificate
- [ ] Enable analytics
- [ ] Set up monitoring/error tracking

---

## Firestore & Storage Deployment

### Firestore Setup
- [ ] Create Firestore database
- [ ] Deploy Firestore rules: `firebase deploy --only firestore:rules`
- [ ] Test security rules with sample data
- [ ] Verify user isolation working correctly

### Storage Setup
- [ ] Create Cloud Storage bucket
- [ ] Deploy storage rules: `firebase deploy --only storage`
- [ ] Test file upload/download permissions
- [ ] Verify size limits enforced

### Backup & Recovery
- [ ] Enable Firestore backups (Google Cloud Console)
- [ ] Set backup schedule (daily recommended)
- [ ] Document backup locations and process
- [ ] Test restore procedure

---

## iOS App Deployment

### App Configuration
- [ ] Update version number in `pubspec.yaml`
- [ ] Update Bundle ID: `com.wecare.ai`
- [ ] Update app name and icon
- [ ] Update app description for App Store

### Firebase iOS Setup
- [ ] Download `GoogleService-Info.plist` from Firebase
- [ ] Add to Xcode Runner target
- [ ] Verify Firebase config is correct

### Apple Developer Setup
- [ ] Create App ID in Apple Developer Portal
- [ ] Set up iOS development certificate
- [ ] Create provisioning profiles
- [ ] Register test devices (optional)

### Build & Test
- [ ] Run `flutter pub get`
- [ ] Run `flutter clean`
- [ ] Test on simulator: `flutter run -d iPhone` (optional)
- [ ] Build release: `flutter build ios --release`
- [ ] Create IPA: `flutter build ipa --release`
- [ ] Verify IPA is created without errors

### App Store Submission
- [ ] Go to App Store Connect
- [ ] Create new app
- [ ] Upload IPA file
- [ ] Fill in app information:
  - [ ] Description
  - [ ] Keywords
  - [ ] Support email
  - [ ] Privacy policy URL
  - [ ] Contact email
- [ ] Add screenshots (minimum 2)
- [ ] Add app icon (1024x1024 px)
- [ ] Set pricing tier (free)
- [ ] Set content rating
- [ ] Specify age group
- [ ] Submit for review

### Post-Submission
- [ ] Monitor review status (typically 1-2 days)
- [ ] Address any rejection feedback
- [ ] Once approved, monitor first week reviews
- [ ] Plan next update/version

---

## Android App Deployment

### Keystore Setup
- [ ] Generate keystore: `keytool -genkey -v -keystore ~/key.jks ...`
- [ ] Store keystore in secure location
- [ ] Save password in secure password manager
- [ ] Document keystore path for team

### App Configuration
- [ ] Update version number in `pubspec.yaml`
- [ ] Update Package ID: `com.wecare.ai`
- [ ] Update app name
- [ ] Update app icon and resources

### Firebase Android Setup
- [ ] Get SHA1 fingerprint from keystore
- [ ] Add Android app to Firebase project
- [ ] Download `google-services.json`
- [ ] Add to `android/app/` directory

### Build Process
- [ ] Run `flutter pub get`
- [ ] Run `flutter clean`
- [ ] Test on emulator: `flutter run` (optional)
- [ ] Build App Bundle: `flutter build appbundle --release`
- [ ] Verify APK is created without errors

### Google Play Submission
- [ ] Go to Google Play Console
- [ ] Create new app
- [ ] Fill app details:
  - [ ] Name: WeCare.ai
  - [ ] Category: Business
  - [ ] App type: Business
- [ ] Upload app bundle
- [ ] Create release (Production track)
- [ ] Add release notes
- [ ] Upload screenshots (minimum 2; 9:16 ratio)
- [ ] Add app icon (512x512 px)
- [ ] Add feature graphic (1024x500 px)
- [ ] Fill content rating questionnaire
- [ ] Specify target audience
- [ ] Set pricing (free)
- [ ] Select distribution countries
- [ ] Submit for review

### Post-Submission
- [ ] Monitor review status (typically 2-4 hours)
- [ ] Monitor user reviews and ratings
- [ ] Plan bug fixes and next version

---

## Post-Deployment Monitoring

### Performance & Analytics
- [ ] Set up Firebase Analytics dashboard
- [ ] Configure alerts for errors/crashes
- [ ] Monitor daily active users
- [ ] Track feature usage
- [ ] Monitor API response times

### Security & Compliance
- [ ] Verify security rules are active
- [ ] Audit Firestore access patterns
- [ ] Review storage access logs
- [ ] Check for unauthorized access attempts
- [ ] Ensure HTTPS everywhere

### Backups & Disaster Recovery
- [ ] Test Firestore backup restoration
- [ ] Document recovery procedures
- [ ] Set up automated backups
- [ ] Test disaster recovery plan

### User Communication
- [ ] Share app store links with users
- [ ] Send announcement about new platform
- [ ] Set up support email
- [ ] Create help documentation
- [ ] Monitor and respond to app reviews

---

## Deployment Maintenance

### Regular Updates
- [ ] Monitor for security updates (Firebase, Flutter, dependencies)
- [ ] Apply patches and updates regularly
- [ ] Test updates in staging before production
- [ ] Plan feature releases

### Monitoring & Support
- [ ] Monitor app crashes and errors
- [ ] Review user feedback and ratings
- [ ] Fix bugs promptly
- [ ] Plan next release cycle

### Documentation
- [ ] Keep deployment guide updated
- [ ] Document any custom configurations
- [ ] Maintain runbook for common issues
- [ ] Record deployment dates and versions

---

## Quick Command Reference

### Firebase
```bash
firebase login                    # Login to Firebase
firebase projects:list            # List projects
firebase deploy                   # Deploy all
firebase deploy --only hosting    # Deploy web only
firebase deploy --only firestore:rules  # Deploy Firestore rules
firebase deploy --only storage    # Deploy storage rules
```

### Flutter Build
```bash
flutter pub get                   # Get dependencies
flutter clean                     # Clean build
flutter build ios --release       # Build iOS
flutter build appbundle --release # Build Android bundle
```

### npm (Admin Dashboard)
```bash
npm install                       # Install dependencies
npm run dev                       # Start development server
npm run build                     # Build for production
npm run preview                   # Preview production build
npm run lint                      # Run linter
```

---

## Notes & Issues Log

| Date | Component | Issue | Resolution | Status |
|------|-----------|-------|-----------|--------|
|      |           |       |           |        |

---

## Approvals

- [ ] Technical Lead Approval: _______________________ Date: _______
- [ ] Project Manager Approval: _____________________ Date: _______
- [ ] Security Team Approval: ______________________ Date: _______

---

**Last Updated**: February 21, 2026
**Next Review**: [Set your review date]
**Version**: 1.0
