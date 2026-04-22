import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_sizes.dart';
import '../../../../../app/router/route_names.dart';

/// Owner bottom navigation shell.
class OwnerShell extends StatelessWidget {
  final Widget child;

  const OwnerShell({super.key, required this.child});

  int _currentIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    if (location.startsWith(RouteNames.ownerDashboardPath)) return 0;
    if (location.startsWith(RouteNames.ownerSpotsPath)) return 1;
    if (location.startsWith(RouteNames.ownerEarningsPath)) return 2;
    if (location.startsWith(RouteNames.driverDashboardPath) || location.startsWith(RouteNames.driverSearchPath)) return 3;
    if (location.startsWith(RouteNames.ownerProfilePath)) return 4;
    return 0;
  }

  void _onTap(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go(RouteNames.ownerDashboardPath);
      case 1:
        context.go(RouteNames.ownerSpotsPath);
      case 2:
        context.go(RouteNames.ownerEarningsPath);
      case 3:
        context.go(RouteNames.driverDashboardPath);
      case 4:
        context.go(RouteNames.ownerProfilePath);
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
              icon: Icon(Icons.local_parking_outlined),
              selectedIcon: Icon(Icons.local_parking_rounded, color: AppColors.primary),
              label: 'My Spots',
            ),
            NavigationDestination(
              icon: Icon(Icons.account_balance_wallet_outlined),
              selectedIcon: Icon(Icons.account_balance_wallet_rounded, color: AppColors.primary),
              label: 'Earnings',
            ),
            NavigationDestination(
              icon: Icon(Icons.drive_eta_outlined),
              selectedIcon: Icon(Icons.drive_eta_rounded, color: AppColors.primary),
              label: 'Drive',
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
