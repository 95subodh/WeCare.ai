# GitHub Actions Setup Guide

This document explains how to set up GitHub Actions for automated iOS and Android builds.

## Overview

Two workflows are configured:
- **android-build.yml**: Builds AAB for Google Play (triggers on main/develop push)
- **ios-build.yml**: Builds IPA for App Store (triggers on main/develop push)

## Required GitHub Secrets

Add these secrets to your GitHub repository settings (Settings → Secrets and variables → Actions):

### Android Secrets

1. **ANDROID_KEYSTORE_B64** (Required)
   - Base64-encoded keystore file
   - Generate: `base64 -i ~/wecare-ai.jks`
   - Copy output and paste in GitHub secret

2. **ANDROID_KEYSTORE_PASSWORD**
   - Password for your keystore (e.g., `wecare123`)

3. **ANDROID_KEY_ALIAS**
   - Alias name (e.g., `wecare-upload`)

4. **ANDROID_KEY_PASSWORD**
   - Key password (e.g., `wecare123`)

5. **GOOGLE_PLAY_SERVICE_ACCOUNT_JSON** (Required for Play Store upload)
   - Full JSON content from Google Play service account
   - Download from Google Play Console → Settings → API access
   - Steps:
     1. Go to Google Play Console → Project settings → API access
     2. Create service account if not exists
     3. Download JSON key
     4. Copy entire content as secret

### iOS Secrets

1. **IOS_DISTRIBUTION_CERTIFICATE_B64** (Required)
   - Base64-encoded .p12 distribution certificate
   - Generate: `base64 -i MyCertificate.p12`

2. **IOS_CERTIFICATE_PASSWORD** (Required)
   - Password for .p12 certificate

3. **IOS_PROVISIONING_PROFILE_B64** (Required)
   - Base64-encoded provisioning profile
   - Generate: `base64 -i "iOS Team Provisioning Profile.mobileprovision"`

4. **IOS_CODE_SIGN_IDENTITY**
   - Identity string (e.g., "Apple Distribution: Your Name (XXXXXX)")

5. **IOS_PROVISIONING_PROFILE_SPECIFIER**
   - Profile name as shown in Xcode

6. **APPLE_ID** (Required)
   - Your Apple ID email

7. **APPLE_ID_PASSWORD** (Required)
   - App-specific password (NOT your Apple ID password)
   - Generate at: https://appleid.apple.com/account/manage

8. **KEYCHAIN_PASSWORD** (Required)
   - Temporary password for keychain during build

## Step-by-Step Setup

### For Android:

1. **Get Keystore Details**:
   ```bash
   # List keystore info
   keytool -list -v -keystore ~/wecare-ai.jks -alias wecare-upload -storepass wecare123
   ```

2. **Create Base64 Secret**:
   ```bash
   base64 -i ~/wecare-ai.jks | pbcopy  # macOS
   # Linux: cat ~/wecare-ai.jks | base64
   ```
   Paste in `ANDROID_KEYSTORE_B64` secret

3. **Set Other Android Secrets**:
   - ANDROID_KEYSTORE_PASSWORD: `wecare123`
   - ANDROID_KEY_ALIAS: `wecare-upload`
   - ANDROID_KEY_PASSWORD: `wecare123`

4. **Get Google Play Service Account**:
   - Go to [Google Play Console](https://play.google.com/console)
   - Settings → API access → Create service account
   - Grant "Admin" role
   - Create and download JSON key
   - Paste entire JSON content in `GOOGLE_PLAY_SERVICE_ACCOUNT_JSON`

### For iOS:

1. **Export Distribution Certificate**:
   ```bash
   # In Keychain Access:
   # 1. Find your Apple Distribution certificate
   # 2. Right-click → Export
   # 3. Save as MyCert.p12
   # 4. Record the password you set
   base64 -i MyCert.p12 | pbcopy  # macOS
   ```
   Paste in `IOS_DISTRIBUTION_CERTIFICATE_B64`

2. **Get Provisioning Profile**:
   - Go to [Apple Developer](https://developer.apple.com)
   - Certificates, Identifiers & Profiles → Provisioning Profiles
   - Find your distribution provisioning profile
   - Download it
   ```bash
   base64 -i "iOS Team Provisioning Profile.mobileprovision" | pbcopy
   ```
   Paste in `IOS_PROVISIONING_PROFILE_B64`

3. **Create App-Specific Password**:
   - Visit https://appleid.apple.com/account/manage
   - Security → App-Specific Passwords
   - Generate new password
   - Paste in `APPLE_ID_PASSWORD`

4. **Set Other iOS Secrets**:
   - APPLE_ID: your-email@apple.com
   - IOS_CERTIFICATE_PASSWORD: (password used when exporting .p12)
   - KEYCHAIN_PASSWORD: any secure password (used during build)
   - IOS_CODE_SIGN_IDENTITY: "Apple Distribution: Your Name (XXXXXX)"
   - IOS_PROVISIONING_PROFILE_SPECIFIER: exact profile name

## How It Works

### On Push to `main` branch:
- Builds Android AAB and uploads to Google Play **Internal Testing** track
- Builds iOS IPA and uploads to TestFlight

### On Push to `develop` branch:
- Builds artifacts and creates **draft GitHub Release**
- No automatic submission (manual review step)

### Manual Trigger:
- Click "Run workflow" in Actions tab to build on-demand

## Monitoring Builds

1. Go to repository → **Actions** tab
2. Click workflow run to see logs
3. Artifacts available after successful build
4. Status badge can be added to README:
   ```markdown
   ![Android Build](https://github.com/USERNAME/WeCare.ai/workflows/Android%20Build%20%26%20Release/badge.svg)
   ![iOS Build](https://github.com/USERNAME/WeCare.ai/workflows/iOS%20Build%20%26%20Release/badge.svg)
   ```

## Troubleshooting

### Android build fails with "No Android SDK found"
- GitHub Actions runner has SDK pre-installed
- Check logs for specific gradle errors

### iOS build fails with certificate/provisioning
- Verify secrets are base64-encoded correctly
- Ensure provisioning profile hasn't expired
- Check Code Signing Identity format

### TestFlight upload fails
- Verify App-Specific Password is correct
- Ensure Apple ID has access to app in App Store Connect
- Check if build number already exists

## Disabling Workflows

To disable a workflow temporarily:
1. Go to Actions tab
2. Click workflow name
3. Click "..." menu → Disable workflow

## Next Steps

1. Add secrets to GitHub repository
2. Commit and push this setup to repository
3. Monitor first build in Actions tab
4. Test on internal testing tracks before production

---

For questions or issues, see [GitHub Actions Documentation](https://docs.github.com/en/actions)
