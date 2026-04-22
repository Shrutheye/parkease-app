import 'package:flutter_test/flutter_test.dart';
import 'package:parkease_app/shared/models/parking_spot_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void main() {
  group('ParkingSpotModel', () {
    final now = DateTime.now();
    
    const testPricing = SpotPricing(
      hourlyRate: 10.0,
      dailyRate: 50.0,
      monthlyRate: 1000.0,
    );

    const testAddress = SpotAddress(
      street: '123 Main St',
      city: 'Bangalore',
      state: 'Karnataka',
      zipCode: '560001',
      country: 'India',
    );

    final testLocation = SpotLocation(
      address: testAddress,
      latitude: 12.9716,
      longitude: 77.5946,
    );

    final spot = ParkingSpotModel(
      id: 'test_id',
      ownerId: 'owner_123',
      title: 'Test Spot',
      description: 'A great test parking spot.',
      spotType: 'covered',
      vehicleTypes: ['car', 'bike'],
      location: testLocation,
      pricing: testPricing,
      amenities: ['cctv'],
      images: ['url1', 'url2'],
      isActive: true,
      status: 'available',
      averageRating: 4.5,
      totalReviews: 10,
      availabilitySchedule: {},
      createdAt: now,
      updatedAt: now,
    );

    test('should copyWith correctly', () {
      final updatedSpot = spot.copyWith(title: 'Updated Title', isActive: false);
      expect(updatedSpot.title, 'Updated Title');
      expect(updatedSpot.isActive, false);
      expect(updatedSpot.id, spot.id);
    });

    test('should serialize to Firestore correctly', () {
      final firestoreData = spot.toFirestore();
      expect(firestoreData['title'], 'Test Spot');
      expect(firestoreData['ownerId'], 'owner_123');
      expect(firestoreData['pricing']['hourlyRate'], 10.0);
      expect(firestoreData['location']['address']['city'], 'Bangalore');
      expect(firestoreData['createdAt'], isA<Timestamp>());
    });
  });
}
