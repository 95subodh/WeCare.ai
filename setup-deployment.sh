#!/bin/bash

# Quick Setup Script for WeCare.ai Deployment
# This script helps with initial Firebase setup

set -e

echo "🚀 WeCare.ai Deployment Setup"
echo "=============================="
echo ""

# Check if Firebase CLI is installed
if ! command -v firebase &> /dev/null; then
    echo "❌ Firebase CLI not found!"
    echo "Install it with: npm install -g firebase-tools"
    exit 1
fi

echo "1️⃣  Firebase Login"
echo "   You'll be directed to your browser..."
firebase login

echo ""
echo "2️⃣  Select Firebase Project"
echo "   Make sure you have created a project at: https://console.firebase.google.com"
firebase projects:list

echo ""
read -p "Enter your Firebase project ID: " PROJECT_ID

# Create .env.production file
echo ""
echo "3️⃣  Setting up environment variables"

if [ ! -f "admin_dashboard/.env.production" ]; then
    cp admin_dashboard/.env.production.example admin_dashboard/.env.production
    
    echo ""
    echo "📝 Edit the following file with your Firebase config:"
    echo "   File: admin_dashboard/.env.production"
    echo ""
    echo "   Get these values from Firebase Console:"
    echo "   - Project Settings → General → Firebase SDK snippet"
    echo ""
    read -p "Press Enter when you've updated the .env.production file..."
fi

# Set up Firebase hosting target
echo ""
echo "4️⃣  Setting up Firebase Hosting target..."
firebase target:apply hosting wecare-ai-admin admin_dashboard

echo ""
echo "5️⃣  Initializing Firestore..."
firebase setup:web --project=$PROJECT_ID

echo ""
echo "✅ Setup complete!"
echo ""
echo "Next steps:"
echo "1. Update admin_dashboard/.env.production with your Firebase credentials"
echo "2. Run: ./deploy.sh"
echo "   or: npm run build && firebase deploy"
echo ""
echo "For full deployment guide, see: DEPLOYMENT_GUIDE.md"
