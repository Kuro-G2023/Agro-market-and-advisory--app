import 'package:flutter/material.dart';
import '../models/product.dart';
import '../routes/routes.dart';

class CropSearchDelegate extends SearchDelegate {
  final List<Product> products;

  CropSearchDelegate(this.products);

  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = '';
        },
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, null);
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    final results = products
        .where((product) =>
            product.productName.toLowerCase().contains(query.toLowerCase()))
        .toList();

    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (context, index) {
        final product = results[index];
        return ListTile(
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              product.imageUrl,
              width: 60,
              height: 60,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Image.asset(
                product.category == 'crop'
                    ? 'assets/crop_placeholder.jpg'
                    : 'assets/poultry_placeholder.jpg',
                width: 60,
                height: 60,
                fit: BoxFit.cover,
              ),
            ),
          ),
          title: Text(product.productName,
              style: Theme.of(context).textTheme.titleMedium),
          subtitle: Text(
            '\$${product.price.toStringAsFixed(2)} / ${product.unit} (${product.category})',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          onTap: () {
            close(context, null);
            Navigator.pushNamed(
              context,
              AppRoutes.cropDetail,
              arguments: product.toFirestore()..['id'] = product.id,
            );
          },
        );
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    final suggestions = products
        .where((product) =>
            product.productName.toLowerCase().startsWith(query.toLowerCase()))
        .toList();

    return ListView.builder(
      itemCount: suggestions.length,
      itemBuilder: (context, index) {
        final product = suggestions[index];
        return ListTile(
          title: Text(product.productName),
          onTap: () {
            query = product.productName;
            showResults(context);
          },
        );
      },
    );
  }
}
