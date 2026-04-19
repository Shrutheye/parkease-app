# Building a parking app with Claude Code: the complete blueprint

**Claude Code can build a full-stack Flutter parking rental app if you feed it a properly structured specification document and break the work into sequential phases.** The key insight from practitioners: Claude Code succeeds ~33% of the time with unguided prompts but dramatically more with a Research → Plan → Implement workflow, a `CLAUDE.md` project file under 200 lines, and one feature per conversation session. This report provides every schema, code pattern, package name, and phased project plan a complete beginner needs to hand Claude Code a working specification for a real-time parking spot rental app targeting India with Flutter, Firebase, Google Maps, and Razorpay.

---

## How Claude Code works and what it needs from you

Claude Code is Anthropic's **agentic CLI coding tool** — not a line-by-line autocompleter. It reads your entire codebase, plans changes across multiple files, executes edits, runs tests, and iterates. It operates in a terminal, VS Code, JetBrains, or the desktop app with a **200K-token context window** (expandable to 1M on higher plans).

The tool reads a special **`CLAUDE.md` file** at your project root at the start of every session. This file provides persistent context — your architecture decisions, build commands, code style rules, and pointers to detailed specs. Keep it under 200 lines. For everything else, create separate markdown files (`PRD.md`, `plan.md`, `architecture.md`) that Claude reads on demand via `@file` references.

The proven three-phase workflow from heavy Claude Code users is:

- **Research phase**: Ask Claude to read your codebase deeply and write `research.md`. Use emphasis words like "deeply" and "in great detail" — without them, Claude skims.
- **Planning phase**: Have Claude produce `plan.md` with a detailed implementation plan. Review it, add inline annotations, and send Claude back to revise. Repeat 1–6 times. Always include the instruction "don't implement yet."
- **Implementation phase**: A single command — "Implement it all. Mark completed tasks in the plan document. Do not stop until all tasks are done."

**Each phase should run in a fresh conversation.** Context pollution from mixing planning, coding, and debugging degrades output quality. The rule of thumb: if a session will exceed 30–40 exchanges, it's doing too much. Start each session by telling Claude to read `@CLAUDE.md` and `@docs/plan.md`.

For UI work, paste screenshots or mockups directly into Claude Code prompts. It handles images natively. For Flutter specifically, specify constraints upfront: "Dark mode only. Use const constructors. Prefer small, composable widgets. Use `log` from `dart:developer` instead of `print`. Provider for state management. GoRouter for navigation."

---

## The CLAUDE.md file and specification document structure

### CLAUDE.md (place at project root, under 200 lines)

```markdown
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
```

### Specification document structure

Your `docs/PRD.md` should contain these sections — Claude Code generates dramatically better code when given concrete Dart class definitions, exact Firestore schemas, and specific widget compositions rather than abstract descriptions:

1. **Project overview** — purpose, target users, platforms, success criteria
2. **Tech stack** — every package with version numbers (provided below)
3. **System architecture** — folder structure, architecture pattern, layer separation
4. **Data models** — complete Dart classes with types for every entity
5. **Database schema** — every Firestore collection with field names, types, and example documents
6. **API specifications** — Cloud Function signatures with request/response shapes
7. **Screen-by-screen UI specs** — each screen with its widgets, state, and navigation path
8. **User flows** — step-by-step journeys for core actions (sign up, book a spot, list a spot, pay)
9. **Navigation map** — GoRouter configuration with all paths
10. **Testing strategy** — what to test at each layer
11. **Implementation phases** — ordered sprints with acceptance criteria

---

## Complete Flutter project structure for a multi-role parking app

The **feature-first clean architecture** pattern is the 2025–2026 standard endorsed by the Flutter team and adopted by professional agencies. Features are functional areas (not screens), each encapsulating presentation, domain, and data layers.

```
lib/
├── main.dart
├── app.dart
├── firebase_options.dart              # Auto-generated by FlutterFire CLI
│
├── app/
│   ├── router/
│   │   ├── app_router.dart            # GoRouter config with role-based shells
│   │   ├── route_names.dart
│   │   └── guards/auth_guard.dart
│   └── providers/                     # Global providers
│
├── core/
│   ├── constants/
│   │   ├── app_colors.dart
│   │   ├── app_sizes.dart
│   │   ├── app_strings.dart
│   │   ├── firebase_constants.dart    # Collection names, storage paths
│   │   └── api_constants.dart
│   ├── enums/
│   │   ├── user_role.dart             # enum UserRole { owner, driver }
│   │   ├── booking_status.dart        # pending, confirmed, active, completed, cancelled
│   │   └── spot_status.dart           # available, occupied, maintenance
│   ├── theme/
│   │   ├── app_theme.dart             # Material 3 theme
│   │   └── text_styles.dart
│   ├── utils/
│   │   ├── validators.dart
│   │   ├── date_formatter.dart
│   │   ├── currency_formatter.dart    # ₹ formatting
│   │   └── location_helper.dart
│   └── errors/
│       ├── exceptions.dart
│       └── failures.dart
│
├── shared/
│   ├── widgets/
│   │   ├── custom_button.dart
│   │   ├── loading_indicator.dart
│   │   ├── error_display.dart
│   │   └── role_based_wrapper.dart
│   ├── services/
│   │   ├── location_service.dart
│   │   ├── notification_service.dart
│   │   └── storage_service.dart
│   └── models/
│       └── user_model.dart
│
├── features/
│   ├── auth/
│   │   ├── data/
│   │   │   ├── models/auth_user_model.dart
│   │   │   ├── data_sources/auth_remote_data_source.dart
│   │   │   └── repositories/auth_repository_impl.dart
│   │   ├── domain/
│   │   │   ├── entities/user_entity.dart
│   │   │   ├── repositories/auth_repository.dart
│   │   │   └── use_cases/
│   │   └── presentation/
│   │       ├── providers/auth_provider.dart
│   │       ├── pages/
│   │       │   ├── login_page.dart
│   │       │   ├── register_page.dart
│   │       │   └── role_selection_page.dart
│   │       └── widgets/
│   │
│   ├── owner/
│   │   ├── dashboard/
│   │   ├── spot_management/           # Add/edit/delete parking spots
│   │   └── earnings/
│   │
│   ├── driver/
│   │   ├── dashboard/
│   │   ├── spot_search/               # Map view, nearby spots
│   │   └── my_bookings/
│   │
│   ├── booking/                       # Shared between roles
│   │   ├── data/models/booking_model.dart
│   │   ├── domain/
│   │   └── presentation/
│   │
│   ├── payment/
│   ├── profile/
│   └── notifications/
│
└── l10n/                              # Localization (optional)
```

### State management: Provider for beginners

**Provider** (`provider: ^6.1.2`) is the recommended starting point. It's officially endorsed by Flutter, has the most tutorials, and the lowest learning curve. Riverpod is a better long-term choice but adds complexity a beginner doesn't need yet. BLoC requires significant boilerplate with event/state classes.

The pattern: each feature gets a `ChangeNotifier` provider that holds state and exposes methods. Register providers at the app root with `MultiProvider`, then access with `context.watch<T>()` (rebuilds on change) or `context.read<T>()` (one-time access).

### Navigation: GoRouter with role-based routing

**GoRouter** (`go_router: ^17.1.0`) is Flutter's officially endorsed router. The critical pattern for this app is using `ShellRoute` to create separate bottom navigation bars for owners and drivers, with a global `redirect` function that checks auth state and user role:

```dart
redirect: (context, state) {
  final isLoggedIn = authProvider.isAuthenticated;
  final isAuthRoute = state.matchedLocation.startsWith('/auth');
  if (!isLoggedIn && !isAuthRoute) return '/auth/login';
  if (isLoggedIn && isAuthRoute) {
    return authProvider.isOwner ? '/owner/dashboard' : '/driver/dashboard';
  }
  return null;
},
```

Owner routes live under `/owner/*` with an `OwnerShell` (bottom nav: Dashboard, My Spots, Earnings, Profile). Driver routes live under `/driver/*` with a `DriverShell` (bottom nav: Dashboard, Search, My Bookings, Profile). Shared routes like `/spot/:spotId` and `/booking/:bookingId` sit outside both shells.

---

## Complete Firestore data model with exact schemas

### Collection: `users/{userId}`

```
{
  uid: string,                      // Firebase Auth UID (= document ID)
  email: string,
  displayName: string,
  phoneNumber: string,              // Indian format: "+91XXXXXXXXXX"
  photoURL: string,                 // Firebase Storage URL
  role: string,                     // "driver" | "owner" | "both"
  isVerified: bool,
  bankAccount: {                    // For owners (payouts)
    accountNumber: string,
    ifscCode: string,
    bankName: string
  },
  fcmToken: string,                 // Push notification token
  createdAt: timestamp,
  updatedAt: timestamp,
  rating: number,                   // Denormalized average
  totalRatings: number
}
```

Subcollection: `users/{userId}/vehicles/{vehicleId}` — stores `plateNumber`, `vehicleType` ("car" | "bike" | "suv"), `make`, `model`, `color`.

Subcollection: `users/{userId}/notifications/{notifId}` — stores `title`, `body`, `type`, `data` (map), `isRead` (bool), `createdAt`.

### Collection: `parking_spots/{spotId}`

```
{
  spotId: string,
  ownerId: string,                   // Links to users collection
  title: string,                     // "Covered Parking near MG Road Metro"
  description: string,
  images: array<string>,             // Firebase Storage URLs
  spotType: string,                  // "covered" | "uncovered" | "garage" | "ev_charging"
  vehicleTypes: array<string>,       // ["car", "bike", "suv"]

  location: {
    geopoint: GeoPoint(lat, lng),    // Firestore native GeoPoint
    geohash: string,                 // "tdr1y2k3m" (precision 9, ~4.77m²)
    latitude: number,                // Separate for future multi-field queries
    longitude: number
  },
  address: {
    street: string,
    city: string,
    state: string,
    pincode: string,
    landmark: string
  },

  pricing: {
    hourlyRate: number,              // In ₹ (e.g., 50 for ₹50/hr)
    dailyRate: number,
    monthlyRate: number,
    currency: "INR"
  },

  isActive: bool,                    // Owner toggle
  status: string,                    // "available" | "occupied" | "maintenance"

  availabilitySchedule: {
    monday: { open: "08:00", close: "22:00" },
    tuesday: { open: "08:00", close: "22:00" },
    // ... all 7 days
  },

  amenities: array<string>,         // ["cctv", "covered", "24x7", "ev_charging", "security_guard"]
  totalBookings: number,             // Denormalized
  averageRating: number,
  totalReviews: number,
  createdAt: timestamp,
  updatedAt: timestamp
}
```

### Collection: `bookings/{bookingId}`

```
{
  bookingId: string,
  spotId: string,
  driverId: string,
  ownerId: string,                   // Denormalized for owner queries

  startTime: timestamp,
  endTime: timestamp,
  duration: number,                  // Minutes
  bookingType: string,               // "hourly" | "daily" | "monthly"

  vehicleInfo: {
    vehicleId: string,
    plateNumber: string,
    vehicleType: string
  },

  totalAmount: number,               // ₹ (not paise — paise only for Razorpay API)
  platformFee: number,
  ownerPayout: number,
  gstAmount: number,

  status: string,                    // "pending" → "confirmed" → "active" → "completed"
  statusHistory: [
    { status: string, timestamp: timestamp, updatedBy: string }
  ],

  cancelledBy: string,               // "driver" | "owner" | "system"
  cancellationReason: string,
  refundAmount: number,

  paymentId: string,                 // Razorpay payment ID
  paymentStatus: string,             // "pending" | "paid" | "refunded"
  razorpayOrderId: string,

  checkInOtp: string,
  checkOutOtp: string,
  checkedInAt: timestamp,
  checkedOutAt: timestamp,

  createdAt: timestamp,
  updatedAt: timestamp
}
```

**Booking status transitions** (enforced via Cloud Functions for atomicity): `pending` → `confirmed` (after payment) → `active` (check-in or start time reached) → `completed` (check-out or end time reached). Cancellation: `pending`/`confirmed` → `cancelled`.

### Collection: `payments/{paymentId}`

```
{
  paymentId: string,
  bookingId: string,
  driverId: string,
  ownerId: string,
  amount: number,                    // Paise for Razorpay
  displayAmount: number,             // ₹ for UI
  platformFee: number,
  ownerPayout: number,
  gstAmount: number,
  paymentMethod: string,             // "upi" | "card" | "wallet" | "netbanking"
  razorpayOrderId: string,
  razorpayPaymentId: string,
  razorpaySignature: string,
  status: string,                    // "initiated" | "success" | "failed" | "refunded"
  webhookVerified: bool,
  createdAt: timestamp,
  updatedAt: timestamp
}
```

This collection is **write-protected from clients** — only Cloud Functions (using Admin SDK, which bypasses security rules) can create or update payment records.

### Collection: `reviews/{reviewId}`

```
{
  reviewId: string,
  spotId: string,
  bookingId: string,
  reviewerId: string,
  ownerId: string,
  rating: number,                    // 1–5
  comment: string,
  createdAt: timestamp,
  updatedAt: timestamp
}
```

---

## Geohash proximity search with geoflutterfire_plus

The recommended package is **`geoflutterfire_plus`** (`^0.0.34`), an actively maintained library that stores a geohash string alongside a native Firestore `GeoPoint` in each document. When querying "parking spots near me," the library computes 9 geohash cell bounds around the center point, issues parallel Firestore range queries on the `location.geohash` field, and filters false positives client-side using actual distance calculation.

**Storing a spot's location:**
```dart
final geoFirePoint = GeoFirePoint(GeoPoint(28.6139, 77.2090));
// geoFirePoint.data returns: {geohash: "ttndg28n5", geopoint: GeoPoint(...)}
await firestore.collection('parking_spots').add({
  'location': geoFirePoint.data,
  'title': 'Covered Parking near Metro',
  ...
});
```

**Querying nearby available spots (real-time stream):**
```dart
final center = GeoFirePoint(GeoPoint(userLat, userLng));
final collectionRef = firestore.collection('parking_spots')
    .where('isActive', isEqualTo: true);

final stream = GeoCollectionReference<Map<String, dynamic>>(collectionRef)
    .subscribeWithin(
      center: center,
      radiusInKm: 5.0,
      field: 'location',
      geopointFrom: (data) =>
        (data['location'] as Map<String, dynamic>)['geopoint'] as GeoPoint,
      strictMode: true,
    );
```

**Critical caveats**: `limit()` and `orderBy()` cannot be combined with geo queries — sort and filter client-side. The library creates **9 simultaneous Firestore listeners** per query, which factors into Firestore billing. Cache `BitmapDescriptor` objects for custom markers to avoid expensive re-renders.

---

## Google Maps integration with real-time markers

The **`google_maps_flutter`** package (`^2.15.0`) renders the map. Mobile map loads are **free with unlimited usage** — Google changed pricing in March 2025 so native SDK loads have no cap. API calls like Places and Geocoding have **10,000 free calls/month per SKU**, more than sufficient for development and moderate usage.

**Custom markers showing price and availability** use the `widget_to_marker` package to convert any Flutter widget into a `BitmapDescriptor`:

```dart
class PriceMarker extends StatelessWidget {
  final int price;
  final bool isAvailable;
  // Renders a colored pill: green for available, red for occupied
  // Shows "₹50/hr" text in white
}

final icon = await PriceMarker(price: 50, isAvailable: true)
    .toBitmapDescriptor(logicalSize: Size(100, 50), imageSize: Size(200, 100));
```

**Real-time marker updates** combine the geoflutterfire_plus stream with Google Maps: wrap the `GoogleMap` widget in a `StreamBuilder` listening to the nearby-spots stream, rebuild the marker set on each snapshot, and use `onCameraIdle` to re-center the geo query when the user pans the map. Debounce camera moves to avoid excessive queries.

For **user location**, the `geolocator` package (`^14.0.2`) handles GPS access, permission requests, and continuous tracking. The `geocoding` package converts coordinates to addresses using the device's built-in geocoder — **no API key needed**.

---

## Razorpay payment flow for India

**Razorpay** (`razorpay_flutter: ^1.4.1`) is the payment gateway. The critical architectural rule: **never put the Razorpay `key_secret` in client code**. The client only holds the `key_id`. All order creation and payment verification happens server-side via Firebase Cloud Functions.

The payment flow has five steps:

**1.** Client calls a Cloud Function `createRazorpayOrder` with the amount in paise (₹50 = 5000 paise), booking ID, and description. **2.** The Cloud Function uses the Razorpay Node.js SDK to create an order and stores the reference in Firestore. **3.** Client receives the `order_id` and opens the Razorpay checkout UI. **4.** On success, the Razorpay SDK returns `paymentId`, `orderId`, and `signature` to the client. **5.** Client calls `verifyPayment` Cloud Function, which validates the HMAC-SHA256 signature (`orderId + "|" + paymentId` signed with `key_secret`). If valid, the function updates booking status to "confirmed" and writes the payment record.

A parallel safety net: Razorpay sends a **webhook** to an HTTP Cloud Function (`razorpayWebhook`) for events like `payment.captured` and `payment.failed`. The webhook verifies the `x-razorpay-signature` header and updates Firestore — this catches cases where the client disconnects after payment.

**India-specific details**: Test mode works immediately with no KYC — use card `4111 1111 1111 1111` or UPI ID `success@razorpay`. Live mode requires KYC (**1–4 business days**), PAN, Aadhaar, and bank account details. UPI payments have **zero MDR** for standard bank-to-bank P2M. Razorpay's platform fee is **2% + 18% GST** per successful transaction. Parking services attract **18% GST** (SAC code 9972) — calculate and display this separately in the fare breakdown.

---

## Firebase Cloud Functions needed for this app

Build these in TypeScript under a `functions/` directory. Use **2nd-gen functions** with `defineSecret` for secrets management. Store Razorpay keys in Google Cloud Secret Manager via `firebase functions:secrets:set`.

| Function | Type | Purpose |
|---|---|---|
| `createRazorpayOrder` | `onCall` | Creates Razorpay order, stores in Firestore, returns order_id |
| `verifyPayment` | `onCall` | Validates HMAC signature, updates booking to "confirmed" |
| `razorpayWebhook` | `onRequest` (HTTP) | Receives Razorpay server-to-server webhooks, updates payment status |
| `onBookingCreated` | `onDocumentCreated` trigger | Sends FCM notification to spot owner about new booking |
| `expireBookings` | `onSchedule("every 5 minutes")` | Finds active bookings past `endTime`, marks as "completed," notifies users |
| `calculateFare` | `onCall` | Server-side fare calculation: `hourlyRate × hours + 18% GST`, returns breakdown in paise |

Deploy with `firebase deploy --only functions`. For local development, use `firebase emulators:start` with a `.secret.local` file containing test Razorpay keys.

---

## Push notification architecture with FCM

**Firebase Cloud Messaging** (`firebase_messaging: ^16.1.2`) handles push notifications. Pair it with **`flutter_local_notifications`** for displaying notifications when the app is in the foreground (FCM only auto-displays in background/terminated states).

The setup requires: saving each user's FCM token to their Firestore `users` document on login and on token refresh; creating Android notification channels ("Parking Notifications" and "Payment Notifications"); registering a top-level `@pragma('vm:entry-point')` background handler function; and handling three notification states (foreground via `FirebaseMessaging.onMessage`, background tap via `onMessageOpenedApp`, and cold-start tap via `getInitialMessage`).

**Token-based notifications** (direct to one device) handle booking confirmations, payment receipts, and booking reminders. **Topic-based notifications** work for area-based alerts like "spot available near Koramangala" — subscribe drivers to `area_{areaId}` topics. Notifications are sent from Cloud Functions using `admin.messaging().send()` with the user's FCM token from Firestore.

Six notification types needed: booking confirmation, booking reminder (15 min before start), booking expiry warning (10 min before end), new booking alert for owner, payment confirmation, and spot availability alert.

---

## Complete dependency list with versions

```yaml
dependencies:
  flutter:
    sdk: flutter

  # Firebase
  firebase_core: ^4.5.0
  firebase_auth: ^6.2.0
  cloud_firestore: ^6.1.3
  firebase_storage: ^13.0.0
  firebase_messaging: ^16.1.2
  cloud_functions: ^6.0.7

  # Maps & Location
  google_maps_flutter: ^2.15.0
  geolocator: ^14.0.2
  geocoding: ^3.0.0
  geoflutterfire_plus: ^0.0.34

  # Payments
  razorpay_flutter: ^1.4.1

  # Navigation & State
  go_router: ^17.1.0
  provider: ^6.1.2

  # UI & Utilities
  cached_network_image: ^3.4.1
  flutter_svg: ^2.0.10
  shimmer: ^3.0.0
  image_picker: ^1.1.2
  intl: ^0.19.0
  uuid: ^4.5.1
  shared_preferences: ^2.3.0
  connectivity_plus: ^6.1.0
  permission_handler: ^11.3.1
  url_launcher: ^6.3.1
  flutter_local_notifications: ^18.0.0
  qr_flutter: ^4.1.0
  widget_to_marker: ^1.0.6
  rxdart: ^0.28.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^5.0.0
  build_runner: ^2.4.13
```

**Important**: Package versions evolve rapidly. Run `flutter pub add <package_name>` to fetch the absolute latest, or verify on pub.dev before committing to `pubspec.yaml`. The versions above were confirmed from pub.dev as of late 2025/early 2026.

---

## Firestore security rules

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {

    function isSignedIn() { return request.auth != null; }
    function isUser(uid) { return isSignedIn() && request.auth.uid == uid; }
    function getUserRole() {
      return get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role;
    }
    function hasRole(role) {
      return isSignedIn() && (getUserRole() == role || getUserRole() == 'both');
    }

    match /users/{userId} {
      allow read: if isSignedIn();
      allow create: if isUser(userId)
        && request.resource.data.role in ['driver', 'owner', 'both'];
      allow update: if isUser(userId);
      allow delete: if false;

      match /vehicles/{vehicleId} {
        allow read, write: if isUser(userId);
      }
      match /notifications/{notifId} {
        allow read: if isUser(userId);
        allow update: if isUser(userId);
        allow create, delete: if false;
      }
    }

    match /parking_spots/{spotId} {
      allow read: if isSignedIn();
      allow create: if hasRole('owner')
        && request.resource.data.ownerId == request.auth.uid;
      allow update, delete: if isSignedIn()
        && resource.data.ownerId == request.auth.uid;
    }

    match /bookings/{bookingId} {
      allow read: if isSignedIn()
        && (resource.data.driverId == request.auth.uid
            || resource.data.ownerId == request.auth.uid);
      allow create: if hasRole('driver')
        && request.resource.data.driverId == request.auth.uid
        && request.resource.data.status == 'pending';
      allow update: if isSignedIn()
        && (resource.data.driverId == request.auth.uid
            || resource.data.ownerId == request.auth.uid);
      allow delete: if false;
    }

    match /payments/{paymentId} {
      allow read: if isSignedIn()
        && (resource.data.driverId == request.auth.uid
            || resource.data.ownerId == request.auth.uid);
      allow write: if false;  // Cloud Functions only
    }

    match /reviews/{reviewId} {
      allow read: if isSignedIn();
      allow create: if isSignedIn()
        && request.resource.data.reviewerId == request.auth.uid
        && request.resource.data.rating >= 1
        && request.resource.data.rating <= 5;
      allow update: if resource.data.reviewerId == request.auth.uid;
      allow delete: if false;
    }
  }
}
```

---

## Composite indexes for Firestore

Define these in `firestore.indexes.json` and deploy with `firebase deploy --only firestore:indexes`. When you encounter a missing index during development, Firestore error messages include a direct link to create it — but defining them upfront is cleaner.

Key indexes needed: `parking_spots` on `(isActive ASC, location.geohash ASC)` for geo-search of active spots; `bookings` on `(driverId ASC, status ASC, createdAt DESC)` for a driver's filtered booking history; `bookings` on `(ownerId ASC, status ASC, createdAt DESC)` for an owner's dashboard; `bookings` on `(spotId ASC, startTime ASC)` for availability conflict checks; `reviews` on `(spotId ASC, createdAt DESC)` for spot reviews; `payments` on `(driverId ASC, createdAt DESC)` and `(ownerId ASC, createdAt DESC)` for transaction history.

---

## Phased project plan for Claude Code execution

Each phase below should be a **separate Claude Code conversation**. Start each session by instructing Claude to read the project files: "Read @CLAUDE.md and @docs/plan.md. We're implementing Phase X." After each phase, commit the code, verify it runs, and update `plan.md` to mark the phase complete.

### Phase 1: Project scaffolding and core setup (Session 1)

Create the Flutter project with `flutter create --org com.yourcompany parkease_app`. Run `flutterfire configure` to connect Firebase. Set up the complete folder structure (all directories, empty placeholder files). Add all dependencies to `pubspec.yaml`. Configure `AndroidManifest.xml` with Google Maps API key and location permissions. Create the Material 3 theme in `app_theme.dart`. Define all constants (`app_colors.dart`, `app_sizes.dart`, `firebase_constants.dart`). Define all enums (`user_role.dart`, `booking_status.dart`, `spot_status.dart`). Set up `main.dart` with Firebase initialization and notification setup. **Acceptance**: `flutter analyze` passes with zero issues, app launches showing a blank scaffold.

### Phase 2: Authentication complete (Session 2)

Implement Firebase Auth with email/password sign-up and sign-in. Create `AuthProvider` (ChangeNotifier) with `signIn`, `signUp`, `signOut`, `selectRole` methods. Build Login page, Register page, and Role Selection page. Write the user document to Firestore on registration. Set up GoRouter with the global auth redirect and role-based navigation. Create the Owner shell (bottom nav scaffold) and Driver shell (bottom nav scaffold) with placeholder pages. **Acceptance**: user can register, select role (owner/driver), see the correct dashboard, log out, and log back in to the correct dashboard.

### Phase 3: Owner — spot management (Session 3)

Build the "Add Parking Spot" form page with fields for title, description, spot type, vehicle types, pricing (hourly/daily), address, amenities, and image upload (via `image_picker` to Firebase Storage). Implement geohash generation using `geoflutterfire_plus` when the owner places a pin on a map or enters an address. Build the "My Spots" list page showing all spots owned by the current user with real-time Firestore listener. Build the "Edit Spot" page and "Delete Spot" confirmation. Create the `ParkingSpotModel` Dart class with `toFirestore()` and `fromFirestore()` methods. **Acceptance**: owner can add a spot with photos and location, see it in their list, edit it, toggle it active/inactive, and delete it.

### Phase 4: Driver — map search and spot discovery (Session 4)

Build the search page with a full-screen Google Map centered on user's current location (via `geolocator`). Implement proximity-based spot query using `geoflutterfire_plus` — show available spots within 5 km as custom markers (green with price label). Add a slider or button to adjust search radius. Implement `onCameraIdle` to re-query when the user pans. Build the Spot Details bottom sheet / page (triggered on marker tap) showing all spot info, photos, reviews, and a "Book Now" button. Add a list-view toggle (map view vs list of nearby spots sorted by distance). **Acceptance**: driver sees nearby available spots on the map with price markers, can tap a marker to see details, and sees markers update in real-time when a spot's status changes.

### Phase 5: Booking flow (Session 5)

Build the booking creation flow: driver selects start time and end time (or duration), sees fare breakdown (base + GST), selects vehicle, confirms booking. Create the booking document in Firestore with status "pending." Build the booking details page showing status, spot info, timing, amount, and OTP codes. Implement booking cancellation (driver can cancel pending/confirmed bookings). Build the owner's incoming bookings view (list of bookings for their spots). Add booking status badges and color coding throughout the UI. **Acceptance**: driver can create a booking, see it in "My Bookings," see the status, and cancel it. Owner sees incoming bookings for their spots.

### Phase 6: Razorpay payments and Cloud Functions (Session 6)

Write the Cloud Functions in TypeScript: `createRazorpayOrder`, `verifyPayment`, `razorpayWebhook`, `calculateFare`. Deploy functions. Integrate `razorpay_flutter` in the booking flow — after the driver confirms a booking, call `createRazorpayOrder`, open Razorpay checkout, handle success/failure callbacks, call `verifyPayment`. Update booking status to "confirmed" on successful payment. Write payment record to Firestore from Cloud Functions. Build the payment confirmation screen. Test with Razorpay test mode (card: `4111 1111 1111 1111`, UPI: `success@razorpay`). **Acceptance**: end-to-end payment flow works in test mode — driver books, pays, sees confirmation. Payment record appears in Firestore.

### Phase 7: Push notifications (Session 7)

Set up FCM token management — save token on login, refresh on token change. Implement `flutter_local_notifications` with two Android channels. Write `onBookingCreated` Cloud Function trigger that notifies the spot owner. Write `expireBookings` scheduled function (every 5 minutes). Add booking reminder notifications (15 min before start). Handle all three notification states (foreground, background tap, cold-start tap) with navigation to the relevant booking. **Acceptance**: owner receives notification when a driver books their spot. Driver receives reminder before booking starts. Completed bookings auto-expire.

### Phase 8: Reviews, earnings, and profile (Session 8)

Build the review submission flow (driver can review after booking completes, 1–5 stars + comment). Display reviews on the spot details page. Update spot's `averageRating` via Cloud Function trigger on review creation. Build the owner's earnings dashboard (total earnings, monthly breakdown, per-spot breakdown). Build the profile page (edit name, phone, photo, manage vehicles for drivers, manage bank details for owners). Add Firestore security rules for reviews. **Acceptance**: full review flow works, earnings display correctly, profile editing works.

### Phase 9: Polish, error handling, and testing (Session 9)

Add loading shimmer effects on all list pages. Implement comprehensive error handling (network errors, Firestore errors, payment failures) with user-friendly error messages. Add form validation on all input pages. Add empty-state widgets ("No bookings yet," "No spots nearby"). Implement pull-to-refresh on list pages. Add connectivity checks (show offline banner). Run `flutter analyze` and fix all warnings. Write unit tests for business logic (fare calculation, validators, model serialization). Write widget tests for critical screens (login, booking creation). **Acceptance**: app handles all edge cases gracefully, passes analysis, and has test coverage for core logic.

### Phase 10: Deployment preparation (Session 10)

Configure Firestore security rules (deploy the complete ruleset above). Deploy all composite indexes. Set up Razorpay live mode keys in Cloud Functions secrets. Build the release APK (`flutter build apk --release`). Add app icon and splash screen. Review and tighten ProGuard rules. Document any remaining TODOs. **Acceptance**: release APK builds successfully and installs on a physical device.

---

## How to prompt Claude Code for each phase

For each phase, start a new Claude Code session and use this prompt template:

```
Read @CLAUDE.md and @docs/architecture.md. We are implementing Phase [X]: [Phase Name].

Here is what needs to be built:
[Copy the phase description and acceptance criteria from above]

Before implementing, create a detailed plan in @docs/phase_[X]_plan.md listing every file you will create or modify. Then implement it all. After each major component, run `flutter analyze` to check for errors. When done, mark Phase [X] as complete in @docs/plan.md.
```

Use **Plan Mode** (Shift+Tab twice) first to let Claude analyze the current state before writing code. If a phase is too large for one session (context filling up), split it — for example, Phase 4 could be split into "4a: Map setup and geo queries" and "4b: Custom markers and spot details UI."

## Conclusion

The most counterintuitive finding from this research: Claude Code performs better with **less instruction per session but more structured artifacts persisted across sessions**. A 200-line `CLAUDE.md`, a detailed `architecture.md` with concrete Dart classes and Firestore schemas, and a `plan.md` with clear acceptance criteria per phase outperform a single massive prompt. The 10-phase plan above maps to roughly 10 Claude Code sessions over 2–4 weeks for a beginner. Each phase produces a testable, committed increment. The combination of Provider for state management, GoRouter for navigation, geoflutterfire_plus for proximity search, and server-side Razorpay order creation via Cloud Functions represents the most beginner-accessible yet production-viable architecture for this stack in 2026.