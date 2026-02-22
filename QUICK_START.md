# WeCare.ai Deployment - Quick Start Guide

## 🚀 Get Started in 5 Minutes

### Step 1: Create Firebase Project
Visit [Firebase Console](https://console.firebase.google.com) and create a new project named `wecare-ai`.

### Step 2: Get Firebase Config
1. In Firebase Console, go to **Project Settings**
2. Scroll down to "Your apps" section
3. Select or create Web app
4. Copy the config object with your credentials

### Step 3: Set Up Environment Variables
```bash
cd admin_dashboard
cp .env.production.example .env.production

# Edit .env.production with your Firebase credentials
nano .env.production
```

### Step 4: Deploy Admin Dashboard
```bash
cd admin_dashboard
npm install
npm run build
firebase deploy --only hosting
```

Your dashboard is now live! 🎉

---

## 📱 Mobile App Deployment

### iOS
```bash
cd we_care_ai
flutter pub get
flutter build ios --release
flutter build ipa --release

# Then upload to App Store Connect
```

### Android
```bash
cd we_care_ai
flutter pub get
flutter build appbundle --release

# Then upload to Google Play Console
```

---

## 📚 Full Documentation

- **[DEPLOYMENT_GUIDE.md](DEPLOYMENT_GUIDE.md)** - Complete step-by-step instructions
- **[DEPLOYMENT_iOS.md](DEPLOYMENT_iOS.md)** - iOS specific deployment guide
- **[DEPLOYMENT_Android.md](DEPLOYMENT_Android.md)** - Android specific deployment guide
- **[DEPLOYMENT_CHECKLIST.md](DEPLOYMENT_CHECKLIST.md)** - Pre-deployment checklist

---

## 🛠️ Convenient Scripts

### Automated Setup (Recommended for first time)
```bash
./setup-deployment.sh
```

### Interactive Deployment Menu
```bash
./deploy.sh
```

---

## 📋 Project Structure for Deployment

```
WeCare.ai/
├── DEPLOYMENT_GUIDE.md           ← Main deployment guide
├── DEPLOYMENT_iOS.md             ← iOS-specific guide
├── DEPLOYMENT_Android.md         ← Android-specific guide
├── DEPLOYMENT_CHECKLIST.md       ← Pre-deployment checklist
├── deploy.sh                     ← Interactive deployment script
├── setup-deployment.sh           ← Initial setup script
├── firebase.json                 ← Firebase hosting config
├── .firebaserc                   ← Firebase project reference
├── firestore.rules               ← Database security rules
├── storage.rules                 ← File storage security rules
│
├── admin_dashboard/
│   ├── package.json
│   ├── .env.production.example   ← Copy to .env.production
│   ├── vite.config.ts
│   └── src/
│       └── services/
│           └── firebase.ts       ← Uses env variables
│
└── we_care_ai/
    ├── pubspec.yaml
    ├── ios/                      ← iOS build files
    └── android/                  ← Android build files
```

---

## 🔑 Files You'll Need to Create/Update

### 1. Admin Dashboard Config (DO THIS FIRST!)
```bash
cd admin_dashboard
cp .env.production.example .env.production
# Edit with your Firebase credentials
```

### 2. Optional: Custom Domain for Dashboard
In Firebase Console:
- Go to Hosting → Custom Domain
- Add your domain
- Follow DNS configuration steps

### 3. iOS: GoogleService-Info.plist
- Download from Firebase Console
- Add to `ios/Runner/` in Xcode

### 4. Android: google-services.json
- Download from Firebase Console
- Place in `android/app/`

---

## ⚠️ Important: Security

### Never Commit These Files!
```
.env.production          ← Contains your Firebase keys
*.keystore              ← Android signing key
*-service-account-key.json ← Cloud service account
.key.jks               ← iOS keystores
```

These are already added to `.gitignore`.

### Secret Management
1. Store secrets in a password manager
2. Use environment variables in CI/CD
3. Rotate keys regularly
4. Limit access to production credentials

---

## 🆘 Troubleshooting

### Admin Dashboard won't build
```bash
cd admin_dashboard
rm -rf node_modules package-lock.json
npm install
npm run build
```

### Firebase config error
- Make sure `.env.production` exists
- Check all values are from your Firebase project
- Rebuild: `npm run build`

### iOS build fails
```bash
cd we_care_ai
flutter clean
flutter pub get
cd ios
pod install --repo-update
cd ../
flutter build ios --release
```

### Android build fails
```bash
cd we_care_ai
flutter clean
flutter pub get
./gradlew clean
flutter build appbundle --release
```

---

## 📞 Support & Resources

- [Firebase Documentation](https://firebase.google.com/docs)
- [Flutter Documentation](https://flutter.dev/docs)
- [App Store Guidelines](https://developer.apple.com/app-store/review/guidelines/)
- [Google Play Policies](https://play.google.com/about/developer-content-policy/)

---

## ✅ Deployment Checklist Summary

Before deploying to production, ensure:
- [ ] Firebase project created and configured
- [ ] `.env.production` file with credentials created
- [ ] Firestore and Storage enabled
- [ ] Authentication configured
- [ ] All tests passing locally
- [ ] Admin dashboard builds successfully
- [ ] iOS and Android apps build successfully
- [ ] App Store and Play Store accounts created
- [ ] Screenshots and app descriptions prepared

---

## 🎯 Next Steps After Initial Deployment

1. **Monitor Your App**
   - Set up Firebase Analytics
   - Configure error tracking
   - Monitor user activity

2. **Collect User Feedback**
   - Monitor app store reviews
   - Set up feedback mechanism
   - Create issue tracking system

3. **Plan Updates**
   - Schedule regular updates
   - Plan new features
   - Fix bugs promptly

4. **Scale Infrastructure**
   - Monitor database usage
   - Plan Firestore scaling
   - Optimize storage usage

---

**Version**: 1.0
**Last Updated**: February 21, 2026
**Ready to Deploy?** Run `./setup-deployment.sh` to begin! 🚀
