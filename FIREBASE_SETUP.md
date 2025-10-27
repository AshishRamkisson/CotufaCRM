# Firebase Setup Guide for Cotufa CRM

This guide walks you through setting up Firebase for your Cotufa CRM application.

## Prerequisites

- Google account
- Flutter project running locally
- Basic understanding of Firebase Console

## Step-by-Step Setup

### 1. Create a Firebase Project

1. Visit [Firebase Console](https://console.firebase.google.com/)
2. Click **"Add project"**
3. Enter project name: `Cotufa CRM` (or your preferred name)
4. Click **Continue**
5. (Optional) Enable Google Analytics
6. Click **Create project**
7. Wait for project creation to complete

### 2. Enable Google Authentication

1. In Firebase Console, navigate to **Build** → **Authentication**
2. Click **"Get started"**
3. Go to **Sign-in method** tab
4. Find **Google** in the list of providers
5. Click on **Google**
6. Toggle the **Enable** switch
7. Enter your **support email** (required)
8. Click **Save**

### 3. Create Firestore Database

⚠️ **CRITICAL**: You MUST create a Firestore Database before the app can store data.

1. Navigate to **Build** → **Firestore Database**
2. Click **"Create database"**
3. Choose your location (select closest to your users)
4. Select mode:
   - **Test mode**: For development (data accessible for 30 days)
   - **Production mode**: For production (requires security rules)
5. Click **Enable**

### 4. Set Up Security Rules

After creating the database:

1. Go to **Firestore Database** → **Rules** tab
2. Replace the default rules with:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Helper functions
    function isAuthenticated() {
      return request.auth != null;
    }
    
    function isOwner(resource) {
      return isAuthenticated() && request.auth.uid == resource.data.owner_id;
    }
    
    // Leads collection
    match /leads/{leadId} {
      allow read: if isAuthenticated();
      allow create: if isAuthenticated();
      allow update, delete: if isOwner(resource);
    }
    
    // Interactions collection
    match /interactions/{interactionId} {
      allow read: if isAuthenticated();
      allow create: if isAuthenticated();
      allow update, delete: if isAuthenticated();
    }
    
    // Lead shares collection
    match /lead_shares/{shareId} {
      allow read: if isAuthenticated();
      allow create, delete: if isAuthenticated();
    }
  }
}
```

3. Click **Publish**

### 5. Register Your Flutter App

#### For Web (Required for testing)

1. In Firebase Console, click **⚙️** (Settings) next to **Project Overview**
2. Scroll to **"Your apps"** section
3. Click the **Web** icon (`</>`)
4. Enter app nickname: `Cotufa CRM Web`
5. Click **Register app**
6. Copy the configuration object that appears

#### For Android (Required for mobile)

1. In **"Your apps"** section, click **Android** icon
2. Enter Android package name: `com.cotufa.crm`
3. (Optional) Enter app nickname: `Cotufa CRM`
4. Click **Register app**
5. Download `google-services.json`
6. **IMPORTANT**: Place this file in `android/app/google-services.json`

### 6. Configure Flutter Project

#### Update firebase_options.dart

1. Open `lib/firebase_options.dart`
2. Replace the placeholder values with your actual Firebase configuration:

**For Web** (from step 5 Web registration):
```dart
static const FirebaseOptions web = FirebaseOptions(
  apiKey: 'YOUR_ACTUAL_WEB_API_KEY',           // From Firebase Console
  appId: 'YOUR_ACTUAL_WEB_APP_ID',             // Looks like: 1:123456789:web:abcdef
  messagingSenderId: 'YOUR_ACTUAL_SENDER_ID',  // Looks like: 123456789
  projectId: 'your-project-id',                // Your Firebase project ID
  authDomain: 'your-project-id.firebaseapp.com',
  storageBucket: 'your-project-id.appspot.com',
);
```

**For Android** (extract from `google-services.json`):
```dart
static const FirebaseOptions android = FirebaseOptions(
  apiKey: 'YOUR_ANDROID_API_KEY',              // From google-services.json
  appId: 'YOUR_ANDROID_APP_ID',                // From google-services.json
  messagingSenderId: 'YOUR_SENDER_ID',         // From google-services.json
  projectId: 'your-project-id',
  storageBucket: 'your-project-id.appspot.com',
);
```

### 7. Configure Android Project

1. Ensure `google-services.json` is in `android/app/`
2. Verify package name matches in:
   - `android/app/build.gradle.kts` → `applicationId = "com.cotufa.crm"`
   - `google-services.json` → `"package_name": "com.cotufa.crm"`

### 8. Test Your Setup

1. Run the Flutter app:
   ```bash
   flutter run
   ```

2. Click **"Sign in with Google"**
3. Select your Google account
4. If successful, you should see the dashboard

### 9. Verify Data in Firestore

After creating your first lead:

1. Go to Firebase Console → **Firestore Database**
2. You should see collections:
   - `leads`
   - `interactions` (after adding an interaction)
   - `lead_shares` (after sharing a lead)

## Troubleshooting

### "No Firebase App" Error
- Check that `firebase_options.dart` has correct values
- Verify Firebase.initializeApp() is called in main.dart

### Google Sign-In Not Working
- Ensure Google Sign-In is enabled in Firebase Console
- Check that support email is set
- For Android, verify google-services.json is in correct location

### Firestore Permission Denied
- Verify Firestore Database is created
- Check security rules are published
- Ensure user is authenticated

### Build Errors
- Run `flutter clean`
- Run `flutter pub get`
- Check that all configuration files are in place

## Security Considerations for Production

When deploying to production:

1. **Update Security Rules**: Use stricter rules
2. **Enable App Check**: Protect backend resources
3. **Set up monitoring**: Use Firebase Crashlytics
4. **Review permissions**: Ensure users can only access their data
5. **Enable billing alerts**: Monitor usage

## Additional Resources

- [Firebase Documentation](https://firebase.google.com/docs)
- [FlutterFire Documentation](https://firebase.flutter.dev/)
- [Firestore Security Rules](https://firebase.google.com/docs/firestore/security/get-started)

## Support

If you encounter issues:
1. Check the Firebase Console for error logs
2. Review Flutter console output
3. Verify all configuration steps are complete
4. Check that Firebase services are enabled in your project
