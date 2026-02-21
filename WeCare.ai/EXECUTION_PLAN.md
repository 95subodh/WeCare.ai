# WeCare.ai Execution Plan

This document provides the exact steps to execute the WeCare.ai deployment on your local machine.

## Prerequisites Installation

### 1. Install Node.js and npm
**Download from:** https://nodejs.org/
- Download the LTS version for your operating system
- Run the installer and follow setup instructions
- **Verify installation:**
```bash
node --version  # Should show version like v18.17.0
npm --version   # Should show version like 9.6.7
```

### 2. Install Firebase CLI
```bash
npm install -g firebase-tools
```
**Verify installation:**
```bash
firebase --version  # Should show version like 12.6.1
```

### 3. Install Flutter SDK
**Download from:** https://flutter.dev/docs/get-started/install
- Follow installation guide for your OS
- **Verify installation:**
```bash
flutter --version  # Should show Flutter version
```

### 4. Install Git
- **Windows:** Download from https://git-scm.com/
- **macOS:** `brew install git` (if you have Homebrew)
- **Linux:** `sudo apt install git` (Ubuntu/Debian)

## Deployment Execution Steps

### Step 1: Clone Repository
```bash
# Clone the WeCare.ai repository
git clone <your-repository-url>
cd WeCare.ai
```

### Step 2: Install Dependencies
```bash
# Install admin dashboard dependencies
cd admin_dashboard
npm install

# Install mobile app dependencies
cd ../we_care_ai
flutter pub get
```

### Step 3: Setup Firebase Project
```bash
# Login to Firebase
firebase login

# Initialize Firebase project
firebase init

# Follow these prompts:
# ? Which Firebase CLI features do you want to set up for this folder?
#   Select: Firestore, Functions, Hosting, Storage
# ? Please select an option: Use an existing project or Create a new project
# ? Select a default Firebase project for this directory: [your-project]
# ? What file should be used for Firestore Rules? admin_dashboard/firebase.rules.json
# ? What file should be used for Firestore indexes? admin_dashboard/firestore.indexes.json
# ? What directory should be the sole source of Firebase Hosting assets? admin_dashboard/dist
# ? What do you want to use as your public directory? dist
# ? Configure as a single-page app (rewrite all urls to /index.html)? Yes
# ? File admin_dashboard/dist/index.html already exists. Overwrite? Yes
```

### Step 4: Configure Environment Variables

#### Admin Dashboard
```bash
# Copy environment template
cp admin_dashboard/.env.example admin_dashboard/.env

# Edit admin_dashboard/.env with your Firebase credentials
# Get credentials from Firebase Console > Project Settings > General
```

#### Mobile App
```bash
# Copy environment template
cp we_care_ai/.env.example we_care_ai/.env

# Edit we_care_ai/.env with your Firebase credentials
```

### Step 5: Deploy Backend Services

#### Deploy Cloud Functions
```bash
# Navigate to functions directory
cd admin_dashboard/functions

# Install dependencies
npm install

# Build the functions
npm run build

# Deploy functions
firebase deploy --only functions
```

#### Deploy Admin Dashboard
```bash
# Navigate back to admin dashboard
cd ../..

# Build the admin dashboard
npm run build

# Deploy to Firebase Hosting
firebase deploy --only hosting
```

### Step 6: Test Deployment
```bash
# Run the deployment test script
./test_deployment.sh

# Get the hosting URL
firebase hosting:channel:url live
```

### Step 7: Mobile App Setup

#### Android Setup
```bash
# Navigate to mobile app
cd we_care_ai

# Configure Android project
cd android
./gradlew clean
cd ..

# Run on Android device/emulator
flutter run
```

#### iOS Setup
```bash
# Navigate to mobile app
cd we_care_ai

# Configure iOS project
cd ios
pod install
cd ..

# Run on iOS device/simulator
flutter run
```

## Post-Deployment Configuration

### 1. Create Admin User
1. Open your admin dashboard URL in browser
2. Register as first admin user
3. Verify email address
4. Log in to admin dashboard

### 2. Configure Settings
1. Set up company information
2. Configure task types and priorities
3. Set up compliance rules
4. Configure AI analysis settings

### 3. Add Users
1. Add employee accounts (caregivers and managers)
2. Assign roles and permissions
3. Set up client profiles
4. Create initial tasks

## Quick Commands Reference

```bash
# Essential commands for deployment
cd WeCare.ai

# Setup Firebase project (automated)
./setup_firebase.sh

# Deploy everything (automated)
./deploy.sh

# Test deployment (automated)
./test_deployment.sh

# Manual commands (if needed)
firebase deploy --only functions
firebase deploy --only hosting
firebase hosting:channel:url live
```

## What You'll Get After Deployment

### Admin Dashboard
- URL: https://your-project-id.web.app
- Features: User management, client management, task management, AI analytics

### Mobile App
- Available on Android and iOS
- Features: Task dashboard, photo capture, GPS tracking, real-time feedback

### Backend Services
- Cloud Functions for authentication and processing
- Firestore database for data storage
- Cloud Storage for photo management

## Troubleshooting

### Common Issues

**Firebase Authentication Errors**
```bash
# Check Firebase project configuration
firebase projects:list
```

**Cloud Functions Deployment Failures**
```bash
# Check function logs
firebase functions:log
```

**Mobile App Connection Issues**
```bash
# Check Firebase configuration in .env files
# Verify internet connectivity
```

## Next Steps After Deployment

1. **Test Thoroughly**: Use the testing checklists in DEPLOYMENT_CHECKLIST.md
2. **Customize**: Brand the application with your company colors
3. **Train Users**: Create training materials for your team
4. **Monitor**: Set up monitoring and alerts
5. **Scale**: Plan for user growth and scaling

## Support

- **Documentation**: DOCUMENTATION.md
- **AI Features**: AI_INTEGRATION.md
- **Quick Start**: QUICK_START.md
- **Troubleshooting**: DEPLOYMENT_STEPS.md

## Ready to Execute!

Once you have the prerequisites installed on your local machine, you can execute these steps to deploy WeCare.ai. The entire process should take approximately 30-45 minutes.

**Start with Step 1: Install Prerequisites** on your local machine, then follow the deployment steps sequentially.

Good luck with your deployment! 🚀