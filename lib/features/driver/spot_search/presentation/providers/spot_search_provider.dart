import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geoflutterfire_plus/geoflutterfire_plus.dart';

import '../../../../../core/constants/firebase_constants.dart';
import 'package:parkease_app/shared/models/parking_spot_model.dart';
import '../../../../../main.dart' show kDemoMode;

/// Provides real-time spatial queries for parking spots
class SpotSearchProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  List<ParkingSpotModel> _spots = [];
  bool _isLoading = false;
  String? _error;
  double _radiusInKm = 5.0;
  
  // Default bounds / map center
  GeoPoint _currentCenter = const GeoPoint(12.9716, 77.5946); 

  StreamSubscription? _geoSubscription;

  List<ParkingSpotModel> get spots => _spots;
  bool get isLoading => _isLoading;
  String? get error => _error;
  double get radiusInKm => _radiusInKm;
  GeoPoint get currentCenter => _currentCenter;

  SpotSearchProvider() {
    searchSpotsAroundCurrentCenter();
  }

  @override
  void dispose() {
    _geoSubscription?.cancel();
    super.dispose();
  }

  void updateRadius(double newRadius) {
    if (_radiusInKm == newRadius) return;
    _radiusInKm = newRadius;
    searchSpotsAroundCurrentCenter();
  }

  void updateCenter(double lat, double lng) {
    if (_currentCenter.latitude == lat && _currentCenter.longitude == lng) return;
    _currentCenter = GeoPoint(lat, lng);
    searchSpotsAroundCurrentCenter();
  }

  Future<void> searchSpotsAroundCurrentCenter() async {
    _geoSubscription?.cancel();

    if (kDemoMode) {
      _setLoading(true);
      await Future.delayed(const Duration(milliseconds: 800));
      _setLoading(false);
      return;
    }

    _setLoading(true);
    _clearError();

    try {
      final geoFirePoint = GeoFirePoint(_currentCenter);
      final GeoCollectionReference<Map<String, dynamic>> geoCollectionRef = 
        GeoCollectionReference(_firestore.collection(FirebaseConstants.parkingSpotsCollection));

      final stream = geoCollectionRef.subscribeWithin(
        center: geoFirePoint,
        radiusInKm: _radiusInKm,
        field: 'location',
        geopointFrom: (data) => (data['location'] as Map<String, dynamic>)['geopoint'] as GeoPoint,
        strictMode: true,
      );
      
      _geoSubscription = stream.listen(
        (snapshots) {
          _spots = snapshots
                      .map((doc) => ParkingSpotModel.fromFirestore(doc))
                      .where((s) => s.isActive)
                      .toList();
          _setLoading(false);
          notifyListeners();
        },
        onError: (e) {
          _setError('Failed to fetch nearby spots');
          log('Search spots stream error: $e', name: 'SpotSearchProvider');
          _setLoading(false);
        }
      );

    } catch (e) {
      _setError('Failed to fetch nearby spots');
      log('Search spots setup error: $e', name: 'SpotSearchProvider');
      _setLoading(false);
    } 
  }

  void _setLoading(bool value) {
    if (_isLoading == value) return;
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
