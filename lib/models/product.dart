import 'package:cloud_firestore/cloud_firestore.dart';

class Product {
  final String id;
  final String productName;
  final double price;
  final String unit;
  final String description;
  final String imageUrl;
  final String category;
  final String farmerId;
  final String farmerUsername;
  final Timestamp? createdAt;

  Product({
    required this.id,
    required this.productName,
    required this.price,
    required this.unit,
    required this.description,
    required this.imageUrl,
    required this.category,
    required this.farmerId,
    required this.farmerUsername,
    this.createdAt,
  });

  factory Product.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Product(
      id: doc.id,
      productName: data['productName'] ?? '',
      price: (data['price'] as num?)?.toDouble() ?? 0.0,
      unit: data['unit'] ?? '',
      description: data['description'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      category: data['category'] ?? '',
      farmerId: data['farmerId'] ?? '',
      farmerUsername: data['farmerUsername'] ?? '',
      createdAt: data['createdAt'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'productName': productName,
      'price': price,
      'unit': unit,
      'description': description,
      'imageUrl': imageUrl,
      'category': category,
      'farmerId': farmerId,
      'farmerUsername': farmerUsername,
      'createdAt': createdAt ?? FieldValue.serverTimestamp(),
    };
  }
}
