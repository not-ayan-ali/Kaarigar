import 'package:cloud_firestore/cloud_firestore.dart';

class Offer {
  final String id;
  final String workerId;
  final double offeredPrice;
  final String note;
  final String status; // "pending", "accepted", "rejected"
  final Timestamp createdAt;

  Offer({
    required this.id,
    required this.workerId,
    required this.offeredPrice,
    required this.note,
    required this.status,
    required this.createdAt,
  });

  factory Offer.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Offer(
      id: doc.id,
      workerId: data['workerId'] ?? '',
      offeredPrice: (data['offeredPrice'] ?? 0).toDouble(),
      note: data['note'] ?? '',
      status: data['status'] ?? 'pending',
      createdAt: data['createdAt'] ?? Timestamp.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'workerId': workerId,
      'offeredPrice': offeredPrice,
      'note': note,
      'status': status,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}
