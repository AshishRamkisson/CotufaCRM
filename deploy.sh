#!/bin/bash

echo "🚀 Cotufa CRM - Firebase Hosting Deployment Script"
echo "=================================================="
echo ""

# Check if logged in to Firebase
echo "📋 Step 1: Checking Firebase authentication..."
if ! firebase projects:list &>/dev/null; then
    echo "❌ Not logged in to Firebase"
    echo ""
    echo "Please run: firebase login --no-localhost"
    echo ""
    echo "Steps:"
    echo "1. Run the login command above"
    echo "2. Open the URL in your browser"
    echo "3. Sign in with your Google account"
    echo "4. Copy the authorization code back here"
    echo "5. Run this script again"
    exit 1
fi

echo "✅ Firebase authenticated"
echo ""

# Rebuild Flutter web app
echo "🔨 Step 2: Building Flutter web app..."
if flutter build web --release --dart-define=flutter.inspector.structuredErrors=false --dart-define=debugShowCheckedModeBanner=false; then
    echo "✅ Flutter build successful"
else
    echo "❌ Flutter build failed"
    exit 1
fi
echo ""

# Deploy to Firebase Hosting
echo "🚀 Step 3: Deploying to Firebase Hosting..."
if firebase deploy --only hosting; then
    echo ""
    echo "========================================"
    echo "✅ DEPLOYMENT SUCCESSFUL!"
    echo "========================================"
    echo ""
    echo "Your app is now live at:"
    echo "🌐 https://cotufa-crm.web.app"
    echo "🌐 https://cotufa-crm.firebaseapp.com"
    echo ""
    echo "Share these URLs with your team!"
    echo ""
else
    echo "❌ Deployment failed"
    exit 1
fi
