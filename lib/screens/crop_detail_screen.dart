import 'package:flutter/material.dart';
import '../models/product.dart';
import '../providers/auth_provider.dart' as app;
import '../providers/product_provider.dart';
import 'package:provider/provider.dart';

class CropDetailScreen extends StatelessWidget {
  const CropDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final product = ModalRoute.of(context)!.settings.arguments as Product;
    final authProvider = Provider.of<app.AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(title: Text(product.productName)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.all(Radius.circular(16)),
              child: Image.network(
                product.imageUrl.isNotEmpty
                    ? product.imageUrl
                    : 'https://via.placeholder.com/300',
                width: double.infinity,
                height: 200,
                fit: BoxFit.cover,
                errorBuilder: (_, error, _) =>
                    const Icon(Icons.image_not_supported, size: 200),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              product.productName,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              '\$${product.price.toStringAsFixed(2)} / ${product.unit}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text('By: ${product.farmerUsername}'),
            const SizedBox(height: 16),
            Text('Description', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(product.description),
            const SizedBox(height: 16),
            Text('Category: ${product.category}'),
            const SizedBox(height: 24),
            if (authProvider.accountType == 'Buyer')
              Center(
                child: ElevatedButton(
                  onPressed: () =>
                      Provider.of<ProductProvider>(
                        context,
                        listen: false,
                      ).expressInterest(
                        product,
                        authProvider.userId!,
                        authProvider.userProfile!.username ??
                            'Unknown User', // FIX: Provide default
                        context,
                      ),
                  child: const Text('Confirm Interest'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
