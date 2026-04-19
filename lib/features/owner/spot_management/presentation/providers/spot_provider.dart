import 'dart:developer';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:geoflutterfire_plus/geoflutterfire_plus.dart';
import 'package:uuid/uuid.dart';

import '../../../../../core/constants/firebase_constants.dart';
import '../../../../../core/enums/spot_status.dart';
import 'package:parkease_app/shared/models/parking_spot_model.dart';
import '../../../../../main.dart' show kDemoMode;

/// Provides logic for adding and fetching spots for an owner
class SpotProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  
  bool _isLoading = false;
  String? _error;

  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<bool> addParkingSpot({
    required String ownerId,
    required String title,
    required String description,
    required SpotType spotType,
    required List<String> vehicleTypes,
    required double latitude,
    required double longitude,
    required SpotAddress address,
    required SpotPricing pricing,
    required List<String> amenities,
    required List<File> imageFiles,
  }) async {
    _setLoading(true);
    _clearError();

    if (kDemoMode) {
      await Future.delayed(const Duration(seconds: 1));
      _setLoading(false);
      return true;
    }

    try {
      final spotId = const Uuid().v4();
      
      // Upload Images
      List<String> imageUrls = [];
      for (int i = 0; i < imageFiles.length; i++) {
        final ref = _storage.ref().child('${FirebaseConstants.spotImagesPath}/$spotId/image_$i.jpg');
        await ref.putFile(imageFiles[i]);
        final url = await ref.getDownloadURL();
        imageUrls.add(url);
      }

      // Generate Geohash
      final geoFirePoint = GeoFirePoint(GeoPoint(latitude, longitude));

      // Create Model
      final spot = ParkingSpotModel(
        id: spotId,
        ownerId: ownerId,
        title: title,
        description: description,
        images: imageUrls,
        spotType: spotType,
        vehicleTypes: vehicleTypes,
        location: SpotLocation(
          geopoint: geoFirePoint.geopoint,
          geohash: geoFirePoint.geohash,
          latitude: latitude,
          longitude: longitude,
        ),
        address: address,
        pricing: pricing,
        isActive: true,
        status: SpotStatus.available,
        availabilitySchedule: {},
        amenities: amenities,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Save to Firestore
      await _firestore
          .collection(FirebaseConstants.parkingSpotsCollection)
          .doc(spotId)
          .set(spot.toFirestore());

      return true;
    } catch (e) {
      _setError('Failed to add parking spot. Please try again.');
      log('Add spot error: $e', name: 'SpotProvider');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Stream<List<ParkingSpotModel>> getOwnerSpots(String ownerId) {
    if (kDemoMode) {
      return Stream.value([]);
    }
    
    return _firestore
        .collection(FirebaseConstants.parkingSpotsCollection)
        .where('ownerId', isEqualTo: ownerId)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ParkingSpotModel.fromFirestore(doc))
            .toList());
  }

  Future<bool> toggleSpotStatus(String spotId, bool currentStatus) async {
    if (kDemoMode) return true;

    try {
      await _firestore
          .collection(FirebaseConstants.parkingSpotsCollection)
          .doc(spotId)
          .update({
        'isActive': !currentStatus,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      log('Toggle status error: $e', name: 'SpotProvider');
      return false;
    }
  }

  Future<bool> deleteParkingSpot(String spotId, List<String> imageUrls) async {
    _setLoading(true);
    _clearError();

    if (kDemoMode) {
      await Future.delayed(const Duration(milliseconds: 600));
      _setLoading(false);
      return true;
    }

    try {
      // 1. Delete images from storage
      for (final url in imageUrls) {
        try {
          final ref = _storage.refFromURL(url);
          await ref.delete();
        } catch (e) {
          log('Failed to delete image $url: $e', name: 'SpotProvider');
          // Proceed with deletion even if an image fails
        }
      }

      // 2. Delete document
      await _firestore
          .collection(FirebaseConstants.parkingSpotsCollection)
          .doc(spotId)
          .delete();

      return true;
    } catch (e) {
      _setError('Failed to delete parking spot.');
      log('Delete spot error: $e', name: 'SpotProvider');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updateParkingSpot({
    required ParkingSpotModel existingSpot,
    required String title,
    required String description,
    required SpotType spotType,
    required List<String> vehicleTypes,
    required SpotPricing pricing,
    required List<String> amenities,
  }) async {
    _setLoading(true);
    _clearError();

    if (kDemoMode) {
      await Future.delayed(const Duration(milliseconds: 800));
      _setLoading(false);
      return true;
    }

    try {
      await _firestore
          .collection(FirebaseConstants.parkingSpotsCollection)
          .doc(existingSpot.id)
          .update({
        'title': title,
        'description': description,
        'spotType': spotType.value,
        'vehicleTypes': vehicleTypes,
        'pricing': pricing.toMap(),
        'amenities': amenities,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      _setError('Failed to update parking spot.');
      log('Update spot error: $e', name: 'SpotProvider');
      return false;
    } finally {
      _setLoading(false);
    }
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
