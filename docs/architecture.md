# ParkEase — System Architecture

## Architecture Pattern
Clean Architecture with feature-first folder structure.

```
lib/
├── main.dart                 # Entry point, Firebase init
├── app.dart                  # MaterialApp root widget
├── app/router/               # GoRouter config
├── core/                     # Constants, enums, theme, utils, errors
├── shared/                   # Shared widgets, models, services
└── features/                 # Feature modules (auth, owner, driver, etc.)
    └── {feature}/
        ├── data/             # Models, data sources, repository impl
        ├── domain/           # Entities, repo interfaces, use cases
        └── presentation/    # Providers, pages, widgets
```

## State Management
- **Provider** with ChangeNotifier pattern
- One provider per feature (AuthProvider, BookingProvider, etc.)
- Registered at app root via MultiProvider

## Navigation
- **GoRouter** with role-based ShellRoutes
- Global auth redirect enforces login
- Owner shell: Dashboard, My Spots, Earnings, Profile
- Driver shell: Dashboard, Search, Bookings, Profile

---

## Firestore Collections

### users/{userId}
```
uid, email, displayName, phoneNumber, photoURL, role, isVerified,
bankAccount: { accountNumber, ifscCode, bankName },
fcmToken, createdAt, updatedAt, rating, totalRatings
```
- Subcollections: vehicles/{vehicleId}, notifications/{notifId}

### parking_spots/{spotId}
```
spotId, ownerId, title, description, images[], spotType, vehicleTypes[],
location: { geopoint, geohash, latitude, longitude },
address: { street, city, state, pincode, landmark },
pricing: { hourlyRate, dailyRate, monthlyRate, currency },
isActive, status, availabilitySchedule, amenities[],
totalBookings, averageRating, totalReviews, createdAt, updatedAt
```

### bookings/{bookingId}
```
bookingId, spotId, driverId, ownerId,
startTime, endTime, duration, bookingType,
vehicleInfo: { vehicleId, plateNumber, vehicleType },
totalAmount, platformFee, ownerPayout, gstAmount,
status, statusHistory[], cancelledBy, cancellationReason, refundAmount,
paymentId, paymentStatus, razorpayOrderId,
checkInOtp, checkOutOtp, checkedInAt, checkedOutAt,
createdAt, updatedAt
```

### payments/{paymentId}
```
paymentId, bookingId, driverId, ownerId,
amount (paise), displayAmount (₹), platformFee, ownerPayout, gstAmount,
paymentMethod, razorpayOrderId, razorpayPaymentId, razorpaySignature,
status, webhookVerified, createdAt, updatedAt
```
⚠️ Write-protected from clients — Cloud Functions only

### reviews/{reviewId}
```
reviewId, spotId, bookingId, reviewerId, ownerId,
rating (1-5), comment, createdAt, updatedAt
```

---

## Cloud Functions

| Function | Type | Purpose |
|----------|------|---------|
| createRazorpayOrder | onCall | Create Razorpay order, return order_id |
| verifyPayment | onCall | Validate HMAC signature, confirm booking |
| razorpayWebhook | onRequest | Handle Razorpay server webhooks |
| onBookingCreated | onDocumentCreated | Notify spot owner via FCM |
| expireBookings | onSchedule(5min) | Auto-complete expired bookings |
| calculateFare | onCall | Server-side fare calculation |

---

## Payment Flow
1. Client → `createRazorpayOrder` (amount in paise, bookingId)
2. Cloud Function → Razorpay API → Creates order → Stores in Firestore
3. Client receives order_id → Opens Razorpay checkout
4. Success → Client → `verifyPayment` (paymentId, orderId, signature)
5. Cloud Function validates HMAC-SHA256 → Updates booking to "confirmed"
6. Webhook safety net: Razorpay → `razorpayWebhook` → Updates Firestore

---

## GST & Pricing
- Parking services: 18% GST (SAC 9972)
- Platform fee: 10% of base fare
- Owner payout = Base fare - Platform fee
- Razorpay MDR: 2% + 18% GST (UPI: zero MDR)
