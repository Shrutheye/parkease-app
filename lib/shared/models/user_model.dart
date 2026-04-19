import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/enums/user_role.dart';

/// User data model for Firestore serialization.
class UserModel {
  final String uid;
  final String email;
  final String displayName;
  final String phoneNumber;
  final String photoURL;
  final UserRole role;
  final bool isVerified;
  final BankAccount? bankAccount;
  final String fcmToken;
  final DateTime createdAt;
  final DateTime updatedAt;
  final double rating;
  final int totalRatings;
  final List<String> vehicles;

  const UserModel({
    required this.uid,
    required this.email,
    required this.displayName,
    this.phoneNumber = '',
    this.photoURL = '',
    required this.role,
    this.isVerified = false,
    this.bankAccount,
    this.fcmToken = '',
    required this.createdAt,
    required this.updatedAt,
    this.rating = 0.0,
    this.totalRatings = 0,
    this.vehicles = const [],
  });

  /// Creates a UserModel from a Firestore document snapshot.
  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      uid: data['uid'] as String? ?? doc.id,
      email: data['email'] as String? ?? '',
      displayName: data['displayName'] as String? ?? '',
      phoneNumber: data['phoneNumber'] as String? ?? '',
      photoURL: data['photoURL'] as String? ?? '',
      role: UserRole.fromString(data['role'] as String? ?? 'driver'),
      isVerified: data['isVerified'] as bool? ?? false,
      bankAccount: data['bankAccount'] != null
          ? BankAccount.fromMap(data['bankAccount'] as Map<String, dynamic>)
          : null,
      fcmToken: data['fcmToken'] as String? ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      rating: (data['rating'] as num?)?.toDouble() ?? 0.0,
      totalRatings: data['totalRatings'] as int? ?? 0,
      vehicles: (data['vehicles'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
    );
  }

  /// Converts this model to a Firestore-compatible map.
  Map<String, dynamic> toFirestore() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'phoneNumber': phoneNumber,
      'photoURL': photoURL,
      'role': role.value,
      'isVerified': isVerified,
      if (bankAccount != null) 'bankAccount': bankAccount!.toMap(),
      'fcmToken': fcmToken,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'rating': rating,
      'totalRatings': totalRatings,
      'vehicles': vehicles,
    };
  }

  /// Creates a copy with optional field overrides.
  UserModel copyWith({
    String? uid,
    String? email,
    String? displayName,
    String? phoneNumber,
    String? photoURL,
    UserRole? role,
    bool? isVerified,
    BankAccount? bankAccount,
    String? fcmToken,
    DateTime? createdAt,
    DateTime? updatedAt,
    double? rating,
    int? totalRatings,
    List<String>? vehicles,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      photoURL: photoURL ?? this.photoURL,
      role: role ?? this.role,
      isVerified: isVerified ?? this.isVerified,
      bankAccount: bankAccount ?? this.bankAccount,
      fcmToken: fcmToken ?? this.fcmToken,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rating: rating ?? this.rating,
      totalRatings: totalRatings ?? this.totalRatings,
      vehicles: vehicles ?? this.vehicles,
    );
  }
}

/// Bank account details for owner payouts.
class BankAccount {
  final String accountNumber;
  final String ifscCode;
  final String bankName;

  const BankAccount({
    required this.accountNumber,
    required this.ifscCode,
    required this.bankName,
  });

  factory BankAccount.fromMap(Map<String, dynamic> map) {
    return BankAccount(
      accountNumber: map['accountNumber'] as String? ?? '',
      ifscCode: map['ifscCode'] as String? ?? '',
      bankName: map['bankName'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'accountNumber': accountNumber,
      'ifscCode': ifscCode,
      'bankName': bankName,
    };
  }
}
