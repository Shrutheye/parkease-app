/// Firebase collection names and storage paths.
/// Single source of truth for all Firestore references.
class FirebaseConstants {
  FirebaseConstants._();

  // ── Firestore Collections ──
  static const String usersCollection = 'users';
  static const String parkingSpotsCollection = 'parking_spots';
  static const String bookingsCollection = 'bookings';
  static const String paymentsCollection = 'payments';
  static const String reviewsCollection = 'reviews';

  // ── Subcollections ──
  static const String vehiclesSubcollection = 'vehicles';
  static const String notificationsSubcollection = 'notifications';

  // ── Firebase Storage Paths ──
  static const String profileImagesPath = 'profile_images';
  static const String spotImagesPath = 'spot_images';
  static const String documentsPath = 'documents';

  // ── Cloud Functions ──
  static const String createRazorpayOrderFn = 'createRazorpayOrder';
  static const String verifyPaymentFn = 'verifyPayment';
  static const String calculateFareFn = 'calculateFare';

  // ── FCM Topics ──
  static const String topicAllUsers = 'all_users';
  static const String topicOwners = 'owners';
  static const String topicDrivers = 'drivers';

  // ── Notification Channels ──
  static const String parkingChannelId = 'parking_notifications';
  static const String parkingChannelName = 'Parking Notifications';
  static const String paymentChannelId = 'payment_notifications';
  static const String paymentChannelName = 'Payment Notifications';
}
