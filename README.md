# Cotufa CRM

A professional mobile CRM application for managing leads and interactions, built with Flutter and Firebase.

## Features

### Lead Management
- **Create and manage leads** with comprehensive information:
  - Company Name
  - Contact Name
  - Lead Description
  - Status (New, Ongoing, Closed Hit, Closed Miss)
  - Date tracking
- **Filter leads** by status for quick access
- **Edit and delete** leads with full ownership control
- **Share leads** with team members via email

### Interaction Tracking
- **Add interactions** to any lead with:
  - Subject line
  - Detailed notes
  - Follow-up date
- **Dashboard view** showing all interactions sorted by follow-up date
- **Priority indicators** showing overdue, today, and upcoming follow-ups
- **Quick navigation** from interaction to lead details

### Collaboration Features
- **Lead sharing** - Share leads with team members by email
- **Shared visibility** - See who shared a lead with you
- **Interaction history** - View all interactions from all team members
- **Permission control** - Only lead owners can edit/delete/share

### Authentication
- **Google Sign-In** for secure, easy authentication
- **User profile** management
- **Session persistence** across app launches

## Technology Stack

- **Flutter 3.35.4** - Cross-platform mobile framework
- **Firebase Authentication** - Google Sign-In
- **Cloud Firestore** - Real-time database
- **Material Design 3** - Modern, professional UI
- **Provider** - State management

## Firebase Setup

### Prerequisites
1. A Google account
2. Access to [Firebase Console](https://console.firebase.google.com/)

### Step 1: Create Firebase Project
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add Project"
3. Enter project name: "Cotufa CRM"
4. Follow the setup wizard

### Step 2: Enable Authentication
1. In Firebase Console, go to **Build** → **Authentication**
2. Click "Get Started"
3. Enable **Google** sign-in provider
4. Add your support email

### Step 3: Create Firestore Database
1. Go to **Build** → **Firestore Database**
2. Click "Create Database"
3. Select **Test mode** for development (or Production mode with rules)
4. Choose your database location

### Step 4: Configure Android App
1. In Firebase Console, click "Add App" → Android
2. Enter package name: `com.cotufa.crm`
3. Download `google-services.json`
4. Place it in `android/app/google-services.json`

### Step 5: Configure Web App (Optional)
1. In Firebase Console, click "Add App" → Web
2. Register your app with a nickname
3. Copy the Firebase configuration
4. Create `lib/firebase_options.dart`:

```dart
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError('DefaultFirebaseOptions are not supported for this platform.');
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'YOUR_WEB_API_KEY',
    appId: 'YOUR_WEB_APP_ID',
    messagingSenderId: 'YOUR_SENDER_ID',
    projectId: 'YOUR_PROJECT_ID',
    authDomain: 'YOUR_PROJECT_ID.firebaseapp.com',
    storageBucket: 'YOUR_PROJECT_ID.appspot.com',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'YOUR_ANDROID_API_KEY',
    appId: 'YOUR_ANDROID_APP_ID',
    messagingSenderId: 'YOUR_SENDER_ID',
    projectId: 'YOUR_PROJECT_ID',
    storageBucket: 'YOUR_PROJECT_ID.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'YOUR_IOS_API_KEY',
    appId: 'YOUR_IOS_APP_ID',
    messagingSenderId: 'YOUR_SENDER_ID',
    projectId: 'YOUR_PROJECT_ID',
    storageBucket: 'YOUR_PROJECT_ID.appspot.com',
    iosBundleId: 'com.cotufa.crm',
  );
}
```

### Step 6: Update main.dart
Replace the Firebase initialization in `lib/main.dart`:

```dart
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  runApp(const CotufaCrmApp());
}
```

### Step 7: Configure Firestore Security Rules

In Firebase Console, go to Firestore Database → Rules and add:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Helper function to check if user is authenticated
    function isAuthenticated() {
      return request.auth != null;
    }
    
    // Helper function to check if user is the owner
    function isOwner(resource) {
      return isAuthenticated() && request.auth.uid == resource.data.owner_id;
    }
    
    // Helper function to check if lead is shared with user
    function isSharedWithUser(leadId) {
      return exists(/databases/$(database)/documents/lead_shares/$(leadId + '_' + request.auth.token.email));
    }
    
    // Leads collection
    match /leads/{leadId} {
      allow read: if isAuthenticated() && (isOwner(resource) || isSharedWithUser(leadId));
      allow create: if isAuthenticated();
      allow update, delete: if isOwner(resource);
    }
    
    // Interactions collection
    match /interactions/{interactionId} {
      allow read: if isAuthenticated();
      allow create: if isAuthenticated();
      allow update, delete: if isAuthenticated() && request.auth.uid == resource.data.created_by;
    }
    
    // Lead shares collection
    match /lead_shares/{shareId} {
      allow read: if isAuthenticated();
      allow create: if isAuthenticated();
      allow delete: if isAuthenticated();
    }
  }
}
```

## Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd flutter_app
```

2. Install dependencies:
```bash
flutter pub get
```

3. Configure Firebase (see above)

4. Run the app:
```bash
flutter run
```

## Database Schema

### Collections

#### `leads`
- `company_name` (String) - Company name
- `contact_name` (String) - Contact person name
- `lead_description` (String) - Description of the lead
- `status` (String) - Lead status (New, Ongoing, Closed Hit, Closed Miss)
- `date` (Timestamp) - Lead date
- `owner_id` (String) - User ID of the lead owner
- `owner_email` (String) - Email of the lead owner
- `created_at` (Timestamp) - Creation timestamp
- `updated_at` (Timestamp) - Last update timestamp

#### `interactions`
- `lead_id` (String) - Reference to lead document
- `subject` (String) - Short subject line
- `notes` (String) - Detailed notes
- `follow_up_date` (Timestamp) - Date for follow-up
- `created_by` (String) - User ID who created the interaction
- `created_by_email` (String) - Email of creator
- `created_at` (Timestamp) - Creation timestamp

#### `lead_shares`
- `lead_id` (String) - Reference to lead document
- `shared_by_user_id` (String) - User ID who shared
- `shared_by_email` (String) - Email of sharer
- `shared_with_email` (String) - Email of recipient
- `shared_with_user_id` (String, nullable) - User ID of recipient
- `shared_at` (Timestamp) - Share timestamp

## Usage Guide

### Creating a Lead
1. Tap the "+" button on the Leads tab
2. Fill in company name, contact name, description
3. Select status and date
4. Tap "Create Lead"

### Adding an Interaction
1. Open a lead from the Leads tab
2. Tap "Add" in the Interactions section
3. Enter subject, notes, and follow-up date
4. Tap "Add Interaction"

### Sharing a Lead
1. Open a lead you own
2. Tap the share icon in the app bar
3. Enter the recipient's email address
4. Tap "Share"

### Dashboard Follow-ups
- The dashboard shows all your interactions sorted by follow-up date
- Color-coded badges indicate priority:
  - **Red** - Overdue
  - **Orange** - Due today
  - **Blue** - Within 3 days
  - **Green** - Future
- Tap any interaction to view the full lead details

## Building for Production

### Android APK
```bash
flutter build apk --release
```

The APK will be available at: `build/app/outputs/flutter-apk/app-release.apk`

### Web
```bash
flutter build web --release
```

The web build will be available in: `build/web/`

## Support

For issues or questions, please open an issue in the repository.

## License

MIT License - Feel free to use this project for your own purposes.
