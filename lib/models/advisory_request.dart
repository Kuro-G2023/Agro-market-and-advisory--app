import 'package:cloud_firestore/cloud_firestore.dart';

class AdvisoryRequest {
  final String id;
  final String question;
  final String userId;
  final String username;
  final String? response;
  final String? advisorId;
  final String status;
  final Timestamp? createdAt;
  final Timestamp? respondedAt;

  AdvisoryRequest({
    required this.id,
    required this.question,
    required this.userId,
    required this.username,
    this.response,
    this.advisorId,
    required this.status,
    this.createdAt,
    this.respondedAt,
  });

  factory AdvisoryRequest.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AdvisoryRequest(
      id: doc.id,
      question: data['question'] ?? '',
      userId: data['userId'] ?? '',
      username: data['username'] ?? '',
      response: data['response'],
      advisorId: data['advisorId'],
      status: data['status'] ?? 'pending',
      createdAt: data['createdAt'],
      respondedAt: data['respondedAt'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'question': question,
      'userId': userId,
      'username': username,
      'response': response,
      'advisorId': advisorId,
      'status': status,
      'createdAt': createdAt ?? FieldValue.serverTimestamp(),
      'respondedAt': respondedAt,
    };
  }
}
