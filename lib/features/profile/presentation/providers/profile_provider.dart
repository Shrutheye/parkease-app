import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/constants/firebase_constants.dart';
import '../../../../shared/models/review_model.dart';
import '../../../../shared/models/user_model.dart';
import '../../../../main.dart' show kDemoMode;

class ProfileProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool _isLoading = false;
  String? _error;

  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Fetch all reviews for a specific spot
  Stream<List<ReviewModel>> getSpotReviews(String spotId) {
    if (kDemoMode) return Stream.value([]);
    
    return _firestore
        .collection('reviews')
        .where('spotId', isEqualTo: spotId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => ReviewModel.fromFirestore(doc)).toList());
  }

  /// Submits a review for a spot
  Future<bool> submitReview({
    required String spotId,
    required String reviewerId,
    required String reviewerName,
    required double rating,
    required String comment,
  }) async {
    _setLoading(true);
    _clearError();

    if (kDemoMode) {
      await Future.delayed(const Duration(seconds: 1));
      _setLoading(false);
      return true;
    }

    try {
      final reviewId = const Uuid().v4();
      final review = ReviewModel(
        id: reviewId,
        spotId: spotId,
        reviewerId: reviewerId,
        reviewerName: reviewerName,
        rating: rating,
        comment: comment,
        createdAt: DateTime.now(),
      );

      await _firestore
          .collection('reviews')
          .doc(reviewId)
          .set(review.toFirestore());

      return true;
    } catch (e) {
      _setError('Failed to submit review');
      log('Review submission error: $e', name: 'ProfileProvider');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Updates users profile details
  Future<bool> updateProfile(String userId, Map<String, dynamic> data) async {
    _setLoading(true);
    _clearError();
    if(kDemoMode) {
      await Future.delayed(const Duration(milliseconds: 500));
      _setLoading(false);
      return true;
    }

    try {
      await _firestore.collection(FirebaseConstants.usersCollection).doc(userId).update({
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      _setError('Failed to update profile details');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Updates driver vehicles
  Future<bool> updateVehicles(String userId, List<String> plates) async {
     return updateProfile(userId, {'vehicles': plates});
  }

  /// Updates owner bank details
  Future<bool> updateBankDetails(String userId, String accountNumber, String ifsc) async {
     return updateProfile(userId, {
       'bankDetails': {
          'accountNumber': accountNumber,
          'ifsc': ifsc
       }
     });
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
