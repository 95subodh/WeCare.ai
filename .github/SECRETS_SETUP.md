# GitHub Actions Secrets Quick Setup

## Quick Copy-Paste Commands

### Android Setup

Get your keystore as base64:
```bash
base64 -i ~/wecare-ai.jks | pbcopy
```
Then paste this into `ANDROID_KEYSTORE_B64` secret in GitHub.

---

## GitHub Secrets Configuration

Go to: **Settings → Secrets and variables → Actions** in your repository

Click **New repository secret** for each:

### Android Secrets (6 total)

| Secret Name | Value | Example |
|------------|--------|---------|
| ANDROID_KEYSTORE_B64 | Base64-encoded keystore | (output from command above) |
| ANDROID_KEYSTORE_PASSWORD | Keystore password | wecare123 |
| ANDROID_KEY_ALIAS | Key alias in keystore | wecare-upload |
| ANDROID_KEY_PASSWORD | Key password | wecare123 |
| GOOGLE_PLAY_SERVICE_ACCOUNT_JSON | Full JSON from Google Play Console | {"type": "service_account", ...} |

### iOS Secrets (8 total)

| Secret Name | Value | How to Get |
|------------|--------|-----------|
| APPLE_ID | Apple ID email | your-email@apple.com |
| APPLE_ID_PASSWORD | App-specific password | Generate at appleid.apple.com |
| IOS_CERTIFICATE_PASSWORD | Certificate .p12 password | (Password you set when exporting) |
| IOS_CODE_SIGN_IDENTITY | Signing identity | "Apple Distribution: Your Name (3ABC3DEF5GH)" |
| IOS_DISTRIBUTION_CERTIFICATE_B64 | Base64 distribution cert | `base64 -i cert.p12 \| pbcopy` |
| IOS_PROVISIONING_PROFILE_B64 | Base64 provisioning profile | `base64 -i profile.mobileprovision \| pbcopy` |
| IOS_PROVISIONING_PROFILE_SPECIFIER | Profile name | "iOS Team Provisioning Profile" |
| KEYCHAIN_PASSWORD | Temporary keychain password | any-secure-password-123 |

---

## Initial Setup Steps

### 1. Android - Get Keystore Details
```bash
# Current keystore location
ls -la ~/wecare-ai.jks

# View keystore info
keytool -list -v -keystore ~/wecare-ai.jks -alias wecare-upload -storepass wecare123
```

### 2. Android - Get Google Play Service Account
1. Go to [Google Play Console](https://play.google.com/console)
2. Settings → API access
3. Create new service account (or use existing)
4. Grant "Admin" role
5. Create key → JSON format
6. Download and copy entire JSON content

### 3. iOS - Export Distribution Certificate
1. Open Keychain Access
2. Find "Apple Distribution: Your Name" certificate
3. Right-click → Export → save as .p12
4. Note the password you set
5. Convert to base64: `base64 -i cert.p12 | pbcopy`

### 4. iOS - Download Provisioning Profile
1. Go to [Apple Developer](https://developer.apple.com)
2. Certificates, Identifiers & Profiles
3. Download distribution provisioning profile
4. Convert to base64: `base64 -i profile.mobileprovision | pbcopy`

### 5. iOS - Create App-Specific Password
1. Visit [https://appleid.apple.com/account/manage](https://appleid.apple.com/account/manage)
2. Security → App-Specific Passwords
3. Generate new password for "App Store Connect"
4. Use this in `APPLE_ID_PASSWORD`

---

## After Adding Secrets

1. **Verify secrets are accessible:**
   - Go to Settings → Secrets and variables → Actions
   - All secrets should be listed (values hidden)

2. **Test the workflow:**
   - Go to **Actions** tab
   - Click **Android Build & Release** or **iOS Build & Release**
   - Click **Run workflow** → **Run workflow** button

3. **Monitor build:**
   - Click the workflow run that appears
   - Watch logs in real-time
   - Check for errors (usually certificate/provisioning issues)

---

## Common Issues

| Issue | Solution |
|-------|----------|
| "No Android SDK found" | Should not happen on GitHub runners - check gradle errors |
| "Failed to authenticate with GitHub" | Ensure `GITHUB_TOKEN` is available (automatic) |
| iOS cert import fails | Verify certificate .p12 password matches `IOS_CERTIFICATE_PASSWORD` |
| Provisioning profile expires | Download new profile from Apple Developer, get new base64 |
| TestFlight upload fails | Check App-Specific Password is correct (not main Apple ID password) |

---

## Credentials You Already Have

From previous setup:
- ✅ Android keystore: `~/wecare-ai.jks`
- ✅ Keystore password: `wecare123`
- ✅ Key alias: `wecare-upload`
- ✅ Key password: `wecare123`
- ✅ Android package: `com.wecare.ai`
- ✅ iOS bundle ID: `com.wecare.ai`

You'll need to acquire:
- ❌ Google Play service account JSON (from Google Play Console)
- ❌ iOS distribution certificate (from Apple)
- ❌ iOS provisioning profile (from Apple)
- ❌ iOS Code Sign Identity (from Xcode/Apple)
