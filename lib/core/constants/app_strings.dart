/// String constants used across the ParkEase app.
class AppStrings {
  AppStrings._();

  // ── App ──
  static const String appName = 'ParkEase';
  static const String appTagline = 'Find & Rent Parking in Seconds';

  // ── Auth ──
  static const String login = 'Log In';
  static const String register = 'Create Account';
  static const String logout = 'Log Out';
  static const String email = 'Email / Phone Number';
  static const String password = 'Password';
  static const String confirmPassword = 'Confirm Password';
  static const String fullName = 'Full Name';
  static const String phoneNumber = 'Phone Number';
  static const String forgotPassword = 'Forgot Password?';
  static const String noAccount = "Don't have an account? ";
  static const String haveAccount = 'Already have an account? ';
  static const String signUp = 'Sign Up';
  static const String signIn = 'Sign In';

  // ── Role Selection ──
  static const String selectRole = 'How will you use ParkEase?';
  static const String roleOwner = 'Parking Owner';
  static const String roleDriver = 'Driver';
  static const String roleOwnerDesc = 'List your parking spots and earn money';
  static const String roleDriverDesc = 'Find and book parking spots nearby';

  // ── Owner ──
  static const String mySpots = 'My Spots';
  static const String addSpot = 'Add Parking Spot';
  static const String editSpot = 'Edit Spot';
  static const String deleteSpot = 'Delete Spot';
  static const String earnings = 'Earnings';
  static const String totalEarnings = 'Total Earnings';

  // ── Driver ──
  static const String searchSpots = 'Search Parking';
  static const String nearbySpots = 'Nearby Spots';
  static const String myBookings = 'My Bookings';
  static const String bookNow = 'Book Now';

  // ── Booking ──
  static const String selectTime = 'Select Time';
  static const String startTime = 'Start Time';
  static const String endTime = 'End Time';
  static const String duration = 'Duration';
  static const String fareBreakdown = 'Fare Breakdown';
  static const String baseFare = 'Base Fare';
  static const String gst = 'GST (18%)';
  static const String totalAmount = 'Total Amount';
  static const String platformFee = 'Platform Fee';
  static const String confirmBooking = 'Confirm Booking';
  static const String cancelBooking = 'Cancel Booking';

  // ── Payment ──
  static const String payNow = 'Pay Now';
  static const String paymentSuccess = 'Payment Successful!';
  static const String paymentFailed = 'Payment Failed';

  // ── Profile ──
  static const String profile = 'Profile';
  static const String editProfile = 'Edit Profile';
  static const String myVehicles = 'My Vehicles';
  static const String addVehicle = 'Add Vehicle';
  static const String bankDetails = 'Bank Details';

  // ── Common ──
  static const String save = 'Save';
  static const String cancel = 'Cancel';
  static const String confirm = 'Confirm';
  static const String delete = 'Delete';
  static const String retry = 'Retry';
  static const String loading = 'Loading...';
  static const String noData = 'No data available';
  static const String somethingWentWrong = 'Something went wrong';
  static const String noInternet = 'No internet connection';
  static const String perHour = '/hr';
  static const String perDay = '/day';
  static const String perMonth = '/month';

  // ── Empty States ──
  static const String noBookingsYet = 'No bookings yet';
  static const String noSpotsNearby = 'No spots nearby';
  static const String noSpotsListed = 'No spots listed yet';
  static const String noReviews = 'No reviews yet';
  static const String noNotifications = 'No notifications';

  // ── Validation Messages ──
  static const String requiredField = 'This field is required';
  static const String invalidEmail = 'Please enter a valid email';
  static const String passwordTooShort = 'Password must be at least 8 characters';
  static const String passwordsDoNotMatch = 'Passwords do not match';
  static const String invalidPhone = 'Please enter a valid Indian phone number';
  static const String invalidPincode = 'Please enter a valid 6-digit pincode';
}
