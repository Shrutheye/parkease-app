# ParkEase — Product Requirements Document

## Project Overview
ParkEase is a real-time parking spot rental app targeting the Indian market. It connects parking spot owners with drivers seeking parking, enabling seamless discovery, booking, and payment.

### Target Users
- **Parking Owners**: Individuals/businesses with unused parking spaces
- **Drivers**: People seeking convenient, affordable parking

### Platforms
- Android (primary), iOS (future)

### Success Criteria
- Users can register, select role, and navigate role-specific dashboards
- Owners can list, manage, and earn from parking spots
- Drivers can discover nearby spots on a map, book, and pay
- Real-time availability updates via Firestore listeners
- Secure payments via Razorpay with server-side verification

---

## Tech Stack

| Layer | Technology | Version |
|-------|-----------|---------|
| Framework | Flutter | 3.x |
| Language | Dart | 3.x |
| Backend | Firebase (Firestore, Auth, Functions, Storage, FCM) | See pubspec.yaml |
| Maps | Google Maps Flutter | ^2.15.0 |
| Geo Search | geoflutterfire_plus | ^0.0.34 |
| Payments | Razorpay Flutter | ^1.4.1 |
| State Mgmt | Provider | ^6.1.2 |
| Navigation | GoRouter | ^17.1.0 |

---

## Data Models

See `docs/architecture.md` for complete Firestore schemas and Dart model definitions.

---

## User Flows

### Registration Flow
1. User opens app → Login page
2. Taps "Sign Up" → Register page  
3. Fills name, email, phone, password → Submits
4. Firebase Auth creates account → Firestore user doc created
5. Role Selection page → Picks "Owner" or "Driver"
6. Redirected to role-specific dashboard

### Booking Flow (Driver)
1. Opens Search tab → Map shows nearby spots
2. Taps marker → Spot details sheet
3. Taps "Book Now" → Selects time, vehicle
4. Sees fare breakdown (base + 18% GST)  
5. Taps "Pay Now" → Razorpay checkout opens
6. Payment success → Booking confirmed → Notification to owner

### Spot Listing Flow (Owner)
1. Opens My Spots tab → Taps "Add Spot"
2. Fills title, description, type, pricing  
3. Uploads photos, pins location on map
4. Sets availability schedule, amenities
5. Submits → Spot appears in My Spots list
6. Spot visible to nearby drivers on map

---

## Navigation Map

```
/auth/login
/auth/register
/auth/role-selection

/owner/dashboard      (Shell: Dashboard | My Spots | Earnings | Profile)
/owner/spots
/owner/spots/add
/owner/earnings
/owner/profile

/driver/dashboard     (Shell: Dashboard | Search | Bookings | Profile)
/driver/search
/driver/bookings
/driver/profile

/spot/:spotId         (Shared)
/booking/:bookingId   (Shared)
```
