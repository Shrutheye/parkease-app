import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/firebase_constants.dart';
import '../../../core/enums/booking_status.dart';
import 'package:parkease_app/shared/models/booking_model.dart';
import 'package:parkease_app/shared/models/parking_spot_model.dart';
import '../../../main.dart' show kDemoMode;

class BookingProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool _isLoading = false;
  String? _error;

  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Fetch bookings for a specific driver (Role: Driver view)
  Stream<List<BookingModel>> getDriverBookings(String driverId) {
    if (kDemoMode) return Stream.value([]);
    
    return _firestore
        .collection(FirebaseConstants.bookingsCollection)
        .where('driverId', isEqualTo: driverId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => BookingModel.fromFirestore(doc)).toList());
  }

  /// Fetch bookings targeting a specific owner's spots (Role: Owner view)
  Stream<List<BookingModel>> getOwnerBookings(String ownerId) {
    if (kDemoMode) return Stream.value([]);

    return _firestore
        .collection(FirebaseConstants.bookingsCollection)
        .where('ownerId', isEqualTo: ownerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => BookingModel.fromFirestore(doc)).toList());
  }

  /// Creates a new booking directly in Firestore.
  Future<bool> createBooking({
    required String driverId,
    required ParkingSpotModel spot,
    required DateTime startTime,
    required DateTime endTime,
    required double totalAmount,
  }) async {
    _setLoading(true);
    _clearError();

    if (kDemoMode) {
      await Future.delayed(const Duration(seconds: 1));
      _setLoading(false);
      return true;
    }

    try {
      final bookingId = const Uuid().v4();
      final booking = BookingModel(
        id: bookingId,
        driverId: driverId,
        ownerId: spot.ownerId,
        spotId: spot.id,
        startTime: startTime,
        endTime: endTime,
        status: BookingStatus.confirmed, // Auto confirming for demo
        totalAmount: totalAmount,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _firestore
          .collection(FirebaseConstants.bookingsCollection)
          .doc(bookingId)
          .set(booking.toFirestore());

      return true;
    } catch (e) {
      _setError('Failed to create booking');
      log('Booking creation error: $e', name: 'BookingProvider');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Calculates total price based on duration and spot rules
  double calculatePrice(SpotPricing pricing, DateTime start, DateTime end) {
    final diffInHours = end.difference(start).inMinutes / 60.0;
    if (diffInHours <= 0) return 0.0;
    
    // Very simple rounding calculation for prototype
    final roundedHours = diffInHours.ceil();
    return roundedHours * pricing.hourlyRate;
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String message) {
    _error = message;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
  }
}
