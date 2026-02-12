import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:logger/logger.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import 'notification_provider.dart';

class ProductProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Logger _logger = Logger();
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  void setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  Stream<List<Product>> getProducts() {
    return _firestore
        .collection('products')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => Product.fromFirestore(doc)).toList(),
        );
  }

  Stream<List<Product>> getFarmerProducts(String farmerId) {
    return _firestore
        .collection('products')
        .where('farmerId', isEqualTo: farmerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => Product.fromFirestore(doc)).toList(),
        );
  }

  Future<String?> uploadImage(XFile image, String userId) async {
    try {
      setLoading(true);
      final storageRef = FirebaseStorage.instance.ref().child(
        'product_images/$userId/${DateTime.now().millisecondsSinceEpoch}.jpg',
      );
      final uploadTask = storageRef.putData(await image.readAsBytes());
      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      _logger.e('Error uploading image: $e');
      return null;
    } finally {
      setLoading(false);
    }
  }

  Future<void> addProduct(Product product) async {
    try {
      setLoading(true);
      final docRef = _firestore.collection('products').doc();
      final newProduct = Product(
        id: docRef.id,
        productName: product.productName,
        price: product.price,
        unit: product.unit,
        description: product.description,
        imageUrl: product.imageUrl,
        category: product.category,
        farmerId: product.farmerId,
        farmerUsername: product.farmerUsername,
        createdAt: Timestamp.now(),
      );
      await docRef.set(newProduct.toFirestore());
      _logger.i('Product added: ${newProduct.id}');
    } catch (e) {
      _logger.e('Error adding product: $e');
      rethrow;
    } finally {
      setLoading(false);
    }
  }

  Future<void> expressInterest(
    Product product,
    String userId,
    String username,
    BuildContext context,
  ) async {
    if (!context.mounted) return;
    try {
      setLoading(true);
      final notificationProvider = Provider.of<NotificationProvider>(
        context,
        listen: false,
      );
      await notificationProvider.addNotification(
        title: 'New Interest in ${product.productName}',
        body: '$username has expressed interest in your product!',
        recipientId: product.farmerId,
        productId: product.id,
      );
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Interest expressed successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      _logger.e('Error expressing interest: $e');
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error expressing interest: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setLoading(false);
    }
  }

  Future<void> deleteProduct(String productId) async {
    try {
      setLoading(true);
      await _firestore.collection('products').doc(productId).delete();
      _logger.i('Product deleted: $productId');
    } catch (e) {
      _logger.e('Error deleting product: $e');
    } finally {
      setLoading(false);
    }
  }
}
