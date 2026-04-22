import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_sizes.dart';
import '../../../../../core/constants/app_strings.dart';
import '../../../../../app/router/route_names.dart';
import '../../../../auth/presentation/providers/auth_provider.dart';
import '../../../../../shared/models/parking_spot_model.dart';
import '../providers/spot_provider.dart';

/// Owner's parking spots list page showing real-time updates.
class MySpotsPage extends StatelessWidget {
  const MySpotsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final spotProvider = context.read<SpotProvider>();
    final ownerId = authProvider.userId ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.mySpots),
        actions: [
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(AppSizes.p4),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppSizes.radiusSm),
              ),
              child: const Icon(Icons.add, color: AppColors.primary, size: 20),
            ),
            onPressed: () => context.go(RouteNames.ownerAddSpotPath),
          ),
        ],
      ),
      body: StreamBuilder<List<ParkingSpotModel>>(
        stream: spotProvider.getOwnerSpots(ownerId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error loading spots',
                style: const TextStyle(color: AppColors.error),
              ),
            );
          }

          final spots = snapshot.data ?? [];

          if (spots.isEmpty) {
            return _buildEmptyState(context);
          }

          return ListView.builder(
            padding: const EdgeInsets.all(AppSizes.p24),
            itemCount: spots.length,
            itemBuilder: (context, index) {
              final spot = spots[index];
              return _SpotCard(spot: spot);
            },
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.p32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: const BoxDecoration(
                color: AppColors.surfaceLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.local_parking_rounded,
                size: 40,
                color: AppColors.textTertiary,
              ),
            ),
            const SizedBox(height: AppSizes.p20),
            const Text(
              AppStrings.noSpotsListed,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSizes.p8),
            const Text(
              'Add your first parking spot to start earning!',
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textTertiary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSizes.p24),
            ElevatedButton.icon(
              onPressed: () => context.go(RouteNames.ownerAddSpotPath),
              icon: const Icon(Icons.add),
              label: const Text(AppStrings.addSpot),
            ),
          ],
        ),
      ),
    );
  }
}

class _SpotCard extends StatelessWidget {
  final ParkingSpotModel spot;

  const _SpotCard({required this.spot});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSizes.p16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border: Border.all(color: AppColors.border),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSizes.radiusLg),
          onTap: () {
            context.go(RouteNames.ownerEditSpotPath, extra: spot);
          },
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.p16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                    image: spot.images.isNotEmpty
                        ? DecorationImage(
                            image: NetworkImage(spot.images.first),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: spot.images.isEmpty
                      ? const Icon(Icons.image_not_supported, color: AppColors.textTertiary)
                      : null,
                ),
                const SizedBox(width: AppSizes.p16),
                
                // Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              spot.title,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: spot.isActive ? AppColors.success.withValues(alpha: 0.12) : AppColors.error.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                            ),
                            child: Text(
                              spot.isActive ? 'Active' : 'Inactive',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: spot.isActive ? AppColors.success : AppColors.error,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        spot.location.address.city, // simplified for now
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Text(
                            '₹${spot.pricing.hourlyRate.toStringAsFixed(0)}/hr',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                          const Spacer(),
                          const Icon(Icons.local_parking, size: 14, color: AppColors.textTertiary),
                          const SizedBox(width: 4),
                          Text(
                            spot.spotType,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textTertiary,
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              SizedBox(
                                height: 24,
                                child: Switch(
                                  value: spot.isActive,
                                  onChanged: (val) {
                                    context.read<SpotProvider>().toggleSpotStatus(spot.id, spot.isActive);
                                  },
                                  activeThumbColor: AppColors.primary,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Text('Live', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                            ],
                          ),
                          Row(
                            children: [
                              IconButton(
                                constraints: const BoxConstraints(),
                                padding: const EdgeInsets.all(4),
                                icon: const Icon(Icons.edit_outlined, size: 20, color: AppColors.primary),
                                onPressed: () {
                                  context.go(RouteNames.ownerEditSpotPath, extra: spot);
                                },
                              ),
                              const SizedBox(width: 12),
                              IconButton(
                                constraints: const BoxConstraints(),
                                padding: const EdgeInsets.all(4),
                                icon: const Icon(Icons.delete_outline, size: 20, color: AppColors.error),
                                onPressed: () => _confirmDelete(context),
                              ),
                            ],
                          )
                        ],
                      )
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final spotProvider = context.read<SpotProvider>();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Spot?'),
        content: const Text('Are you sure you want to permanently delete this parking spot? This action cannot be reversed.'),
        actions: [
          TextButton(
            onPressed: () => ctx.pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => ctx.pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      final success = await spotProvider.deleteParkingSpot(spot.id, spot.images);
      if (!success && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to delete parking spot')),
        );
      }
    }
  }
}
