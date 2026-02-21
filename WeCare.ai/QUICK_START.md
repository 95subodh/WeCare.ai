# WeCare.ai Quick Start Guide

Get your WeCare.ai platform up and running quickly with this step-by-step guide.

## Prerequisites

- [ ] Node.js (version 16 or higher)
- [ ] npm or yarn
- [ ] Firebase CLI (`npm install -g firebase-tools`)
- [ ] Flutter SDK (for mobile app)
- [ ] Git

## Quick Setup (15 minutes)

### Step 1: Clone and Setup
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

# Select the following services:
# - Firestore
# - Functions
# - Hosting
# - Storage
```

### Step 3: Configure Environment
```bash
# Copy environment files
cp admin_dashboard/.env.example admin_dashboard/.env
cp we_care_ai/.env.example we_care_ai/.env

# Edit .env files with your Firebase project credentials
# Get credentials from Firebase Console > Project Settings
```

### Step 4: Deploy Backend
```bash
# Deploy Cloud Functions
cd admin_dashboard/functions
npm install
npm run build
firebase deploy --only functions

# Deploy Admin Dashboard
cd ../..
firebase deploy --only hosting
```

### Step 5: Test Deployment
```bash
# Test the deployment
./test_deployment.sh

# Access your admin dashboard
firebase hosting:channel:url live
```

## Mobile App Setup

### Android Setup
```bash
# Configure Android project
cd we_care_ai/android
./gradlew clean

# Run on Android device/emulator
cd ..
flutter run
```

### iOS Setup
```bash
# Configure iOS project
cd we_care_ai/ios
pod install

# Run on iOS device/simulator
cd ..
flutter run
```

## First-Time Configuration

### Create Admin User
1. Access your admin dashboard URL
2. Register as the first admin user
3. Verify your email address
4. Log in to the admin dashboard

### Configure Settings
1. Set up company information
2. Configure task types and priorities
3. Set up compliance rules
4. Configure AI analysis settings

### Add Users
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

### Getting Help

1. **Check Logs**: Use Firebase Console logs for debugging
2. **Documentation**: Refer to `WeCare.ai/DEPLOYMENT.md`
3. **Testing Guide**: Use `WeCare.ai/DEPLOYMENT_CHECKLIST.md`
4. **AI Integration**: See `WeCare.ai/AI_INTEGRATION.md`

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

You're now ready to use WeCare.ai! 🎉