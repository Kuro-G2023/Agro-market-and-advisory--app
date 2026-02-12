import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart' as app;
import '../providers/product_provider.dart';
import '../routes/routes.dart';
import '../models/product.dart';

class MarketScreen extends StatefulWidget {
  const MarketScreen({super.key});

  @override
  MarketScreenState createState() => MarketScreenState();
}

class MarketScreenState extends State<MarketScreen> {
  String _selectedCategory = 'All';

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<app.AuthProvider>(context);
    final productProvider = Provider.of<ProductProvider>(context);

    if (!authProvider.isAuthenticated) {
      return const Scaffold(
        body: Center(child: Text('Please log in to access the market')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Market'),
        actions: [
          IconButton(
            icon: const Icon(Icons.home),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.home),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: DropdownButtonFormField<String>(
              value: _selectedCategory,
              decoration: const InputDecoration(
                labelText: 'Category',
                prefixIcon: Icon(Icons.category),
              ),
              items: const [
                DropdownMenuItem(value: 'All', child: Text('All')),
                DropdownMenuItem(value: 'crop', child: Text('Crop')),
                DropdownMenuItem(value: 'poultry', child: Text('Poultry')),
                DropdownMenuItem(value: 'dairy', child: Text('Dairy')),
              ],
              onChanged: (value) => setState(() => _selectedCategory = value!),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Product>>(
              stream: productProvider.getProducts(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final products = _selectedCategory == 'All'
                    ? snapshot.data!
                    : snapshot.data!
                          .where((p) => p.category == _selectedCategory)
                          .toList();
                if (products.isEmpty) {
                  return const Center(child: Text('No products available'));
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];
                    return Card(
                      child: ListTile(
                        leading: Image.network(
                          product.imageUrl.isNotEmpty
                              ? product.imageUrl
                              : 'https://via.placeholder.com/60',
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                          errorBuilder: (_, error, _) =>
                              const Icon(Icons.image_not_supported, size: 60),
                        ),
                        title: Text(product.productName),
                        subtitle: Text(
                          '\$${product.price.toStringAsFixed(2)} / ${product.unit}\nBy: ${product.farmerUsername}',
                        ),
                        trailing: authProvider.accountType == 'Buyer'
                            ? ElevatedButton(
                                onPressed: () => productProvider.expressInterest(
                                  product,
                                  authProvider.userId!,
                                  authProvider.userProfile!.username ??
                                      'Unknown User', // FIX: Provide default
                                  context,
                                ),
                                child: const Text('Confirm Interest'),
                              )
                            : null,
                        onTap: () => Navigator.pushNamed(
                          context,
                          AppRoutes.cropDetail,
                          arguments: product,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
