#!/bin/bash

echo "🚀 Deploying WeCare.ai Platform..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

# Check prerequisites
echo "🔍 Checking prerequisites..."

# Check if Firebase CLI is installed
if ! command -v firebase &> /dev/null; then
    print_error "Firebase CLI not found. Please install it first:"
    echo "   npm install -g firebase-tools"
    exit 1
fi

# Check if Node.js is installed
if ! command -v node &> /dev/null; then
    print_error "Node.js not found. Please install it first."
    exit 1
fi

# Check if npm is installed
if ! command -v npm &> /dev/null; then
    print_error "npm not found. Please install Node.js first."
    exit 1
fi

print_status "Prerequisites check passed!"

# Deploy Cloud Functions
echo ""
echo "📦 Deploying Cloud Functions..."
cd admin_dashboard/functions

# Install dependencies
echo "Installing Cloud Functions dependencies..."
npm install

# Build the functions
echo "Building Cloud Functions..."
npm run build

# Deploy functions
echo "Deploying Cloud Functions..."
firebase deploy --only functions

if [ $? -eq 0 ]; then
    print_status "Cloud Functions deployed successfully!"
else
    print_error "Cloud Functions deployment failed!"
    exit 1
fi

# Deploy Admin Dashboard
echo ""
echo "🌐 Deploying Admin Dashboard..."
cd ../..

# Install admin dashboard dependencies
echo "Installing Admin Dashboard dependencies..."
cd admin_dashboard
npm install

# Build the admin dashboard
echo "Building Admin Dashboard..."
npm run build

# Deploy to Firebase Hosting
echo "Deploying Admin Dashboard to Firebase Hosting..."
firebase deploy --only hosting

if [ $? -eq 0 ]; then
    print_status "Admin Dashboard deployed successfully!"
else
    print_error "Admin Dashboard deployment failed!"
    exit 1
fi

# Final deployment summary
echo ""
echo "🎉 Deployment completed successfully!"
echo ""
echo "📋 Deployment Summary:"
echo "   ✅ Cloud Functions deployed"
echo "   ✅ Admin Dashboard deployed"
echo ""
echo "🔗 Access URLs:"
firebase hosting:channel:url live
echo ""
echo "🔧 Next steps:"
echo "   1. Configure your mobile app to connect to this Firebase project"
echo "   2. Set up initial admin users"
echo "   3. Test the application thoroughly"
echo "   4. Monitor logs and performance"
echo ""
echo "📚 For mobile app setup, see: WeCare.ai/DEPLOYMENT.md"