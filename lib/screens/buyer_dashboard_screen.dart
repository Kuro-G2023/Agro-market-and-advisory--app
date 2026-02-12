import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../providers/auth_provider.dart' as app;
import '../providers/notification_provider.dart';
import '../routes/routes.dart';
import '../models/product.dart';

class BuyerDashboardScreen extends StatelessWidget {
  const BuyerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<app.AuthProvider>(context);
    final notificationProvider = Provider.of<NotificationProvider>(context);

    if (!authProvider.isAuthenticated) {
      return const Scaffold(
        body: Center(child: Text('Please log in to access the dashboard')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Buyer Dashboard - ${authProvider.userProfile!.username}'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Your Interested Products',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () => Navigator.pushNamed(context, AppRoutes.market),
              child: const Text('Browse Market'),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: Builder(
                builder: (context) {
                  final notifications = notificationProvider.notifications;
                  if (notificationProvider.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final interestedNotifications = notifications
                      .where((n) => n.productId != null)
                      .toList();
                  if (interestedNotifications.isEmpty) {
                    return const Text('No interested products.');
                  }
                  return ListView.builder(
                    itemCount: interestedNotifications.length,
                    itemBuilder: (context, index) {
                      final notification = interestedNotifications[index];
                      return Card(
                        child: ListTile(
                          title: Text(notification.title),
                          subtitle: Text(notification.body),
                          onTap: notification.productId != null
                              ? () async {
                                  final doc = await FirebaseFirestore.instance
                                      .collection('products')
                                      .doc(notification.productId!)
                                      .get();
                                  if (doc.exists && context.mounted) {
                                    final product = Product.fromFirestore(doc);
                                    Navigator.pushNamed(
                                      context,
                                      AppRoutes.cropDetail,
                                      arguments: product,
                                    );
                                  }
                                }
                              : null,
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
