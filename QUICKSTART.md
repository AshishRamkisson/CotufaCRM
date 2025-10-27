# Cotufa CRM - Quick Start Guide

Get up and running with Cotufa CRM in minutes!

## What You'll Need

- Flutter SDK installed
- A Google account
- 15 minutes to set up Firebase

## Quick Setup (3 Steps)

### Step 1: Install Dependencies

```bash
cd flutter_app
flutter pub get
```

### Step 2: Configure Firebase

**You need to set up Firebase before the app will work.**

Choose one option:

**Option A: Full Setup (Recommended)**
Follow the detailed guide in [FIREBASE_SETUP.md](FIREBASE_SETUP.md)

**Option B: Quick Config**
1. Create a Firebase project at [console.firebase.google.com](https://console.firebase.google.com)
2. Enable Google Authentication
3. Create Firestore Database
4. Register Web & Android apps
5. Update `lib/firebase_options.dart` with your config
6. Place `google-services.json` in `android/app/`

### Step 3: Run the App

```bash
flutter run
```

Choose your target:
- Chrome (for web preview)
- Android device/emulator
- Edge (for web preview)

## First Login

1. Click **"Sign in with Google"**
2. Select your Google account
3. Grant permissions
4. You're in! 🎉

## Create Your First Lead

1. Tap the **"Leads"** tab at the bottom
2. Tap the **"+ New Lead"** button
3. Fill in the details:
   - Company Name: `Acme Corp`
   - Contact Name: `John Doe`
   - Description: `Potential client for CRM solution`
   - Status: `New`
   - Date: Today
4. Tap **"Create Lead"**

## Add an Interaction

1. Tap on your newly created lead
2. Tap **"Add"** in the Interactions section
3. Fill in:
   - Subject: `Initial contact call`
   - Notes: `Discussed their CRM needs and pain points`
   - Follow-up Date: Tomorrow
4. Tap **"Add Interaction"**

## View Your Follow-ups

1. Go back to the **"Follow-ups"** tab
2. See your interaction with a priority badge
3. Tap it to jump to the lead details

## Share a Lead

1. Open any lead you created
2. Tap the **share icon** in the top bar
3. Enter a teammate's email (must be registered in the app)
4. Tap **"Share"**
5. They can now view the lead and add interactions!

## Features at a Glance

### Dashboard (Follow-ups Tab)
- All interactions sorted by follow-up date
- Color-coded priorities:
  - 🔴 Red = Overdue
  - 🟠 Orange = Today
  - 🔵 Blue = Within 3 days
  - 🟢 Green = Future

### Leads Tab
- Filter by status (All, New, Ongoing, Closed Hit, Closed Miss)
- Create, edit, delete your leads
- View shared leads from teammates
- Share leads with team members

### Lead Details
- Complete lead information
- Full interaction history
- Add new interactions
- See who the lead is shared with
- Quick actions (edit, share, delete)

## Tips & Tricks

### Status Management
Update lead status as it progresses:
1. **New** → Fresh lead, no contact yet
2. **Ongoing** → Active discussions
3. **Closed Hit** → Successfully closed! 💰
4. **Closed Miss** → Didn't work out this time

### Team Collaboration
- Share leads by email
- Everyone sees all interactions
- Owner maintains control (edit/delete)
- Great for team handoffs

### Follow-up Best Practices
1. Always add a follow-up date
2. Use clear, descriptive subjects
3. Add detailed notes for context
4. Check your dashboard daily

## Building for Production

### Android APK
```bash
flutter build apk --release
```
Output: `build/app/outputs/flutter-apk/app-release.apk`

### Web Build
```bash
flutter build web --release
```
Output: `build/web/`

## Troubleshooting

### "No Firebase App" Error
→ Complete Firebase setup (see FIREBASE_SETUP.md)

### Google Sign-In Not Working
→ Enable Google provider in Firebase Console

### Can't Create Leads
→ Create Firestore Database in Firebase Console

### Package Name Mismatch
→ Ensure `google-services.json` package_name matches `com.cotufa.crm`

## Next Steps

1. ✅ Complete Firebase setup
2. ✅ Create some test leads
3. ✅ Try sharing with a colleague
4. ✅ Test on mobile device
5. ✅ Customize for your workflow

## Need Help?

- 📖 Read [README.md](README.md) for full documentation
- 🔥 Check [FIREBASE_SETUP.md](FIREBASE_SETUP.md) for Firebase help
- 🐛 Review error messages in console
- 📧 Contact support if stuck

## App Architecture

```
lib/
├── main.dart                    # App entry point
├── firebase_options.dart        # Firebase config
├── models/                      # Data models
│   ├── lead.dart
│   ├── interaction.dart
│   └── lead_share.dart
├── services/                    # Business logic
│   ├── auth_service.dart
│   └── firestore_service.dart
└── screens/                     # UI screens
    ├── auth/
    ├── dashboard/
    ├── leads/
    └── interactions/
```

## Contributing

Found a bug or want to add a feature? Contributions welcome!

## License

MIT License - Use freely for your business needs

---

**Happy CRM-ing! 🚀**
