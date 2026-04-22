import 'package:cloud_firestore/cloud_firestore.dart';

class SpotAddress {
  final String street;
  final String city;
  final String state;
  final String zipCode;
  final String country;

  const SpotAddress({
    required this.street,
    required this.city,
    required this.state,
    required this.zipCode,
    required this.country,
  });

  factory SpotAddress.fromMap(Map<String, dynamic> map) {
    return SpotAddress(
      street: map['street'] ?? '',
      city: map['city'] ?? '',
      state: map['state'] ?? '',
      zipCode: map['zipCode'] ?? '',
      country: map['country'] ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'street': street,
        'city': city,
        'state': state,
        'zipCode': zipCode,
        'country': country,
      };
}

class SpotLocation {
  final SpotAddress address;
  final double latitude;
  final double longitude;

  const SpotLocation({
    required this.address,
    required this.latitude,
    required this.longitude,
  });

  factory SpotLocation.fromMap(Map<String, dynamic> map) {
    return SpotLocation(
      address: SpotAddress.fromMap(Map<String, dynamic>.from(map['address'] ?? {})),
      latitude: (map['latitude'] ?? 0).toDouble(),
      longitude: (map['longitude'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() => {
        'address': address.toMap(),
        'latitude': latitude,
        'longitude': longitude,
      };
}

class SpotPricing {
  final double hourlyRate;
  final double? dailyRate;
  final double? weeklyRate;
  final double? minimumCharge;

  const SpotPricing({
    required this.hourlyRate,
    this.dailyRate,
    this.weeklyRate,
    this.minimumCharge,
  });

  factory SpotPricing.fromMap(Map<String, dynamic> map) {
    return SpotPricing(
      hourlyRate: (map['hourlyRate'] ?? 0).toDouble(),
      dailyRate: map['dailyRate'] != null ? (map['dailyRate']).toDouble() : null,
      weeklyRate: map['weeklyRate'] != null ? (map['weeklyRate']).toDouble() : null,
      minimumCharge: map['minimumCharge'] != null ? (map['minimumCharge']).toDouble() : null,
    );
  }

  Map<String, dynamic> toMap() => {
        'hourlyRate': hourlyRate,
        'dailyRate': dailyRate,
        'weeklyRate': weeklyRate,
        'minimumCharge': minimumCharge,
      };
}

class ParkingSpotModel {
  final String id;
  final String ownerId;
  final String title;
  final String? description;
  final String spotType;
  final List<String> vehicleTypes;
  final SpotLocation location;
  final SpotPricing pricing;
  final List<String> amenities;
  final List<String> images;
  final bool isActive;
  final String status;
  final double averageRating;
  final int totalReviews;
  final Map<String, dynamic>? availabilitySchedule;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ParkingSpotModel({
    required this.id,
    required this.ownerId,
    required this.title,
    this.description,
    required this.spotType,
    required this.vehicleTypes,
    required this.location,
    required this.pricing,
    required this.amenities,
    required this.images,
    required this.isActive,
    required this.status,
    required this.averageRating,
    required this.totalReviews,
    this.availabilitySchedule,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ParkingSpotModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ParkingSpotModel(
      id: doc.id,
      ownerId: data['ownerId'] ?? '',
      title: data['title'] ?? '',
      description: data['description'],
      spotType: data['spotType'] ?? '',
      vehicleTypes: List<String>.from(data['vehicleTypes'] ?? []),
      location: SpotLocation.fromMap(Map<String, dynamic>.from(data['location'] ?? {})),
      pricing: SpotPricing.fromMap(Map<String, dynamic>.from(data['pricing'] ?? {})),
      amenities: List<String>.from(data['amenities'] ?? []),
      images: List<String>.from(data['images'] ?? []),
      isActive: data['isActive'] ?? false,
      status: data['status'] ?? 'active',
      averageRating: (data['averageRating'] ?? 0).toDouble(),
      totalReviews: data['totalReviews'] ?? 0,
      availabilitySchedule: data['availabilitySchedule'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'ownerId': ownerId,
        'title': title,
        'description': description,
        'spotType': spotType,
        'vehicleTypes': vehicleTypes,
        'location': location.toMap(),
        'pricing': pricing.toMap(),
        'amenities': amenities,
        'images': images,
        'isActive': isActive,
        'status': status,
        'averageRating': averageRating,
        'totalReviews': totalReviews,
        'availabilitySchedule': availabilitySchedule,
        'createdAt': Timestamp.fromDate(createdAt),
        'updatedAt': Timestamp.fromDate(updatedAt),
      };

  ParkingSpotModel copyWith({
    String? id,
    String? ownerId,
    String? title,
    String? description,
    String? spotType,
    List<String>? vehicleTypes,
    SpotLocation? location,
    SpotPricing? pricing,
    List<String>? amenities,
    List<String>? images,
    bool? isActive,
    String? status,
    double? averageRating,
    int? totalReviews,
    Map<String, dynamic>? availabilitySchedule,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ParkingSpotModel(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      title: title ?? this.title,
      description: description ?? this.description,
      spotType: spotType ?? this.spotType,
      vehicleTypes: vehicleTypes ?? this.vehicleTypes,
      location: location ?? this.location,
      pricing: pricing ?? this.pricing,
      amenities: amenities ?? this.amenities,
      images: images ?? this.images,
      isActive: isActive ?? this.isActive,
      status: status ?? this.status,
      averageRating: averageRating ?? this.averageRating,
      totalReviews: totalReviews ?? this.totalReviews,
      availabilitySchedule: availabilitySchedule ?? this.availabilitySchedule,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
