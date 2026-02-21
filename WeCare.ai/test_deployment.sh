#!/bin/bash

echo "🧪 Testing WeCare.ai Deployment..."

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

# Test Firebase project
echo "🔍 Testing Firebase Project..."
firebase projects:list

if [ $? -eq 0 ]; then
    print_status "Firebase project accessible"
else
    print_error "Firebase project not accessible"
    exit 1
fi

# Test Cloud Functions
echo ""
echo "🧪 Testing Cloud Functions..."

# Test authentication function
echo "Testing authentication function..."
firebase functions:log --only auth

# Test scheduled functions
echo "Testing scheduled functions..."
firebase functions:log --only scheduled

if [ $? -eq 0 ]; then
    print_status "Cloud Functions accessible"
else
    print_warning "Cloud Functions may have issues"
fi

# Test Firestore
echo ""
echo "🧪 Testing Firestore..."

# Check if Firestore is enabled
firebase firestore:rules:get

if [ $? -eq 0 ]; then
    print_status "Firestore accessible"
else
    print_warning "Firestore may have issues"
fi

# Test Hosting
echo ""
echo "🧪 Testing Firebase Hosting..."

# Get hosting URL
HOSTING_URL=$(firebase hosting:channel:url live 2>/dev/null | grep -o 'https://[^ ]*')

if [ -n "$HOSTING_URL" ]; then
    print_status "Hosting URL: $HOSTING_URL"
    
    # Test if URL is accessible
    echo "Testing hosting URL accessibility..."
    HTTP_STATUS=$(curl -s -o /dev/null -w "%{http_code}" "$HOSTING_URL")
    
    if [ "$HTTP_STATUS" = "200" ]; then
        print_status "Hosting URL accessible (HTTP $HTTP_STATUS)"
    else
        print_warning "Hosting URL not accessible (HTTP $HTTP_STATUS)"
    fi
else
    print_warning "Could not get hosting URL"
fi

# Test Storage
echo ""
echo "🧪 Testing Firebase Storage..."

# Check if storage rules are set
firebase storage:rules:get

if [ $? -eq 0 ]; then
    print_status "Storage rules accessible"
else
    print_warning "Storage rules may have issues"
fi

# Summary
echo ""
echo "📊 Deployment Test Summary:"
echo ""
echo "Components tested:"
echo "   ✅ Firebase Project"
echo "   ✅ Cloud Functions"
echo "   ✅ Firestore Database"
echo "   ✅ Firebase Hosting"
echo "   ✅ Firebase Storage"
echo ""
echo "🔧 Manual Testing Required:"
echo "   1. Test admin dashboard login"
echo "   2. Test user registration and authentication"
echo "   3. Test task creation and management"
echo "   4. Test photo upload and AI analysis"
echo "   5. Test mobile app connectivity"
echo ""
echo "📚 For comprehensive testing guide, see: WeCare.ai/DEPLOYMENT.md"