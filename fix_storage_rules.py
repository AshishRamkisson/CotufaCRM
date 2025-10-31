#!/usr/bin/env python3
"""
Fix Firebase Storage security rules to allow authenticated users to upload files.
"""

import firebase_admin
from firebase_admin import credentials, storage
import sys

try:
    # Initialize Firebase Admin SDK
    cred = credentials.Certificate('/opt/flutter/firebase-admin-sdk.json')
    
    # Check if app is already initialized
    try:
        firebase_admin.get_app()
        print("✅ Firebase app already initialized")
    except ValueError:
        firebase_admin.initialize_app(cred, {
            'storageBucket': 'cotufa-crm.firebasestorage.app'
        })
        print("✅ Firebase Admin SDK initialized")
    
    # Get storage bucket
    bucket = storage.bucket()
    print(f"✅ Connected to storage bucket: {bucket.name}")
    
    print("\n" + "="*60)
    print("📝 FIREBASE STORAGE SECURITY RULES")
    print("="*60)
    print("\nYou need to manually update Firebase Storage rules:")
    print("\n1. Go to Firebase Console: https://console.firebase.google.com/")
    print("2. Select your project: cotufa-crm")
    print("3. Navigate to: Storage → Rules")
    print("4. Replace the rules with the following:\n")
    
    rules = """rules_version = '2';

service firebase.storage {
  match /b/{bucket}/o {
    // Allow authenticated users to upload and read their own files
    match /attachments/{userId}/{leadId}/{interactionId}/{fileName} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Allow authenticated users to upload and read voice notes (for backward compatibility)
    match /voice_notes/{userId}/{leadId}/{interactionId}/{fileName} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Default: deny all other access
    match /{allPaths=**} {
      allow read, write: if false;
    }
  }
}"""
    
    print(rules)
    print("\n" + "="*60)
    print("5. Click 'Publish' to save the rules")
    print("="*60)
    
    print("\n✅ Instructions provided successfully!")
    print("⚠️  Note: You must apply these rules manually in Firebase Console")
    
except FileNotFoundError:
    print("❌ Error: Firebase Admin SDK key file not found at /opt/flutter/firebase-admin-sdk.json")
    print("Please ensure the Firebase configuration is available.")
    sys.exit(1)
except Exception as e:
    print(f"❌ Error: {e}")
    sys.exit(1)
