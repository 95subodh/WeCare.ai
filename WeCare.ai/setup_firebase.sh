#!/bin/bash

echo "🚀 Setting up WeCare.ai Firebase Project..."

# Check if Firebase CLI is installed
if ! command -v firebase &> /dev/null; then
    echo "❌ Firebase CLI not found. Please install it first:"
    echo "   npm install -g firebase-tools"
    exit 1
fi

# Login to Firebase
echo "📝 Logging in to Firebase..."
firebase login

# Initialize Firebase project
echo "🏗️  Initializing Firebase project..."
firebase init

echo "✅ Firebase setup complete!"
echo ""
echo "📋 Next steps:"
echo "1. Configure your Firebase project in the Firebase Console"
echo "2. Enable the following services:"
echo "   - Authentication"
echo "   - Firestore Database"
echo "   - Cloud Storage"
echo "   - Cloud Functions"
echo "   - Hosting"
echo "3. Set up environment variables in .env files"
echo "4. Run: firebase deploy --only functions"
echo "5. Run: firebase deploy --only hosting"