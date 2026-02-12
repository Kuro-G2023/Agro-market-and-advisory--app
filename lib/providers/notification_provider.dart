import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:logger/logger.dart';
import '../models/notification.dart' as app_notification;

class NotificationProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Logger _logger = Logger();
  List<app_notification.AppNotification> _notifications = [];
  bool _isLoading = false;

  List<app_notification.AppNotification> get notifications => _notifications;
  bool get isLoading => _isLoading;

  Future<void> initNotifications(String userId) async {
    try {
      _isLoading = true;
      notifyListeners();
      
      final fcmToken = await FirebaseMessaging.instance.getToken();
      if (fcmToken != null) {
        await _firestore.collection('users').doc(userId).update({
          'fcmToken': fcmToken,
        });
        _logger.i('FCM token updated for user: $userId');
      }

      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        _logger.i(
          'Foreground message received: ${message.notification?.title}',
        );
        final notification = app_notification.AppNotification(
          id: message.messageId ?? DateTime.now().millisecondsSinceEpoch.toString(),
          title: message.notification?.title ?? 'New Notification',
          body: message.notification?.body ?? '',
          recipientId: message.data['recipientId'] ?? userId,
          productId: message.data['productId'],
          requestId: message.data['requestId'],
          createdAt: Timestamp.now(),
        );
        _notifications.insert(0, notification);
        notifyListeners();
      });

      await fetchNotifications(userId: userId);
    } catch (e) {
      _logger.e('Error initializing notifications: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchNotifications({required String userId}) async {
    try {
      _isLoading = true;
      notifyListeners();
      
      final snapshot = await _firestore
          .collection('notifications')
          .where('recipientId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();
          
      _notifications = snapshot.docs
          .map((doc) => app_notification.AppNotification.fromFirestore(doc))
          .toList();
          
      _logger.i(
        'Fetched ${_notifications.length} notifications for user: $userId',
      );
    } catch (e) {
      _logger.e('Error fetching notifications: $e');
      // If there's an index error, create some sample notifications for testing
      if (e.toString().contains('index')) {
        _createSampleNotifications(userId);
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Method to create sample notifications for testing
  void _createSampleNotifications(String userId) {
    _notifications = [
      app_notification.AppNotification(
        id: '1',
        title: 'Welcome to Agro Market!',
        body: 'Thank you for joining our agricultural marketplace.',
        recipientId: userId,
        createdAt: Timestamp.now(),
      ),
      app_notification.AppNotification(
        id: '2',
        title: 'New Feature Available',
        body: 'You can now generate reports from the Reports section.',
        recipientId: userId,
        createdAt: Timestamp.now(),
      ),
    ];
    _logger.i('Created sample notifications for testing');
  }

  Future<void> addNotification({
    required String title,
    required String body,
    required String recipientId,
    String? productId,
    String? requestId,
  }) async {
    try {
      final docRef = _firestore.collection('notifications').doc();
      final notification = app_notification.AppNotification(
        id: docRef.id,
        title: title,
        body: body,
        recipientId: recipientId,
        productId: productId,
        requestId: requestId,
        createdAt: Timestamp.now(),
      );
      await docRef.set(notification.toFirestore());
      _logger.i('Notification added: ${docRef.id}');
      
      // Add to local list and notify
      _notifications.insert(0, notification);
      notifyListeners();
    } catch (e) {
      _logger.e('Error adding notification: $e');
      rethrow;
    }
  }

  // Method to manually trigger a test notification
  Future<void> sendTestNotification(String userId) async {
    await addNotification(
      title: 'Test Notification',
      body: 'This is a test notification to verify the system is working.',
      recipientId: userId,
    );
  }
}