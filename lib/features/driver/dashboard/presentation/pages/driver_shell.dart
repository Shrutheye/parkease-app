import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_sizes.dart';
import '../../../../../app/router/route_names.dart';

/// Driver bottom navigation shell.
class DriverShell extends StatelessWidget {
  final Widget child;

  const DriverShell({super.key, required this.child});

  int _currentIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    if (location.startsWith(RouteNames.driverDashboardPath)) return 0;
    if (location.startsWith(RouteNames.driverSearchPath)) return 1;
    if (location.startsWith(RouteNames.driverBookingsPath)) return 2;
    if (location.startsWith(RouteNames.ownerDashboardPath) || location.startsWith(RouteNames.ownerSpotsPath)) return 3;
    if (location.startsWith(RouteNames.driverProfilePath)) return 4;
    return 0;
  }

  void _onTap(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go(RouteNames.driverDashboardPath);
      case 1:
        context.go(RouteNames.driverSearchPath);
      case 2:
        context.go(RouteNames.driverBookingsPath);
      case 3:
        context.go(RouteNames.ownerDashboardPath);
      case 4:
        context.go(RouteNames.driverProfilePath);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(color: AppColors.divider, width: 1),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _currentIndex(context),
          onDestinationSelected: (index) => _onTap(context, index),
          backgroundColor: AppColors.surface,
          indicatorColor: AppColors.primary.withValues(alpha: 0.15),
          height: AppSizes.bottomNavHeight,
          animationDuration: const Duration(milliseconds: AppSizes.animNormal),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard_rounded, color: AppColors.primary),
              label: 'Dashboard',
            ),
            NavigationDestination(
              icon: Icon(Icons.search_rounded),
              selectedIcon: Icon(Icons.search_rounded, color: AppColors.primary),
              label: 'Search',
            ),
            NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long_rounded, color: AppColors.primary),
              label: 'Bookings',
            ),
            NavigationDestination(
              icon: Icon(Icons.car_rental_outlined),
              selectedIcon: Icon(Icons.directions_car_rounded, color: AppColors.primary),
              label: 'Rent',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded, color: AppColors.primary),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
