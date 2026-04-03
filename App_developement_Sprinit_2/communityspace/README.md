# CommunitySpace (Flutter + Firebase)

Real-time shared space occupancy & booking app built with **Flutter** + **Firebase**.

## Setup
1. Install Flutter SDK on your machine.
2. Create the Flutter project structure (if needed) and run:
   - `flutter pub get`
   - `flutterfire configure` (after you connect the Firebase project)
3. Create a Firebase project named: `CommunitySpace`
4. Add Android app:
   - package name: `com.yourcompany.communityspace` (change if you change the appId)
   - download `google-services.json`
   - place it in `android/app/`
5. Enable:
   - Authentication → Email/Password
   - Cloud Firestore
   - Cloud Messaging
   - Firebase Storage
6. Configure FCM:
   - Update push notification settings in Firebase console.
   - Implement server-side FCM message sending (recommended via Cloud Functions) for booking confirmations.

## Notes
- `lib/firebase_options.dart` is a placeholder. Regenerate it using `flutterfire configure`.
- Firestore security rules are not included in this repo yet; add them per `docs/02_LLD.md` / `docs/03_SYSTEM_DESIGN.md`.

