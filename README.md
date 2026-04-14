# 🌱 Grooot — Setup Guide

## Prerequisites
- Flutter SDK installed ✅
- Android Studio / VS Code ready ✅
- Android device or emulator

---

## STEP 1 — Create Firebase Project

1. Go to https://console.firebase.google.com
2. Click **"Add project"** → Name it `grooot-app`
3. Disable Google Analytics (optional) → **Create project**

---

## STEP 2 — Enable Authentication

1. In Firebase Console → **Authentication** → **Get started**
2. Click **Sign-in method** tab
3. Enable **Phone** → Save

---

## STEP 3 — Create Firestore Database

1. Firebase Console → **Firestore Database** → **Create database**
2. Choose **"Start in test mode"** (we'll secure later)
3. Select a region close to India: `asia-south1 (Mumbai)` → Done

---

## STEP 4 — Add Android App to Firebase

1. Firebase Console → Project Settings (⚙️) → **"Add app"** → Android icon
2. Fill in:
   - **Android package name**: `com.grooot.app`
   - **App nickname**: Grooot Android
3. Click **Register app**
4. **Download `google-services.json`**
5. Place it in: `android/app/google-services.json`

---

## STEP 5 — Configure firebase_options.dart

### Option A (Recommended — Auto):
```bash
# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Login to Firebase
firebase login

# Run in your project root
flutterfire configure
```
This auto-generates `lib/firebase_options.dart` ✅

### Option B (Manual):
Open `lib/firebase_options.dart` and fill in values from:
Firebase Console → Project Settings → Your Apps → Android

---

## STEP 6 — Install Dependencies

```bash
flutter pub get
```

---

## STEP 7 — Run the App

```bash
# Check connected devices
flutter devices

# Run on Android
flutter run
```

---

## STEP 8 — Firestore Security Rules

1. Firebase Console → Firestore → **Rules** tab
2. Copy contents of `firestore.rules` file
3. Paste and **Publish**

---

## Project Structure

```
lib/
├── main.dart                  ← App entry point + routes
├── firebase_options.dart      ← Firebase config (auto-generated)
├── utils/
│   └── theme.dart             ← Colors, text styles, button themes
├── models/
│   ├── product_model.dart
│   ├── order_model.dart
│   └── shop_model.dart
├── services/
│   ├── firebase_service.dart  ← All Firebase operations
│   └── app_provider.dart      ← State management (Provider)
└── screens/
    ├── splash_screen.dart
    ├── welcome_screen.dart
    ├── auth_screen.dart        ← Phone OTP login
    ├── onboarding_screen.dart  ← Shop registration (3 steps)
    ├── review_screen.dart      ← Shop under review
    ├── plan_screen.dart        ← ₹299 / ₹599 / ₹999 plans
    ├── main_shell.dart         ← Bottom nav (5 tabs)
    ├── home_screen.dart        ← Dashboard
    ├── products_screen.dart    ← Product grid
    ├── add_product_screen.dart ← Add/edit product
    ├── orders_screen.dart      ← Orders (Pending/Active/All)
    ├── order_detail_screen.dart← Order with status tracker
    ├── billing_screen.dart     ← Offline POS billing
    └── analytics_screen.dart  ← Revenue charts
```

---

## Common Issues

| Error | Fix |
|-------|-----|
| `google-services.json not found` | Place the file in `android/app/` |
| `minSdkVersion` error | Already set to 21 in `android/app/build.gradle` |
| `firebase_options not found` | Run `flutterfire configure` |
| OTP not received | Enable Phone Auth in Firebase Console |
| Firestore permission denied | Set rules to test mode temporarily |

---

## Next Features to Build
- [ ] WhatsApp notification integration (Twilio / Meta API)  
- [ ] Quick Zone delivery map (3km radius)
- [ ] Live shopping feature
- [ ] Auto-marketing tools (poster/reel generator)
- [ ] UPI payment gateway (Razorpay)
- [ ] Multi-language support (Hindi, Telugu, Tamil)
