# GitHub Actions CI/CD Setup - Complete Guide

## Overview

This project uses GitHub Actions to automatically build iOS and Android apps on every code push. No local setup needed!

### What Happens Automatically

- **On push to `main` branch**: Builds and uploads to internal testing tracks
  - Android: Uploads AAB to Google Play Internal Testing
  - iOS: Uploads to TestFlight
  
- **On push to `develop` branch**: Creates draft releases for review
  - Both apps available as artifacts for manual testing

## Quick Start (5 minutes)

### Step 1: Prepare Your Secrets

Run the helper script to organize your files:

```bash
./.github/setup-secrets.sh
```

This will:
- Verify your existing Android keystore
- Convert files to base64 format
- Guide you through iOS certificate export
- Help organize credentials

### Step 2: Add Secrets to GitHub

1. Go to your GitHub repository
2. Click **Settings** → **Secrets and variables** → **Actions**
3. Add these secrets:

### Android Secrets (Get from your current setup)

```
ANDROID_KEYSTORE_B64 = [base64 of ~/wecare-ai.jks]
ANDROID_KEYSTORE_PASSWORD = wecare123
ANDROID_KEY_ALIAS = wecare-upload
ANDROID_KEY_PASSWORD = wecare123
GOOGLE_PLAY_SERVICE_ACCOUNT_JSON = [JSON from Google Play Console]
```

### iOS Secrets (Requires Apple Developer setup)

```
APPLE_ID = your-email@apple.com
APPLE_ID_PASSWORD = [app-specific password from appleid.apple.com]
IOS_CERTIFICATE_PASSWORD = [password when exporting .p12]
IOS_CODE_SIGN_IDENTITY = [from Xcode]
IOS_DISTRIBUTION_CERTIFICATE_B64 = [base64 of certificate.p12]
IOS_PROVISIONING_PROFILE_B64 = [base64 of profile.mobileprovision]
IOS_PROVISIONING_PROFILE_SPECIFIER = [profile name]
KEYCHAIN_PASSWORD = [any secure password]
```

### Step 3: Test the Build

Go to **Actions** tab → Select a workflow → **Run workflow** → **Run workflow**

Watch the build logs in real-time. It takes ~10-15 minutes total.

## Detailed Setup Guide

### Android Setup

You already have:
- ✅ Keystore: `~/wecare-ai.jks`
- ✅ Password: `wecare123`
- ✅ Package: `com.wecare.ai`

**You need to get:**

**Google Play JSON** (for uploading to Play Store):
1. Go to https://play.google.com/console
2. Settings → API access
3. Create a service account (or use existing)
4. Grant it Admin role
5. Create a JSON key
6. Download the JSON file
7. Copy entire content as `GOOGLE_PLAY_SERVICE_ACCOUNT_JSON`

**Verify keystore is ready:**
```bash
keytool -list -v -keystore ~/wecare-ai.jks -alias wecare-upload -storepass wecare123
```

### iOS Setup

**You need to:**

1. **Export Distribution Certificate As .p12**
   - Open Keychain Access
   - Find "Apple Distribution: Your Name" cert
   - Right-click → Export
   - Save as `certificate.p12`
   - Set password (remember it!)
   - Convert to base64:
     ```bash
     base64 -i certificate.p12 | pbcopy
     ```
   - Paste as `IOS_DISTRIBUTION_CERTIFICATE_B64`

2. **Download Provisioning Profile**
   - Go to https://developer.apple.com
   - Certs, IDs & Profiles → Provisioning Profiles
   - Download distribution profile for `com.wecare.ai`
   - Save as `profile.mobileprovision`
   - Convert to base64:
     ```bash
     base64 -i profile.mobileprovision | pbcopy
     ```
   - Paste as `IOS_PROVISIONING_PROFILE_B64`

3. **Create App-Specific Password**
   - Go to https://appleid.apple.com/account/manage
   - Sign in with your Apple ID
   - Security → App-Specific Passwords
   - Select "App Store Connect"
   - Generate password
   - Use as `APPLE_ID_PASSWORD` (NOT your main Apple ID password)

4. **Get Code Signing Identity**
   - Run on your Mac:
     ```bash
     security find-identity -v -p codesigning
     ```
   - Look for line that says "Apple Distribution..."
   - Copy it (format: `Apple Distribution: Name (XXXXX)`)
   - Use as `IOS_CODE_SIGN_IDENTITY`

## Workflow Files

### `.github/workflows/android-build.yml`
- Triggers on: Push to main/develop with changes in `we_care_ai/`
- Steps:
  1. Check out code
  2. Set up Java 17
  3. Set up Flutter
  4. Download dependencies
  5. Create keystore from base64 secret
  6. Build AAB (App Bundle) for release
  7. Upload to Google Play Internal Testing (if main branch)
  8. Upload logs and artifacts

### `.github/workflows/ios-build.yml`
- Triggers on: Push to main/develop with changes in `we_care_ai/`
- Steps:
  1. Check out code
  2. Set up Flutter
  3. Install CocoaPods
  4. Import certificates and provisioning profile
  5. Build Flutter iOS app
  6. Create Xcode archive
  7. Export IPA
  8. Upload to TestFlight (if main branch)
  9. Upload logs and artifacts

## Monitoring Builds

1. Go to repository → **Actions** tab
2. See all workflow runs
3. Click a run to see detailed logs
4. Check "Artifacts" section for: logs, APKs, IPAs

## Branch Strategy

```
main (production)
  ↓ Every push builds and uploads to:
    - Google Play: Internal Testing
    - Apple App Store: TestFlight
  
develop (staging)
  ↓ Every push builds and creates:
    - Draft GitHub Release with artifacts
    - No automatic store submission
```

## Disabling Workflows

To temporarily disable a workflow:

1. Go to **Actions** tab
2. Click workflow name
3. Click **...** menu → **Disable workflow**

To re-enable:
- Click **...** menu → **Enable workflow**

## Common Tasks

### How do I manually trigger a build?

1. Go to **Actions** → Select workflow
2. Click **Run workflow** dropdown
3. Select branch (main or develop)
4. Click **Run workflow** button

### How do I get the built APK/IPA?

1. Go to completed workflow run
2. Click **Artifacts** section
3. Download `android-build-artifacts` or `ios-build-artifacts`
4. Files are inside

### How do I release to production?

**For Android:**
1. Build succeeds on main branch
2. AAB automatically uploads to Google Play Internal Testing
3. Test on internal testing track
4. When ready: Google Play Console → Release to Production

**For iOS:**
1. Build succeeds on main branch
2. IPA automatically uploads to TestFlight
3. Test with beta testers
4. When ready: App Store Connect → Submit for Review

### Something failed - how do I debug?

1. Go to **Actions** tab
2. Click the failed run
3. Expand the step that failed
4. Read full error log
5. Common issues:
   - Certificate expired: Get new one from Apple
   - Provisioning profile not found: Check secret name matches
   - Wrong password: Verify secret values
   - Java/Flutter version issues: Check runner recent changes

## Troubleshooting

| Problem | Solution |
|---------|----------|
| "No Android SDK found" on GitHub runner | This shouldn't happen - SDK is pre-installed. Check gradle errors below |
| Certificate import fails | Verify IOS_CERTIFICATE_PASSWORD is correct |
| Provisioning profile error | Check IOS_PROVISIONING_PROFILE_B64 is valid base64 |
| TestFlight upload rejected | Ensure build number is unique in first line of error |
| "Unauthorized" error | Check all secrets are set and not expired |
| Build hangs on CocoaPods | Increase timeout in ios-build.yml (usually takes 5-10 min first time) |

## File Locations

Key files for reference:

```
.github/
├── workflows/
│   ├── android-build.yml       # Android CI/CD pipeline
│   └── ios-build.yml           # iOS CI/CD pipeline
├── GITHUB_ACTIONS_SETUP.md     # Detailed setup guide
├── SECRETS_SETUP.md            # Secrets quick reference
├── setup-secrets.sh            # Helper script to prepare secrets
└── CI_CD_DEPLOYMENT.md         # This file
```

## Next Steps

1. **Run setup helper:**
   ```bash
   ./.github/setup-secrets.sh
   ```

2. **Add secrets to GitHub:**
   - Settings → Secrets and variables → Actions
   - Create each secret listed above

3. **Test first build:**
   - Actions tab → Select "Android Build & Release" → Run workflow
   - Or make a small code change and push to main

4. **Configure stores** (when builds work):
   - Google Play Console: Set up app listing, prices, privacy
   - App Store Connect: Set up app info, pricing, screenshots

5. **Launch to production:**
   - Main branch pushes auto-upload to testing tracks
   - When ready, promote to production in respective stores

## Success Indicators

✅ First major build milestone achieved when:
- Android build completes without errors (5-10 min)
- iOS build completes without errors (10-15 min)
- Artifacts are available for download
- No "Unauthorized" or certificate errors

✅ Full success when:
- Builds auto-upload to Google Play Internal Testing
- Builds auto-upload to TestFlight
- You can download and test the apps

## Support & Questions

- GitHub Actions docs: https://docs.github.com/en/actions
- Flutter CI/CD: https://docs.flutter.dev/deployment
- Firebase Cloud Functions for notifications: https://firebase.google.com/docs/cloud-messaging
