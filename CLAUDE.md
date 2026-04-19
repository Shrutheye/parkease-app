# Project: ParkEase — Real-Time Parking Spot Rental App
Flutter mobile app targeting Android. Built for India market.

# Commands
- Run: `flutter run`
- Test: `flutter test`
- Build: `flutter build apk --release`
- Lint: `flutter analyze`
- Generate: `dart run build_runner build --delete-conflicting-outputs`
- Functions deploy: `cd functions && npm run build && firebase deploy --only functions`

# Architecture
- Clean Architecture with feature-first folder structure
- State management: Provider (ChangeNotifier pattern)
- Navigation: GoRouter with role-based shell routes
- Backend: Firebase (Firestore, Auth, Cloud Functions, Storage, FCM)
- Payments: Razorpay (server-side order creation via Cloud Functions)

# Code Style
- Use const constructors everywhere possible
- Use log from dart:developer, not print
- Prefer small, composable widgets — extract widgets over 50 lines
- No hardcoded colors/sizes — use theme and AppSizes constants
- All Firestore collection names in firebase_constants.dart
- Amount always in paise (integer) for Razorpay, display in ₹

# Boundaries
- ✅ ALWAYS: Run `flutter analyze` before committing
- ✅ ALWAYS: Validate user input both client-side and in security rules
- 🚫 NEVER: Put Razorpay key_secret in client code — only in Cloud Functions
- 🚫 NEVER: Edit firebase_options.dart manually
- 🚫 NEVER: Write to payments collection from client — only Cloud Functions

See @docs/PRD.md for product requirements.
See @docs/architecture.md for system design and Firestore schemas.
See @docs/plan.md for implementation phases.
