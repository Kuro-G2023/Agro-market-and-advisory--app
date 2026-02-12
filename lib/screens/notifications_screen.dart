import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart'; // ADD THIS IMPORT
import '../providers/auth_provider.dart' as app;
import '../providers/notification_provider.dart';
import '../routes/routes.dart';
import '../models/product.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  NotificationsScreenState createState() => NotificationsScreenState();
}

class NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = Provider.of<app.AuthProvider>(
        context,
        listen: false,
      );
      if (authProvider.isAuthenticated && authProvider.userId != null) {
        Provider.of<NotificationProvider>(
          context,
          listen: false,
        ).fetchNotifications(userId: authProvider.userId!);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<app.AuthProvider>(context);
    final notificationProvider = Provider.of<NotificationProvider>(context);

    if (!authProvider.isAuthenticated) {
      return const Scaffold(
        body: Center(child: Text('Please log in to view notifications')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: notificationProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : notificationProvider.notifications.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.notifications_none, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No notifications available',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: () async {
                if (authProvider.userId != null) {
                  await notificationProvider.fetchNotifications(
                    userId: authProvider.userId!,
                  );
                }
              },
              child: ListView.builder(
                padding: const EdgeInsets.all(16.0),
                itemCount: notificationProvider.notifications.length,
                itemBuilder: (context, index) {
                  final notification =
                      notificationProvider.notifications[index];
                  final isProductNotification = notification.productId != null;
                  final isRequestNotification = notification.requestId != null;

                  return Card(
                    elevation: 2,
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: const Icon(
                        Icons.notifications,
                        color: Colors.blue,
                      ),
                      title: Text(
                        notification.title,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(notification.body),
                          if (notification.createdAt != null)
                            Text(
                              _formatDate(notification.createdAt!),
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                        ],
                      ),
                      onTap: () async {
                        if (isProductNotification) {
                          final productDoc = await FirebaseFirestore.instance
                              .collection('products')
                              .doc(notification.productId)
                              .get();
                          if (productDoc.exists && context.mounted) {
                            final product = Product.fromFirestore(productDoc);
                            Navigator.pushNamed(
                              context,
                              AppRoutes.cropDetail,
                              arguments: product,
                            );
                          }
                        } else if (isRequestNotification) {
                          // Check if user has advisor role
                          final userProfile = authProvider.userProfile;
                          final isAdvisor = userProfile?.isAdvisorRole ?? false;
                          if (isAdvisor && context.mounted) {
                            Navigator.pushNamed(context, AppRoutes.advisory);
                          }
                        }
                      },
                    ),
                  );
                },
              ),
            ),
    );
  }

  String _formatDate(Timestamp timestamp) {
    final date = timestamp.toDate();
    return DateFormat('MMM dd, yyyy - HH:mm').format(date);
  }
}
