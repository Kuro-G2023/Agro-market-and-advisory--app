import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfile {
  final String id;
  final String name;
  final String email;
  final String role;
  final String? phone;
  final String? location;
  final String? username;
  final String? phoneNumber;
  final String? address;
  final String? accountType;
  final bool? isAdvisor;
  final String? fcmToken;
  final Timestamp? createdAt;

  UserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.phone,
    this.location,
    this.username,
    this.phoneNumber,
    this.address,
    this.accountType,
    this.isAdvisor,
    this.fcmToken,
    this.createdAt,
  });

  // Add these getter methods
  bool get isFarmer => role == 'farmer' || accountType == 'Farmer';
  bool get isBuyer => role == 'buyer' || accountType == 'Buyer';
  bool get isAdvisorRole => isAdvisor ?? false;

  factory UserProfile.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserProfile(
      id: doc.id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      role: data['role'] ?? '',
      phone: data['phone'],
      location: data['location'],
      username: data['username'],
      phoneNumber: data['phoneNumber'],
      address: data['address'],
      accountType: data['accountType'],
      isAdvisor: data['isAdvisor'],
      fcmToken: data['fcmToken'],
      createdAt: data['createdAt'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'role': role,
      'phone': phone,
      'location': location,
      'username': username,
      'phoneNumber': phoneNumber,
      'address': address,
      'accountType': accountType,
      'isAdvisor': isAdvisor,
      'fcmToken': fcmToken,
      'createdAt': createdAt ?? FieldValue.serverTimestamp(),
    };
  }

  // Add toFirestore method for compatibility
  Map<String, dynamic> toFirestore() => toMap();
}
