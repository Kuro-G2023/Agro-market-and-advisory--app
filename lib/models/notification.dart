import 'package:cloud_firestore/cloud_firestore.dart';

class AppNotification {
  final String id;
  final String title;
  final String body;
  final String recipientId;
  final String? productId;
  final String? requestId;
  final Timestamp? createdAt;

  AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.recipientId,
    this.productId,
    this.requestId,
    this.createdAt,
  });

  factory AppNotification.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AppNotification(
      id: doc.id,
      title: data['title'] ?? '',
      body: data['body'] ?? '',
      recipientId: data['recipientId'] ?? '',
      productId: data['productId'],
      requestId: data['requestId'],
      createdAt: data['createdAt'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'body': body,
      'recipientId': recipientId,
      'productId': productId,
      'requestId': requestId,
      'createdAt': createdAt ?? FieldValue.serverTimestamp(),
    };
  }
}
