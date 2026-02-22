#!/bin/bash

# WeCare.ai Complete Deployment Script
# This script handles deployment of all project components

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Configuration
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ADMIN_DASHBOARD="$PROJECT_ROOT/admin_dashboard"
FLUTTER_APP="$PROJECT_ROOT/we_care_ai"

# Functions
print_header() {
    echo ""
    echo -e "${GREEN}================================${NC}"
    echo -e "${GREEN}$1${NC}"
    echo -e "${GREEN}================================${NC}"
}

print_error() {
    echo -e "${RED}❌ Error: $1${NC}"
}

print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

# Check prerequisites
check_prerequisites() {
    print_header "Checking Prerequisites"
    
    local missing=()
    
    # Check Firebase CLI
    if ! command -v firebase &> /dev/null; then
        missing+=("Firebase CLI (npm install -g firebase-tools)")
    else
        print_success "Firebase CLI found: $(firebase --version)"
    fi
    
    # Check Flutter
    if ! command -v flutter &> /dev/null; then
        missing+=("Flutter SDK")
    else
        print_success "Flutter found: $(flutter --version | head -n 1)"
    fi
    
    # Check Node.js
    if ! command -v node &> /dev/null; then
        missing+=("Node.js")
    else
        print_success "Node.js found: $(node --version)"
    fi
    
    if [ ${#missing[@]} -ne 0 ]; then
        echo ""
        print_error "Missing prerequisites:"
        printf '%s\n' "${missing[@]}"
        return 1
    fi
    
    print_success "All prerequisites met!"
}

# Deploy admin dashboard
deploy_admin_dashboard() {
    print_header "Deploying Admin Dashboard"
    
    cd "$ADMIN_DASHBOARD"
    
    # Check for .env.production
    if [ ! -f ".env.production" ]; then
        print_error ".env.production file not found!"
        print_warning "Please create $ADMIN_DASHBOARD/.env.production with Firebase configuration"
        return 1
    fi
    
    print_warning "Installing dependencies..."
    npm install
    
    print_warning "Building for production..."
    npm run build
    
    print_warning "Deploying to Firebase Hosting..."
    firebase deploy --only hosting
    
    print_success "Admin Dashboard deployed successfully!"
}

# Build Flutter iOS app
build_ios() {
    print_header "Building iOS App"
    
    cd "$FLUTTER_APP"
    
    print_warning "Getting Flutter dependencies..."
    flutter pub get
    
    print_warning "Cleaning previous builds..."
    flutter clean
    
    print_warning "Building iOS release..."
    flutter build ios --release
    
    print_success "iOS build complete! Next steps:"
    echo "  1. Open ios/Runner.xcworkspace in Xcode (NOT .xcodeproj)"
    echo "  2. Select 'Runner' target"
    echo "  3. Go to Product → Archive"
    echo "  4. Upload to App Store Connect"
}

# Build Flutter Android app
build_android() {
    print_header "Building Android App"
    
    cd "$FLUTTER_APP"
    
    print_warning "Getting Flutter dependencies..."
    flutter pub get
    
    print_warning "Cleaning previous builds..."
    flutter clean
    
    print_warning "Building Android release..."
    flutter build appbundle --release
    
    print_success "Android build complete!"
    echo "  Upload to Google Play Console:"
    echo "  build/app/outputs/bundle/release/app-release.aab"
}

# Deploy Firestore rules
deploy_firestore_rules() {
    print_header "Deploying Firestore Rules"
    
    if [ ! -f "$PROJECT_ROOT/firestore.rules" ]; then
        print_error "firestore.rules file not found!"
        return 1
    fi
    
    firebase deploy --only firestore:rules
    print_success "Firestore rules deployed!"
}

# Deploy Storage rules
deploy_storage_rules() {
    print_header "Deploying Storage Rules"
    
    if [ ! -f "$PROJECT_ROOT/storage.rules" ]; then
        print_error "storage.rules file not found!"
        return 1
    fi
    
    firebase deploy --only storage
    print_success "Storage rules deployed!"
}

# Setup Firebase project
setup_firebase() {
    print_header "Setting Up Firebase Project"
    
    print_warning "Ensure you have:"
    echo "  1. Created a Firebase project at console.firebase.google.com"
    echo "  2. Enabled Firestore, Storage, and Authentication"
    echo "  3. Created a .env.production file with your Firebase config"
    echo ""
    read -p "Are all prerequisites satisfied? (y/n) " -n 1 -r
    echo
    
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        print_warning "Please complete Firebase setup first"
        return 1
    fi
    
    cd "$PROJECT_ROOT"
    firebase login
    firebase init
}

# Main deployment menu
show_menu() {
    echo ""
    echo "WeCare.ai Deployment Options:"
    echo "1. Check prerequisites"
    echo "2. Setup Firebase project"
    echo "3. Deploy admin dashboard"
    echo "4. Build iOS app"
    echo "5. Build Android app"
    echo "6. Deploy Firestore rules"
    echo "7. Deploy Storage rules"
    echo "8. Deploy everything (full deployment)"
    echo "9. Exit"
    echo ""
    read -p "Select option (1-9): " option
}

# Full deployment
deploy_all() {
    print_header "FULL DEPLOYMENT - WeCare.ai"
    
    check_prerequisites || exit 1
    deploy_firestore_rules || exit 1
    deploy_storage_rules || exit 1
    deploy_admin_dashboard || exit 1
    build_ios || print_warning "iOS build skipped"
    build_android || print_warning "Android build skipped"
    
    print_header "Deployment Complete!"
    echo "All components have been built and deployed."
    echo "Next: Submit iOS and Android builds to app stores manually."
}

# Main loop
main() {
    while true; do
        show_menu
        
        case $option in
            1)
                check_prerequisites
                ;;
            2)
                setup_firebase
                ;;
            3)
                deploy_admin_dashboard
                ;;
            4)
                build_ios
                ;;
            5)
                build_android
                ;;
            6)
                deploy_firestore_rules
                ;;
            7)
                deploy_storage_rules
                ;;
            8)
                deploy_all
                ;;
            9)
                print_success "Exiting deployment script"
                exit 0
                ;;
            *)
                print_error "Invalid option"
                ;;
        esac
    done
}

# Run main if script is executed directly
if [ "${BASH_SOURCE[0]}" == "${0}" ]; then
    main
fi
