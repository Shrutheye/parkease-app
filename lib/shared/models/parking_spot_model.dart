import 'package:cloud_firestore/cloud_firestore.dart';

class SpotPricing {
  final double hourlyRate;
  final double? dailyRate;
  final double? minimumCharge;

  SpotPricing({
    required this.hourlyRate,
    this.dailyRate,
    this.minimumCharge,
  });

  factory SpotPricing.fromMap(Map<String, dynamic> map) {
    return SpotPricing(
      hourlyRate: (map['hourlyRate'] ?? 0).toDouble(),
      dailyRate: map['dailyRate'] != null ? (map['dailyRate']).toDouble() : null,
      minimumCharge: map['minimumCharge'] != null
          ? (map['minimumCharge']).toDouble()
          : null,
    );
  }

  Map<String, dynamic> toMap() => {
        'hourlyRate': hourlyRate,
        'dailyRate': dailyRate,
        'minimumCharge': minimumCharge,
      };
}

class ParkingSpotModel {
  final String id;
  final String ownerId;
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final SpotPricing pricing;
  final bool isAvailable;
  final List<String> photos;
  final String? description;
  final DateTime createdAt;

  ParkingSpotModel({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.pricing,
    required this.isAvailable,
    required this.photos,
    this.description,
    required this.createdAt,
  });

  factory ParkingSpotModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ParkingSpotModel(
      id: doc.id,
      ownerId: data['ownerId'] ?? '',
      name: data['name'] ?? '',
      address: data['address'] ?? '',
      latitude: (data['latitude'] ?? 0).toDouble(),
      longitude: (data['longitude'] ?? 0).toDouble(),
      pricing: SpotPricing.fromMap(
          Map<String, dynamic>.from(data['pricing'] ?? {})),
      isAvailable: data['isAvailable'] ?? false,
      photos: List<String>.from(data['photos'] ?? []),
      description: data['description'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'ownerId': ownerId,
        'name': name,
        'address': address,
        'latitude': latitude,
        'longitude': longitude,
        'pricing': pricing.toMap(),
        'isAvailable': isAvailable,
        'photos': photos,
        'description': description,
        'createdAt': Timestamp.fromDate(createdAt),
      };
}
