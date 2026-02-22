# iOS App Deployment Guide

## Prerequisites

- Apple Developer Account ($99/year)
- Xcode 14+ with Command Line Tools
- CocoaPods installed
- iOS deployment certificate and provisioning profile
- App Store Connect account

## Step 1: Update App Configuration

### Update Version Number
Edit [we_care_ai/pubspec.yaml](we_care_ai/pubspec.yaml):
```yaml
version: 1.0.0+1  # Format: version+buildNumber
```

### Update App Name and Bundle ID
Edit [we_care_ai/ios/Runner/Info.plist](we_care_ai/ios/Runner/Info.plist):
```xml
<key>CFBundleName</key>
<string>WeCare.ai</string>
<key>CFBundleIdentifier</key>
<string>com.wecare.ai</string>
```

## Step 2: Configure Firebase for iOS

1. Go to [Firebase Console](https://console.firebase.google.com)
2. Select your project
3. Click "Add app" → iOS
4. Register iOS app with bundle ID: `com.wecare.ai`
5. Download `GoogleService-Info.plist`
6. Add to Xcode:
   - Open [we_care_ai/ios/Runner.xcworkspace](we_care_ai/ios/Runner.xcworkspace)
   - Drag `GoogleService-Info.plist` into Xcode
   - Check "Add to Runner target"

## Step 3: Build Release Version

```bash
cd we_care_ai

# Get dependencies
flutter pub get

# Clean previous builds
flutter clean

# Build iOS release
flutter build ios --release

# Create IPA file
flutter build ipa --release
```

This creates: `build/ios/ipa/we_care_ai.ipa`

## Step 4: Upload to App Store

### Option A: Using Xcode (Manual)
```bash
# Open Xcode
open ios/Runner.xcworkspace

# In Xcode:
# 1. Select "Runner" target
# 2. General tab → update Version and Build
# 3. Product → Archive
# 4. Organizer → Distribute App
# 5. App Store Connect → Upload
```

### Option B: Using Transporter (Recommended)
```bash
# Download Transporter from App Store
# Then upload IPA:
# Open Transporter → Select we_care_ai.ipa → Deliver
```

## Step 5: App Store Connect Configuration

1. Go to [App Store Connect](https://appstoreconnect.apple.com)
2. Click "My Apps" → "Create app"
3. Fill in:
   - Name: WeCare.ai
   - Bundle ID: com.wecare.ai
   - SKU: wecare-ai
   
4. Fill in App Information:
   - Category: Business
   - Privacy Policy URL: your-domain.com/privacy
   - Support Email: support@wecare.ai

5. Add Screenshots and Description:
   - Minimum: 1 screenshot (5.5" display)
   - Add compelling description and keywords

6. Configure App Review Information:
   - Contact email
   - Demo account (if needed)
   - Notes for reviewers

7. Submit for Review

## Step 6: Post-Submission

After submission (typically 24-48 hours):
- Apple reviews your app
- Check email for review status
- If rejected, review feedback and resubmit
- Once approved, set pricing and availability

## Step 7: Update to Newer Versions

```bash
# Increment version number in pubspec.yaml
version: 1.1.0+2

# Repeat build process starting from Step 3
flutter pub get
flutter clean
flutter build ipa --release
```

## Troubleshooting

### CocoaPods Issues
```bash
cd ios
pod repo update
pod install --repo-update
cd ..
```

### Build Fails with Firebase
```bash
# Update pods
cd ios && pod deintegrate && pod install && cd ..
flutter clean
flutter pub get
flutter build ios --release
```

### IPA Upload Fails
- Verify Bundle ID matches Firebase config
- Check certificate validity
- Ensure provisioning profile is active
- Try using Transporter instead of Xcode

### Slow Review Process
- Review your app content for app store policy violations
- Ensure privacy policy is accurate and complete
- Test thoroughly on real device before submission
- Avoid overly promotional content

## Useful Links

- [App Store Connect](https://appstoreconnect.apple.com)
- [Apple Review Guidelines](https://developer.apple.com/app-store/review/guidelines/)
- [Flutter iOS Deployment](https://flutter.dev/docs/deployment/ios)
- [Firebase iOS Setup](https://firebase.google.com/docs/ios/setup)
