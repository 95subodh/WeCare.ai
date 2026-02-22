# Android App Deployment Guide

## Prerequisites

- Google Play Developer Account ($25 one-time fee)
- Android Studio with Android SDK
- JDK 11 or higher
- Keystore file for app signing

## Step 1: Create Keystore for App Signing

```bash
# Generate keystore (first time only)
keytool -genkey -v -keystore ~/key.jks \
  -keyalgorithm RSA \
  -keysize 2048 \
  -validity 10000 \
  -alias upload \
  -storetype JKS

# You'll be prompted for:
# - Keystore password
# - Key password (can be same)
# - Certificate information (name, organization, etc.)
```

Save the keystore path and passwords securely (e.g., password manager).

## Step 2: Configure Flutter Build Signing

Edit [we_care_ai/android/app/build.gradle](we_care_ai/android/app/build.gradle):

```gradle
android {
    compileSdkVersion 33

    signingConfigs {
        release {
            keyAlias System.getenv("KEY_ALIAS") ?: "upload"
            keyPassword System.getenv("KEY_PASSWORD")
            storeFile file(System.getenv("KEYSTORE_PATH") ?: "/path/to/key.jks")
            storePassword System.getenv("KEYSTORE_PASSWORD")
        }
    }

    buildTypes {
        release {
            signingConfig signingConfigs.release
        }
    }

    defaultConfig {
        applicationId "com.wecare.ai"
        minSdkVersion 21
        targetSdkVersion 33
        versionCode 1
        versionName "1.0.0"
    }
}
```

## Step 3: Update App Configuration

### Update Version Number
Edit [we_care_ai/pubspec.yaml](we_care_ai/pubspec.yaml):
```yaml
version: 1.0.0+1  # Format: version+buildNumber
```

### Update App Name and Package ID
Edit [we_care_ai/android/app/src/main/AndroidManifest.xml](we_care_ai/android/app/src/main/AndroidManifest.xml):
```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android"
    package="com.wecare.ai">
    
    <application
        android:label="WeCare.ai"
        ...>
    </application>
</manifest>
```

## Step 4: Configure Firebase for Android

1. Go to [Firebase Console](https://console.firebase.google.com)
2. Select your project
3. Click "Add app" → Android
4. Register Android app with:
   - Package name: `com.wecare.ai`
   - SHA1 fingerprint (see below)
5. Download `google-services.json`

### Get SHA1 Fingerprint

```bash
# For release signing
keytool -list -v -keystore ~/key.jks -alias upload
# Copy the SHA1 fingerprint

# Alternatively
cd we_care_ai
./gradlew signingReport
```

6. Add `google-services.json` to [we_care_ai/android/app/](we_care_ai/android/app/)

## Step 5: Build Release App Bundle

```bash
cd we_care_ai

# Get dependencies
flutter pub get

# Clean previous builds
flutter clean

# Export keystore variables (optional, or hardcode in build.gradle)
export KEYSTORE_PATH="$HOME/key.jks"
export KEY_ALIAS="upload"
export KEY_PASSWORD="your_key_password"
export KEYSTORE_PASSWORD="your_keystore_password"

# Build App Bundle
flutter build appbundle --release

# Or build APK directly
flutter build apk --release
```

### Output Files

- **App Bundle**: `build/app/outputs/bundle/release/app-release.aab` (Preferred for Play Store)
- **APK**: `build/app/outputs/apk/release/app-release.apk` (Direct installation)

## Step 6: Upload to Google Play

1. Go to [Google Play Console](https://play.google.com/console)
2. Click "Create app"
3. Fill in:
   - App name: WeCare.ai
   - Default language: English
   - App type: Business
   - Category: Business / Healthcare

4. Go to **Release** → **Production**
5. Click "Create new release"
6. Upload `app-release.aab`
7. Click "Review release"
8. Add release notes (e.g., "Initial release")

## Step 7: App Store Listing

Fill in the following sections in Google Play Console:

### App Details
- Description (max 4000 characters)
- Short description (max 80 characters)
- App icon (512x512 px)
- Feature graphic (1024x500 px)
- Screenshots (minimum 2, max 8; 9:16 aspect ratio)
- Promo video (optional)

### Content Rating
1. Go to "Content rating"
2. Fill out questionnaire
3. Save and get rating

### Pricing & Distribution
1. Set pricing (free or paid)
2. Select countries/regions
3. Content rating selection
4. Target audience

### App Access
- Declare required permissions
- Add access instructions if needed

## Step 8: Submit for Review

1. Review all the information
2. Click "Submit" in Release section
3. Accept the terms
4. Submit for review

Review typically takes 2-5 hours (sometimes up to 24 hours).

## Step 9: Post-Launch

After approval:
- Share Play Store link
- Monitor user reviews
- Fix bugs and submit updates
- Continue collecting analytics

## Updating App Version

```bash
# Increment version in pubspec.yaml
version: 1.1.0+2  # Increment both versionCode (build number)

cd we_care_ai
flutter pub get
flutter clean

# Set environment variables (same as before)
export KEYSTORE_PATH="$HOME/key.jks"
export KEY_ALIAS="upload"
export KEY_PASSWORD="your_key_password"
export KEYSTORE_PASSWORD="your_keystore_password"

# Build new bundle
flutter build appbundle --release

# Upload in Google Play Console
```

## Troubleshooting

### Gradle Build Fails
```bash
cd we_care_ai
./gradlew clean
flutter clean
flutter pub get
flutter build appbundle --release
```

### Firebase not Initializing
- Verify `google-services.json` is in correct location
- Check SHA1 fingerprint matches Firebase config
- Rebuild app: `flutter clean && flutter pub get`

### Upload Fails with SHA1 Mismatch
```bash
# Verify the SHA1 in Firebase matches your signing key
keytool -list -v -keystore ~/key.jks -alias upload
# Then update Firebase SHA1 if needed
```

### App Not Visible on Play Store
- Set launch date in Release section
- Check distribution settings include your region
- Wait 2-3 hours for propagation

## Useful Links

- [Google Play Console](https://play.google.com/console)
- [Play Store Policies](https://play.google.com/about/developer-content-policy/)
- [Flutter Android Deployment](https://flutter.dev/docs/deployment/android)
- [Firebase Android Setup](https://firebase.google.com/docs/android/setup)
- [Android App Bundle Help](https://developer.android.com/guide/app-bundle)
