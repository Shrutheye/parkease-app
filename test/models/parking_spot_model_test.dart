import 'package:flutter_test/flutter_test.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:parkease_app/shared/models/parking_spot_model.dart';
import 'package:parkease_app/core/enums/spot_status.dart';

void main() {
  group('ParkingSpotModel', () {
    test('toFirestore should serialize correctly', () {
      final now = DateTime.now();
      final model = ParkingSpotModel(
        id: 'spot123',
        ownerId: 'owner123',
        title: 'Test Spot',
        description: 'Test Description',
        images: ['img1.jpg'],
        spotType: SpotType.covered,
        vehicleTypes: ['car'],
        location: const SpotLocation(
          geopoint: GeoPoint(12.0, 77.0),
          geohash: 'abc',
          latitude: 12.0,
          longitude: 77.0,
        ),
        address: const SpotAddress(
          street: '123 Main St',
          city: 'Blr',
          state: 'KA',
          pincode: '560001',
          landmark: 'Near station',
        ),
        pricing: const SpotPricing(hourlyRate: 50.0),
        isActive: true,
        status: SpotStatus.available,
        availabilitySchedule: {},
        amenities: ['cctv'],
        createdAt: now,
      );

      final map = model.toFirestore();

      expect(map['spotId'], 'spot123');
      expect(map['ownerId'], 'owner123');
      expect(map['title'], 'Test Spot');
      expect(map['spotType'], 'covered');
      expect(map['pricing']['hourlyRate'], 50.0);
      expect(map['isActive'], true);
    });
  });
}
