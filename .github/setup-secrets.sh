#!/bin/bash

# GitHub Actions Secrets Setup Helper
# This script helps you prepare values for GitHub Actions secrets

set -e

echo "=== WeCare.ai GitHub Actions Setup Helper ==="
echo ""
echo "This script will help you prepare secrets needed for automated builds."
echo ""

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Check prerequisites
echo -e "${BLUE}[1/5] Checking Prerequisites...${NC}"

# Check if keystore exists
if [ ! -f ~/wecare-ai.jks ]; then
    echo -e "${RED}✗ Keystore not found at ~/wecare-ai.jks${NC}"
    exit 1
fi
echo -e "${GREEN}✓ Keystore found${NC}"

# Function to encode to base64
encode_to_base64() {
    if [[ "$OSTYPE" == "darwin"* ]]; then
        # macOS
        cat "$1" | base64 | pbcopy
        echo "✓ Base64 copied to clipboard (macOS)"
    else
        # Linux
        cat "$1" | base64 > "${1}.b64"
        echo "✓ Base64 saved to ${1}.b64"
    fi
}

# Android Setup
echo ""
echo -e "${BLUE}[2/5] Android Setup${NC}"
echo ""
echo "Option 1: Generate new secrets from existing keystore"
echo "Option 2: Skip (using existing keystore)"
read -p "Choose option (1/2): " android_option

if [ "$android_option" = "1" ]; then
    # Get keystore password
    read -sp "Enter keystore password: " keystore_pass
    echo ""
    
    # Verify keystore
    if keytool -list -keystore ~/wecare-ai.jks -storepass "$keystore_pass" > /dev/null 2>&1; then
        echo -e "${GREEN}✓ Keystore verified${NC}"
        
        # Generate base64 version
        echo ""
        echo "Converting keystore to base64..."
        encode_to_base64 ~/wecare-ai.jks
        
        # Show current keystore details
        echo ""
        echo "Current keystore details:"
        keytool -list -v -keystore ~/wecare-ai.jks -storepass "$keystore_pass"
        
    else
        echo -e "${RED}✗ Invalid keystore password${NC}"
        exit 1
    fi
fi

# Google Play Setup
echo ""
echo -e "${BLUE}[3/5] Google Play Setup${NC}"
echo ""
echo "To get Google Play service account JSON:"
echo "1. Go to https://play.google.com/console"
echo "2. Settings → API access"
echo "3. Create service account or use existing"
echo "4. Grant Admin role"
echo "5. Create key → JSON format"
echo "6. Download and save as google-play-service-account.json"
echo ""

if [ -f ~/google-play-service-account.json ]; then
    echo -e "${GREEN}✓ Found ~/google-play-service-account.json${NC}"
    echo ""
    read -p "Create base64 encoded version? (y/n): " create_b64
    if [ "$create_b64" = "y" ]; then
        encode_to_base64 ~/google-play-service-account.json
    fi
else
    echo -e "${YELLOW}! Google Play service account JSON not found at ~/google-play-service-account.json${NC}"
    echo "  You'll need to add this manually as GOOGLE_PLAY_SERVICE_ACCOUNT_JSON secret"
fi

# iOS Setup
echo ""
echo -e "${BLUE}[4/5] iOS Signing Setup${NC}"
echo ""
echo "To prepare iOS certificates and profiles:"
echo "1. Open Keychain Access"
echo "2. Find your Apple Distribution certificate"
echo "3. Right-click → Export → Save as certificate.p12"
echo "4. Remember the password you set"
echo ""

if [ -f ~/certificate.p12 ]; then
    echo -e "${GREEN}✓ Found ~/certificate.p12${NC}"
    echo ""
    read -sp "Enter certificate.p12 password: " cert_pass
    echo ""
    encode_to_base64 ~/certificate.p12
else
    echo -e "${YELLOW}! Certificate not found at ~/certificate.p12${NC}"
    echo "  Follow steps above to export"
fi

echo ""
echo "To get iOS provisioning profile:"
echo "1. Go to https://developer.apple.com"
echo "2. Certificates, Identifiers & Profiles"
echo "3. Download your distribution provisioning profile"
echo "4. Save as provisioning_profile.mobileprovision"
echo ""

if [ -f ~/provisioning_profile.mobileprovision ]; then
    echo -e "${GREEN}✓ Found ~/provisioning_profile.mobileprovision${NC}"
    echo ""
    read -p "Create base64 encoded version? (y/n): " create_b64
    if [ "$create_b64" = "y" ]; then
        encode_to_base64 ~/provisioning_profile.mobileprovision
    fi
else
    echo -e "${YELLOW}! Provisioning profile not found${NC}"
fi

# App-Specific Password
echo ""
echo -e "${BLUE}[5/5] Apple ID App-Specific Password${NC}"
echo ""
echo "To create an app-specific password:"
echo "1. Visit https://appleid.apple.com/account/manage"
echo "2. Sign in with your Apple ID"
echo "3. Security → App-Specific Passwords"
echo "4. Select 'App Store Connect'"
echo "5. Generate new password"
echo "6. Copy and use as APPLE_ID_PASSWORD secret"
echo ""

# Summary
echo -e "${GREEN}=== Setup Complete ===${NC}"
echo ""
echo "Values to add as GitHub secrets:"
echo ""
echo "Required for Android:"
echo "  □ ANDROID_KEYSTORE_B64 (copied to clipboard)"
echo "  □ ANDROID_KEYSTORE_PASSWORD"
echo "  □ ANDROID_KEY_ALIAS (wecare-upload)"
echo "  □ ANDROID_KEY_PASSWORD"
echo "  □ GOOGLE_PLAY_SERVICE_ACCOUNT_JSON"
echo ""
echo "Required for iOS:"
echo "  □ APPLE_ID"
echo "  □ APPLE_ID_PASSWORD (app-specific, from appleid.apple.com)"
echo "  □ IOS_CERTIFICATE_PASSWORD"
echo "  □ IOS_CODE_SIGN_IDENTITY"
echo "  □ IOS_DISTRIBUTION_CERTIFICATE_B64 (copied to clipboard)"
echo "  □ IOS_PROVISIONING_PROFILE_B64"
echo "  □ IOS_PROVISIONING_PROFILE_SPECIFIER"
echo "  □ KEYCHAIN_PASSWORD (any secure password)"
echo ""
echo "Next steps:"
echo "1. Go to GitHub repo → Settings → Secrets and variables → Actions"
echo "2. Click 'New repository secret' for each value above"
echo "3. Paste the values you prepared"
echo "4. Go to Actions tab and run workflows to test"
echo ""
