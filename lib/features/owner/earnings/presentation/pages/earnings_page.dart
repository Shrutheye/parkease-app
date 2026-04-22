import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_sizes.dart';
import '../../../../../core/constants/app_strings.dart';
import '../../../../../features/auth/presentation/providers/auth_provider.dart';
import '../../../../../shared/models/booking_model.dart';
import '../../../../../shared/providers/booking_provider.dart';

/// Owner's earnings dashboard page.
class EarningsPage extends StatelessWidget {
  const EarningsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final ownerId = context.watch<AuthProvider>().userId;
    if (ownerId == null) return const Scaffold();

    final bookingProvider = context.watch<BookingProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.earnings),
      ),
      body: StreamBuilder<List<BookingModel>>(
        stream: bookingProvider.getOwnerBookings(ownerId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
             return const Center(child: CircularProgressIndicator());
          }

          final bookings = snapshot.data ?? [];
          
          // Calculate earnings for the current month
          final now = DateTime.now();
          double totalEarnings = 0;
          List<BookingModel> recentTransactions = [];

          for (final b in bookings) {
             // Let's count earnings from 'completed' or 'active' bookings. 
             // Normally 'completed' means fully paid.
             if (b.status.value == 'active' || b.status.value == 'completed') {
                if (b.createdAt.month == now.month && b.createdAt.year == now.year) {
                   // Calculate 60% of total amount as Owner's cut (40% Platform Fee)
                   totalEarnings += (b.totalAmount * 0.60);
                }
                recentTransactions.add(b);
             }
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSizes.p16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Earnings Summary Card ──
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSizes.p24),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        AppStrings.totalEarnings,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white70,
                        ),
                      ),
                      const SizedBox(height: AppSizes.p8),
                      Text(
                        '₹${totalEarnings.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: AppSizes.p4),
                      const Text(
                        'This Month',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.white60,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppSizes.p32),

                const Text(
                  'Transaction History',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSizes.p16),

                if (recentTransactions.isEmpty)
                   const Center(
                      child: Padding(
                        padding: EdgeInsets.all(AppSizes.p32),
                        child: Column(
                          children: [
                            Icon(
                              Icons.account_balance_wallet_outlined,
                              size: 48,
                              color: AppColors.textTertiary,
                            ),
                            SizedBox(height: AppSizes.p12),
                            Text(
                              'No transactions yet',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                else
                   ListView.builder(
                     shrinkWrap: true,
                     physics: const NeverScrollableScrollPhysics(),
                     itemCount: recentTransactions.length,
                     itemBuilder: (context, index) {
                        final tx = recentTransactions[index];
                        return Container(
                           margin: const EdgeInsets.only(bottom: AppSizes.p12),
                           padding: const EdgeInsets.all(AppSizes.p16),
                           decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                              border: Border.all(color: AppColors.border),
                           ),
                           child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                 Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                       Text(
                                          'Booking ${tx.id.substring(0, 6)}',
                                          style: const TextStyle(fontWeight: FontWeight.w600),
                                       ),
                                       const SizedBox(height: 4),
                                       Text(
                                          DateFormat('MMM dd, yyyy').format(tx.createdAt),
                                          style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                                       )
                                    ],
                                 ),
                                 Text(
                                    '+ ₹${(tx.totalAmount * 0.60).toStringAsFixed(0)}',
                                    style: const TextStyle(
                                       fontSize: 16,
                                       fontWeight: FontWeight.bold,
                                       color: AppColors.success,
                                    ),
                                 ),
                              ],
                           ),
                        );
                     },
                   )
              ],
            ),
          );
        },
      ),
    );
  }
}
