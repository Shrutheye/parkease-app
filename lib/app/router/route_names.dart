/// Named route constants for GoRouter navigation.
class RouteNames {
  RouteNames._();

  // ── Auth ──
  static const String login = 'login';
  static const String register = 'register';
  static const String roleSelection = 'role-selection';

  // ── Owner ──
  static const String ownerDashboard = 'owner-dashboard';
  static const String ownerSpots = 'owner-spots';
  static const String ownerAddSpot = 'owner-add-spot';
  static const String ownerEditSpot = 'owner-edit-spot';
  static const String ownerEarnings = 'owner-earnings';
  static const String ownerProfile = 'owner-profile';
  static const String ownerBookings = 'owner-bookings';

  // ── Driver ──
  static const String driverDashboard = 'driver-dashboard';
  static const String driverSearch = 'driver-search';
  static const String driverBookings = 'driver-bookings';
  static const String driverProfile = 'driver-profile';

  // ── Shared ──
  static const String spotDetails = 'spot-details';
  static const String bookingDetails = 'booking-details';
  static const String bookingCreate = 'booking-create';
  static const String payment = 'payment';
  static const String paymentConfirmation = 'payment-confirmation';
  static const String notifications = 'notifications';
  static const String editProfile = 'edit-profile';
  static const String myVehicles = 'my-vehicles';

  // ── Route Paths ──
  static const String authPath = '/auth';
  static const String loginPath = '/auth/login';
  static const String registerPath = '/auth/register';
  static const String roleSelectionPath = '/auth/role-selection';

  static const String ownerBasePath = '/owner';
  static const String ownerDashboardPath = '/owner/dashboard';
  static const String ownerSpotsPath = '/owner/spots';
  static const String ownerAddSpotPath = '/owner/spots/add';
  static const String ownerEditSpotPath = '/owner/spots/edit';
  static const String ownerEarningsPath = '/owner/earnings';
  static const String ownerProfilePath = '/owner/profile';

  static const String driverBasePath = '/driver';
  static const String driverDashboardPath = '/driver/dashboard';
  static const String driverSearchPath = '/driver/search';
  static const String driverBookingCreatePath = '/driver/booking/create';
  static const String driverBookingsPath = '/driver/bookings';
  static const String driverProfilePath = '/driver/profile';
}
