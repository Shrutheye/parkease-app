import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/enums/booking_status.dart';

class BookingModel {
  final String id;
  final String driverId;
  final String ownerId;
  final String spotId;
  final String spotName;
  final DateTime startTime;
  final DateTime endTime;
  final double totalAmount;
  final BookingStatus status;
  final String? paymentId;
  final DateTime createdAt;
  final DateTime updatedAt;

  BookingModel({
    required this.id,
    required this.driverId,
    required this.ownerId,
    required this.spotId,
    required this.spotName,
    required this.startTime,
    required this.endTime,
    required this.totalAmount,
    required this.status,
    this.paymentId,
    required this.createdAt,
    required this.updatedAt,
  });

  factory BookingModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return BookingModel(
      id: doc.id,
      driverId: data['driverId'] ?? '',
      ownerId: data['ownerId'] ?? '',
      spotId: data['spotId'] ?? '',
      spotName: data['spotName'] ?? '',
      startTime: (data['startTime'] as Timestamp).toDate(),
      endTime: (data['endTime'] as Timestamp).toDate(),
      totalAmount: (data['totalAmount'] ?? 0).toDouble(),
      status: BookingStatus.fromString(data['status'] ?? 'pending'),
      paymentId: data['paymentId'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'driverId': driverId,
      'ownerId': ownerId,
      'spotId': spotId,
      'spotName': spotName,
      'startTime': Timestamp.fromDate(startTime),
      'endTime': Timestamp.fromDate(endTime),
      'totalAmount': totalAmount,
      'status': status.value,
      'paymentId': paymentId,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  BookingModel copyWith({
    String? id,
    String? driverId,
    String? ownerId,
    String? spotId,
    String? spotName,
    DateTime? startTime,
    DateTime? endTime,
    double? totalAmount,
    BookingStatus? status,
    String? paymentId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return BookingModel(
      id: id ?? this.id,
      driverId: driverId ?? this.driverId,
      ownerId: ownerId ?? this.ownerId,
      spotId: spotId ?? this.spotId,
      spotName: spotName ?? this.spotName,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      totalAmount: totalAmount ?? this.totalAmount,
      status: status ?? this.status,
      paymentId: paymentId ?? this.paymentId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
