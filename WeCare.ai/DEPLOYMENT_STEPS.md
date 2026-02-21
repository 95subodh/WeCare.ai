# WeCare.ai Deployment Steps

Follow these step-by-step instructions to deploy the WeCare.ai platform on your local machine.

## Prerequisites Installation

### 1. Install Node.js and npm
Download and install Node.js from [nodejs.org](https://nodejs.org/):
- Download the LTS version for your operating system
- Run the installer and follow the setup instructions
- Verify installation:
```bash
node --version
npm --version
```

### 2. Install Firebase CLI
```bash
npm install -g firebase-tools
```

### 3. Install Flutter SDK (for mobile app)
Download and install Flutter from [flutter.dev](https://flutter.dev/docs/get-started/install):
- Follow the installation guide for your operating system
- Verify installation:
```bash
flutter --version
```

### 4. Install Git
- **Windows**: Download from [git-scm.com](https://git-scm.com/)
- **macOS**: `brew install git` (if you have Homebrew) or download from [git-scm.com](https://git-scm.com/)
- **Linux**: `sudo apt install git` (Ubuntu/Debian) or `sudo yum install git` (CentOS/RHEL)

## Deployment Steps

### Step 1: Clone and Setup Repository
```bash
# Clone the repository
git clone <repository-url>
cd WeCare.ai

# Install admin dashboard dependencies
cd admin_dashboard
npm install

# Install mobile app dependencies
cd ../we_care_ai
flutter pub get
```

### Step 2: Firebase Project Setup
```bash
# Login to Firebase
firebase login

# Initialize Firebase project
firebase init

# When prompted, select the following services:
# - Firestore
# - Functions
# - Hosting
# - Storage

# Choose the following options:
# - Use an existing project or create a new one
# - Set database rules to: admin_dashboard/firebase.rules.json
# - Set database indexes to: admin_dashboard/firestore.indexes.json
# - Set functions directory to: admin_dashboard/functions
# - Set public directory to: admin_dashboard/dist
# - Configure as single-page app (SPA): Yes
# - Overwrite existing files: Yes
```

### Step 3: Configure Environment Variables

#### Admin Dashboard Configuration
```bash
# Copy environment template
cp admin_dashboard/.env.example admin_dashboard/.env

# Edit the .env file with your Firebase credentials
# Get credentials from Firebase Console > Project Settings > General
```

#### Mobile App Configuration
```bash
# Copy environment template
cp we_care_ai/.env.example we_care_ai/.env

# Edit the .env file with your Firebase credentials
```

### Step 4: Deploy Backend Services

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

### Step 5: Test Deployment
```bash
# Run the deployment test script
./test_deployment.sh

# Get the hosting URL
firebase hosting:channel:url live
```

### Step 6: Mobile App Setup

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
1. Open your admin dashboard URL in a browser
2. Register as the first admin user
3. Verify your email address
4. Log in to the admin dashboard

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

## Testing Your Setup

### Admin Dashboard Tests
- [ ] User registration and login
- [ ] Employee management
- [ ] Client management
- [ ] Task creation and assignment
- [ ] Photo upload and AI analysis
- [ ] Analytics and reporting

### Mobile App Tests
- [ ] User authentication
- [ ] Task dashboard
- [ ] Photo capture and upload
- [ ] GPS tracking
- [ ] Client profile access
- [ ] Real-time feedback

### Integration Tests
- [ ] Data synchronization between mobile and web
- [ ] Real-time updates
- [ ] Photo processing and AI analysis
- [ ] Notifications and alerts

## Troubleshooting

### Common Issues

**Firebase Authentication Errors**
```bash
# Check Firebase project configuration
firebase projects:list

# Verify authentication settings in Firebase Console
```

**Cloud Functions Deployment Failures**
```bash
# Check function logs
firebase functions:log

# Verify dependencies
cd admin_dashboard/functions
npm install
```

**Mobile App Connection Issues**
```bash
# Check Firebase configuration
# Verify internet connectivity
# Check API keys and credentials
```

**AI Analysis Not Working**
```bash
# Verify Google Cloud Vision API setup
# Check API key configuration
# Test with sample images
```

## Next Steps

1. **Customize**: Brand the application with your company colors and logo
2. **Train Users**: Create training materials for your team
3. **Scale**: Monitor usage and plan for scaling
4. **Improve**: Collect feedback and make improvements

## Support

- **Documentation**: `WeCare.ai/DOCUMENTATION.md`
- **Deployment Guide**: `WeCare.ai/DEPLOYMENT.md`
- **AI Features**: `WeCare.ai/AI_INTEGRATION.md`
- **Testing**: `WeCare.ai/DEPLOYMENT_CHECKLIST.md`

## Production Checklist

Before going live:
- [ ] Complete all testing
- [ ] Set up monitoring and alerts
- [ ] Configure backups
- [ ] Train your team
- [ ] Review security settings
- [ ] Plan for support and maintenance

## Quick Commands Reference

```bash
# Essential commands for deployment
cd WeCare.ai

# Setup Firebase project
./setup_firebase.sh

# Deploy everything
./deploy.sh

# Test deployment
./test_deployment.sh

# Admin dashboard
cd admin_dashboard
npm install
npm run build
firebase deploy --only hosting

# Cloud functions
cd admin_dashboard/functions
npm install
npm run build
firebase deploy --only functions

# Mobile app
cd we_care_ai
flutter pub get
flutter run
```

You're now ready to deploy WeCare.ai! 🎉