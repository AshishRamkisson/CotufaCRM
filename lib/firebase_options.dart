// Firebase configuration file
// This is a template - replace with your actual Firebase project configuration
// See README.md for instructions on how to get these values from Firebase Console

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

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
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  // Web configuration - Using same config as Android for web preview
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyD1pM2YyN1iykpztB-3ot-FcHmtWiLmBx8',
    appId: '1:1049876753961:web:cotufa-crm-web',
    messagingSenderId: '1049876753961',
    projectId: 'cotufa-crm',
    authDomain: 'cotufa-crm.firebaseapp.com',
    storageBucket: 'cotufa-crm.firebasestorage.app',
  );

  // Android configuration - Get from google-services.json
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyD1pM2YyN1iykpztB-3ot-FcHmtWiLmBx8',
    appId: '1:1049876753961:android:5c2f3886ea12d788923638',
    messagingSenderId: '1049876753961',
    projectId: 'cotufa-crm',
    storageBucket: 'cotufa-crm.firebasestorage.app',
  );

  // iOS configuration - Get from Firebase Console > Project Settings > iOS App
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'YOUR_IOS_API_KEY',
    appId: 'YOUR_IOS_APP_ID',
    messagingSenderId: 'YOUR_SENDER_ID',
    projectId: 'YOUR_PROJECT_ID',
    storageBucket: 'YOUR_PROJECT_ID.appspot.com',
    iosBundleId: 'com.cotufa.crm',
  );
}
