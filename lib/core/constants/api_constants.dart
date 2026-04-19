/// API and external service constants.
class ApiConstants {
  ApiConstants._();

  // ── Razorpay ──
  /// Test key_id — replace with live key for production.
  /// NEVER put key_secret in client code.
  static const String razorpayKeyId = 'rzp_test_XXXXXXXXXXXXXXX';
  static const String razorpayCompanyName = 'ParkEase';
  static const String razorpayCurrency = 'INR';

  // ── Google Maps ──
  /// Replace with your actual Google Maps API key.
  static const String googleMapsApiKey = 'YOUR_GOOGLE_MAPS_API_KEY';

  // ── Geo Search Defaults ──
  static const double defaultSearchRadiusKm = 5.0;
  static const double maxSearchRadiusKm = 25.0;
  static const double minSearchRadiusKm = 1.0;

  // ── Default Location (New Delhi) ──
  static const double defaultLatitude = 28.6139;
  static const double defaultLongitude = 77.2090;

  // ── Pricing ──
  static const double gstRate = 0.18; // 18% GST
  static const double platformFeeRate = 0.10; // 10% platform fee

  // ── Timeouts ──
  static const int httpTimeoutSeconds = 30;
  static const int geoQueryDebounceMs = 500;
}
