// lib/firebase_options.dart
//
// ─────────────────────────────────────────────────────────
//  HOW TO GENERATE THIS FILE AUTOMATICALLY:
//
//  1. Install FlutterFire CLI:
//       dart pub global activate flutterfire_cli
//
//  2. Login to Firebase:
//       firebase login
//
//  3. Run in your project root:
//       flutterfire configure
//
//  4. Select your Firebase project → select Android → Done!
//     This file will be auto-generated with correct values.
// ─────────────────────────────────────────────────────────
//
//  OR fill in manually from your Firebase Console:
//  Firebase Console → Project Settings → Your Apps → Android app
//  Copy each value below.

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) throw UnsupportedError('Web not configured yet.');
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        throw UnsupportedError('iOS not configured yet.');
      default:
        throw UnsupportedError('Unsupported platform.');
    }
  }

  // ─── REPLACE THESE VALUES WITH YOUR FIREBASE PROJECT VALUES ───
  static const FirebaseOptions android = FirebaseOptions(
    apiKey:            "AIzaSyBlYSQ9vvFlt6-vBZtFZatkttt3Ifqg6r8",           // From Firebase Console
    appId:             "1:337223964682:android:b74523d0e0a86b21c227f3",            // e.g. 1:123456:android:abc123
    messagingSenderId: " 337223964682",         // e.g. 123456789012
    projectId:         "grooot-3a594",        // e.g. grooot-app
    storageBucket:     " grooot-3a594.firebasestorage.app",    // e.g. grooot-app.appspot.com
  );
}
