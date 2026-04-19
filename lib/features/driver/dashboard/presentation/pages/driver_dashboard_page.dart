import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_sizes.dart';
import '../../../../../features/auth/presentation/providers/auth_provider.dart';

/// Driver dashboard showing nearby spots preview and quick actions.
class DriverDashboardPage extends StatelessWidget {
  const DriverDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hello, ${authProvider.user?.displayName ?? 'Driver'} 👋',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
            const Text(
              'Find perfect parking near you',
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
        toolbarHeight: AppSizes.appBarHeight + 8,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {
              // TODO: Navigate to notifications
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.p16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Search Bar ──
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.p16,
                vertical: AppSizes.p12,
              ),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                border: Border.all(color: AppColors.divider),
              ),
              child: const Row(
                children: [
                  Icon(Icons.search, color: AppColors.textTertiary),
                  SizedBox(width: AppSizes.p12),
                  Text(
                    'Search for parking spots...',
                    style: TextStyle(
                      color: AppColors.textTertiary,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSizes.p24),

            // ── Quick Actions ──
            const Text(
              'Quick Actions',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSizes.p12),
            Row(
              children: [
                Expanded(
                  child: _QuickAction(
                    icon: Icons.near_me_rounded,
                    label: 'Nearby',
                    color: AppColors.primary,
                    onTap: () {},
                  ),
                ),
                const SizedBox(width: AppSizes.p12),
                Expanded(
                  child: _QuickAction(
                    icon: Icons.ev_station_rounded,
                    label: 'EV Charging',
                    color: AppColors.success,
                    onTap: () {},
                  ),
                ),
                const SizedBox(width: AppSizes.p12),
                Expanded(
                  child: _QuickAction(
                    icon: Icons.roofing_rounded,
                    label: 'Covered',
                    color: AppColors.accent,
                    onTap: () {},
                  ),
                ),
                const SizedBox(width: AppSizes.p12),
                Expanded(
                  child: _QuickAction(
                    icon: Icons.schedule_rounded,
                    label: '24x7',
                    color: AppColors.warning,
                    onTap: () {},
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppSizes.p32),

            // ── Recent Bookings ──
            const Text(
              'Recent Bookings',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSizes.p16),
            const Center(
              child: Padding(
                padding: EdgeInsets.all(AppSizes.p32),
                child: Column(
                  children: [
                    Icon(
                      Icons.receipt_long_rounded,
                      size: 48,
                      color: AppColors.textTertiary,
                    ),
                    SizedBox(height: AppSizes.p12),
                    Text(
                      'No bookings yet',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                    SizedBox(height: AppSizes.p8),
                    Text(
                      'Search for a parking spot and book it!',
                      style: TextStyle(
                        color: AppColors.textTertiary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppSizes.p16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          border: Border.all(color: AppColors.divider),
        ),
        child: Column(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 22, color: color),
            ),
            const SizedBox(height: AppSizes.p8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
