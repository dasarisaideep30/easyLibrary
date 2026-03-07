# Library Management System Setup Guide

This project is a modern Library Management System built with Flutter and Firebase.

## Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) installed.
- [Firebase account](https://console.firebase.google.com/) and a project created.
- [Firebase CLI](https://firebase.google.com/docs/cli) (optional but recommended for `flutterfire configure`).

## Firebase Setup

1. **Create a Firebase Project**: Go to the Firebase Console and create a new project.
2. **Setup Authentication**: Enable **Email/Password** sign-in method.
3. **Setup Cloud Firestore**:
    - Create a Firestore database.
    - Apply the security rules from `firestore.rules`.
4. **Setup Firebase Storage**: Enable it for uploading book covers.
5. **Connect Flutter App**:
    - Run `flutterfire configure` in the project root OR
    - Add Android/iOS apps manually and download `google-services.json` (Android) / `GoogleService-Info.plist` (iOS).
    - Place `google-services.json` in `android/app/`.
    - Place `GoogleService-Info.plist` in `ios/Runner/`.

## Running the App

1. Ensure dependencies are fetched:
   ```bash
   flutter pub get
   ```
2. Generate JSON serialization code:
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```
3. Run the app:
   ```bash
   flutter run
   ```

## Initial Admin Setup
To create an admin user:
1. Register a new user in the app.
2. Go to Firestore Console, find the user document in the `users` collection.
3. Change the `role` field from `"user"` to `"admin"`.

## Project Structure
- `lib/core`: Theme, constants, and global utilities.
- `lib/data`: Models and Firebase repository implementations.
- `lib/domain`: Repository interfaces and Riverpod providers.
- `lib/presentation`: Screens and UI logic.
