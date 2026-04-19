import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/pages/role_selection_page.dart';
import '../../features/owner/dashboard/presentation/pages/owner_dashboard_page.dart';
import '../../features/owner/dashboard/presentation/pages/owner_shell.dart';
import '../../features/owner/spot_management/presentation/pages/my_spots_page.dart';
import '../../features/owner/spot_management/presentation/pages/add_spot_page.dart';
import '../../features/owner/spot_management/presentation/pages/edit_spot_page.dart';
import '../../shared/models/parking_spot_model.dart';
import '../../features/owner/earnings/presentation/pages/earnings_page.dart';
import '../../features/driver/dashboard/presentation/pages/driver_dashboard_page.dart';
import '../../features/driver/dashboard/presentation/pages/driver_shell.dart';
import '../../features/driver/spot_search/presentation/pages/spot_search_page.dart';
import '../../features/driver/spot_search/presentation/pages/create_booking_page.dart';
import '../../features/driver/my_bookings/presentation/pages/my_bookings_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import 'route_names.dart';

/// GoRouter configuration with role-based shell routes.
class AppRouter {
  AppRouter._();

  static GoRouter router(AuthProvider authProvider) {
    return GoRouter(
      initialLocation: RouteNames.loginPath,
      debugLogDiagnostics: true,

      // ── Global Auth Redirect ──
      redirect: (context, state) {
        final isLoggedIn = authProvider.isAuthenticated;
        final isAuthRoute =
            state.matchedLocation.startsWith(RouteNames.authPath);

        // Not logged in and not on auth route → redirect to login
        if (!isLoggedIn && !isAuthRoute) {
          return RouteNames.loginPath;
        }

        // Logged in and on auth route → redirect to dashboard
        if (isLoggedIn && isAuthRoute) {
          // Allow role selection even when logged in
          if (state.matchedLocation == RouteNames.roleSelectionPath) {
            return null;
          }
          return authProvider.isOwner
              ? RouteNames.ownerDashboardPath
              : RouteNames.driverDashboardPath;
        }

        return null;
      },

      routes: [
        // ── Auth Routes ──
        GoRoute(
          path: RouteNames.loginPath,
          name: RouteNames.login,
          builder: (context, state) => const LoginPage(),
        ),
        GoRoute(
          path: RouteNames.registerPath,
          name: RouteNames.register,
          builder: (context, state) => const RegisterPage(),
        ),
        GoRoute(
          path: RouteNames.roleSelectionPath,
          name: RouteNames.roleSelection,
          builder: (context, state) => const RoleSelectionPage(),
        ),

        // ── Owner Shell Routes ──
        ShellRoute(
          builder: (context, state, child) => OwnerShell(child: child),
          routes: [
            GoRoute(
              path: RouteNames.ownerDashboardPath,
              name: RouteNames.ownerDashboard,
              builder: (context, state) => const OwnerDashboardPage(),
            ),
            GoRoute(
              path: RouteNames.ownerSpotsPath,
              name: RouteNames.ownerSpots,
              builder: (context, state) => const MySpotsPage(),
            ),
            GoRoute(
              path: RouteNames.ownerAddSpotPath,
              name: RouteNames.ownerAddSpot,
              builder: (context, state) => const AddSpotPage(),
            ),
            GoRoute(
              path: RouteNames.ownerEditSpotPath,
              name: RouteNames.ownerEditSpot,
              builder: (context, state) {
                final spot = state.extra as ParkingSpotModel;
                return EditSpotPage(spot: spot);
              },
            ),
            GoRoute(
              path: RouteNames.ownerEarningsPath,
              name: RouteNames.ownerEarnings,
              builder: (context, state) => const EarningsPage(),
            ),
            GoRoute(
              path: RouteNames.ownerProfilePath,
              name: RouteNames.ownerProfile,
              builder: (context, state) => const ProfilePage(),
            ),
          ],
        ),

        // ── Driver Shell Routes ──
        ShellRoute(
          builder: (context, state, child) => DriverShell(child: child),
          routes: [
            GoRoute(
              path: RouteNames.driverDashboardPath,
              name: RouteNames.driverDashboard,
              builder: (context, state) => const DriverDashboardPage(),
            ),
            GoRoute(
              path: RouteNames.driverSearchPath,
              name: RouteNames.driverSearch,
              builder: (context, state) => const SpotSearchPage(),
            ),
            GoRoute(
              path: RouteNames.driverBookingCreatePath,
              name: RouteNames.bookingCreate,
              builder: (context, state) {
                final spot = state.extra as ParkingSpotModel;
                return CreateBookingPage(spot: spot);
              },
            ),
            GoRoute(
              path: RouteNames.driverBookingsPath,
              name: RouteNames.driverBookings,
              builder: (context, state) => const MyBookingsPage(),
            ),
            GoRoute(
              path: RouteNames.driverProfilePath,
              name: RouteNames.driverProfile,
              builder: (context, state) => const ProfilePage(),
            ),
          ],
        ),
      ],
    );
  }
}
