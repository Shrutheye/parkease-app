import 'package:cloud_firestore/cloud_firestore.dart';

enum BookingStatus { pending, confirmed, active, completed, cancelled }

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
      status: BookingStatus.values.firstWhere(
        (e) => e.name == (data['status'] ?? 'pending'),
        orElse: () => BookingStatus.pending,
      ),
      paymentId: data['paymentId'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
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
      'status': status.name,
      'paymentId': paymentId,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
