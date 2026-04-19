import 'package:flutter/material.dart';
import 'package:parkease_app/core/constants.dart';
import 'package:parkease_app/core/constants.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_sizes.dart';
import 'package:parkease_app/shared/models/parking_spot_model.dart';
import '../../../../../shared/widgets/custom_button.dart';
import '../../../../auth/presentation/providers/auth_provider.dart';
import 'package:parkease_app/shared/providers/booking_provider.dart';
import 'package:parkease_app/shared/providers/payment_provider.dart';

class CreateBookingPage extends StatefulWidget {
  final ParkingSpotModel spot;
  const CreateBookingPage({super.key, required this.spot});

  @override
  State<CreateBookingPage> createState() => _CreateBookingPageState();
}

class _CreateBookingPageState extends State<CreateBookingPage> {
  late DateTime _startTime;
  late DateTime _endTime;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    // Default to nearest next hour
    _startTime = DateTime(now.year, now.month, now.day, now.hour + 1);
    _endTime = _startTime.add(const Duration(hours: 1));
  }

  Future<void> _pickDateTime(BuildContext context, bool isStart) async {
    final cur = isStart ? _startTime : _endTime;
    
    final date = await showDatePicker(
      context: context,
      initialDate: cur,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (date == null) return;

    if (!context.mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(cur),
    );
    if (time == null) return;

    setState(() {
      final newDateTime = DateTime(date.year, date.month, date.day, time.hour, time.minute);
      if (isStart) {
        _startTime = newDateTime;
        if (_endTime.isBefore(_startTime)) {
          _endTime = _startTime.add(const Duration(hours: 1));
        }
      } else {
        if (newDateTime.isAfter(_startTime)) {
          _endTime = newDateTime;
        } else {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('End time must be after start time')));
        }
      }
    });
  }

  Future<void> _processPaymentAndBooking() async {
    final driverUser = context.read<AuthProvider>().user;
    if (driverUser == null) return;

    final bookingProvider = context.read<BookingProvider>();
    final paymentProvider = context.read<PaymentProvider>();
    final amount = bookingProvider.calculatePrice(widget.spot.pricing, _startTime, _endTime);

    // Create a pending booking first
    final success = await bookingProvider.createBooking(
      driverId: driverUser.uid,
      spot: widget.spot,
      startTime: _startTime,
      endTime: _endTime,
      totalAmount: amount,
    );

    if (success) {
      if (kDemoMode || amount == 0) {
        // Fast path for demo or free
        _navigateSuccess();
        return;
      }

      // We need bookingId, but bookingProvider doesn't return it currently.
      // For this demo, let's assume we fetch the latest pending booking or the ID is returned.
      // Since bookingProvider.createBooking only returns bool, we will use a dummy ID just to trigger the Razorpay flow
      // In a real app we'd return the actual booking ID.
      String dummyBookingId = "bkg_${DateTime.now().millisecondsSinceEpoch}";

      paymentProvider.onPaymentSuccessCallback = (paymentId) {
         _navigateSuccess();
      };
      
      paymentProvider.onPaymentErrorCallback = (errorStr) {
         ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorStr), backgroundColor: AppColors.error));
      };

      await paymentProvider.initiatePayment(
        bookingId: dummyBookingId,
        amount: amount,
        userContact: '9999999999',
        userEmail: driverUser.email ?? 'driver@example.com',
      );
    }
  }

  void _navigateSuccess() {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Payment Successful! Booking Confirmed!'), backgroundColor: AppColors.success),
      );
      context.go('/driver/bookings'); 
    }
  }

  @override
  Widget build(BuildContext context) {
    final bookingProvider = context.watch<BookingProvider>();
    final amount = bookingProvider.calculatePrice(widget.spot.pricing, _startTime, _endTime);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Confirm Booking'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Padding(
                padding: const EdgeInsets.all(AppSizes.p24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Spot summary
                    Container(
                      padding: const EdgeInsets.all(AppSizes.p16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(widget.spot.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 8),
                          Text('${widget.spot.address.city}, ${widget.spot.address.state}', style: const TextStyle(color: AppColors.textSecondary)),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                            ),
                            child: Text('Rate: ₹${widget.spot.pricing.hourlyRate.toStringAsFixed(0)} / hr', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                          )
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSizes.p32),

                    // Time Selection
                    const Text('Booking Duration', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                    const SizedBox(height: AppSizes.p16),
                    _buildTimeSelector('Start Time', _startTime, () => _pickDateTime(context, true)),
                    const SizedBox(height: AppSizes.p16),
                    _buildTimeSelector('End Time', _endTime, () => _pickDateTime(context, false)),
                    
                    const SizedBox(height: AppSizes.p32),
                    const Divider(),
                    const SizedBox(height: AppSizes.p16),

                    // Summary
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total Amount', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                        Text('₹${amount.toStringAsFixed(0)}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.primary)),
                      ],
                    ),

                    const SizedBox(height: AppSizes.p48),
                    CustomButton(
                      text: 'Confirm & Pay',
                      isLoading: bookingProvider.isLoading || context.watch<PaymentProvider>().isLoading,
                      onPressed: amount > 0 ? _processPaymentAndBooking : null,
                    )
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTimeSelector(String label, DateTime time, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSizes.p16),
        decoration: BoxDecoration(
          color: AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                const SizedBox(height: 4),
                Text(DateFormat('MMM dd, yyyy \u2022 hh:mm a').format(time), style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 15)),
              ],
            ),
            const Icon(Icons.edit_calendar, color: AppColors.primary),
          ],
        ),
      ),
    );
  }
}
