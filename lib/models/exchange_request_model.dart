import 'package:cloud_firestore/cloud_firestore.dart';

class ExchangeRequestModel {
  final String? id;
  final String postId;
  final String fromUserId;
  final String toUserId;
  final String pesan;
  final String status; // "pending", "approved", "rejected"
  final DateTime createdAt;

  ExchangeRequestModel({
    this.id,
    required this.postId,
    required this.fromUserId,
    required this.toUserId,
    required this.pesan,
    this.status = 'pending',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'postId': postId,
      'fromUserId': fromUserId,
      'toUserId': toUserId,
      'pesan': pesan,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory ExchangeRequestModel.fromMap(String id, Map<String, dynamic> map) {
    return ExchangeRequestModel(
      id: id,
      postId: map['postId'] ?? '',
      fromUserId: map['fromUserId'] ?? '',
      toUserId: map['toUserId'] ?? '',
      pesan: map['pesan'] ?? '',
      status: map['status'] ?? 'pending',
      createdAt: (map['createdAt'] as Timestamp).toDate(),
    );
  }
}