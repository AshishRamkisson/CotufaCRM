#!/bin/bash

echo "🚀 Cotufa CRM - GitHub Pages Deployment"
echo "========================================"
echo ""

# Check if GitHub is authorized
echo "📋 Step 1: Checking GitHub authorization..."
if ! gh auth status &>/dev/null; then
    echo "⚠️  GitHub not authorized yet"
    echo ""
    echo "Please authorize GitHub first:"
    echo "1. Go to the GitHub tab in your code sandbox"
    echo "2. Click 'Authorize GitHub'"
    echo "3. Sign in and grant permissions"
    echo "4. Come back and run this script again"
    echo ""
    exit 1
fi

echo "✅ GitHub authorized"
echo ""

# Get GitHub username
GITHUB_USER=$(gh api user --jq .login)
echo "📝 GitHub username: $GITHUB_USER"
echo ""

# Build Flutter web app with correct base-href
echo "🔨 Step 2: Building Flutter web app..."
if flutter build web --release --base-href=/cotufa-crm/; then
    echo "✅ Build successful"
else
    echo "❌ Build failed"
    exit 1
fi
echo ""

# Initialize git if needed
if [ ! -d .git ]; then
    echo "📦 Initializing git repository..."
    git init
    git branch -M main
fi

# Add all files
echo "📦 Step 3: Preparing files for commit..."
git add .

# Create .gitignore if it doesn't exist
if [ ! -f .gitignore ]; then
    cat > .gitignore << 'EOF'
# Flutter
.dart_tool/
.flutter-plugins
.flutter-plugins-dependencies
.packages
.pub-cache/
.pub/
build/
android/.gradle/
android/app/build/
ios/Pods/
ios/.symlinks/
.fvm/

# IDE
.idea/
.vscode/
*.swp
*.swo
*~

# Others
*.log
.DS_Store
EOF
    git add .gitignore
fi

# Commit
echo "💾 Step 4: Committing changes..."
git commit -m "Deploy Cotufa CRM to GitHub Pages" || echo "No changes to commit"
echo ""

# Check if remote exists
if ! git remote get-url origin &>/dev/null; then
    echo "🔗 Step 5: Creating GitHub repository..."
    
    # Create repository using gh CLI
    if gh repo create cotufa-crm --public --source=. --remote=origin --push; then
        echo "✅ Repository created and code pushed"
    else
        echo "❌ Failed to create repository"
        exit 1
    fi
else
    echo "🚀 Step 5: Pushing to GitHub..."
    git push -u origin main
fi

echo ""
echo "========================================"
echo "✅ CODE PUSHED TO GITHUB!"
echo "========================================"
echo ""
echo "📝 Next Steps:"
echo ""
echo "1. Go to: https://github.com/$GITHUB_USER/cotufa-crm"
echo "2. Click 'Settings' tab"
echo "3. Click 'Pages' in the left sidebar"
echo "4. Under 'Source', select: 'gh-pages branch'"
echo "5. Click 'Save'"
echo ""
echo "⏳ Wait 2-3 minutes for deployment to complete"
echo ""
echo "🌐 Your app will be live at:"
echo "   https://$GITHUB_USER.github.io/cotufa-crm/"
echo ""
echo "💡 GitHub Actions will automatically deploy future changes"
echo "   Just run: git push"
echo ""
