import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../providers/auth_provider.dart' as app;
import '../providers/product_provider.dart';
import '../routes/routes.dart';
import '../models/product.dart';

class FarmerDashboardScreen extends StatefulWidget {
  const FarmerDashboardScreen({super.key});

  @override
  FarmerDashboardScreenState createState() => FarmerDashboardScreenState();
}

class FarmerDashboardScreenState extends State<FarmerDashboardScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _unitController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  String _category = 'crop';
  XFile? _image;

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() => _image = image);
    }
  }

  Future<void> _addProduct(BuildContext context) async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = Provider.of<app.AuthProvider>(context, listen: false);
    final productProvider = Provider.of<ProductProvider>(
      context,
      listen: false,
    );

    try {
      String? imageUrl;
      if (_image != null) {
        imageUrl = await productProvider.uploadImage(
          _image!,
          authProvider.userId!,
        );
      }
      final product = Product(
        id: '',
        productName: _nameController.text.trim(),
        price: double.parse(_priceController.text.trim()),
        unit: _unitController.text.trim(),
        description: _descriptionController.text.trim(),
        imageUrl: imageUrl ?? '',
        category: _category,
        farmerId: authProvider.userId!,
        farmerUsername:
            authProvider.userProfile!.username ??
            'Unknown Farmer', // FIX: Provide default
        createdAt: null,
      );
      await productProvider.addProduct(product);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Product added successfully!'),
          backgroundColor: Colors.green,
        ),
      );
      _nameController.clear();
      _priceController.clear();
      _unitController.clear();
      _descriptionController.clear();
      setState(() => _image = null);
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error adding product: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _unitController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<app.AuthProvider>(context);
    final productProvider = Provider.of<ProductProvider>(context);

    if (!authProvider.isAuthenticated) {
      return const Scaffold(
        body: Center(child: Text('Please log in to access the dashboard')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Farmer Dashboard - ${authProvider.userProfile!.username ?? 'User'}',
        ), // FIX: Provide default
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Add New Product',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Product Name',
                      prefixIcon: Icon(Icons.label),
                    ),
                    validator: (value) => value == null || value.isEmpty
                        ? 'Product name is required'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _priceController,
                    decoration: const InputDecoration(
                      labelText: 'Price',
                      prefixIcon: Icon(Icons.attach_money),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Price is required';
                      }
                      if (double.tryParse(value) == null ||
                          double.parse(value) <= 0) {
                        return 'Enter a valid price';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _unitController,
                    decoration: const InputDecoration(
                      labelText: 'Unit (e.g., kg)',
                      prefixIcon: Icon(Icons.scale),
                    ),
                    validator: (value) => value == null || value.isEmpty
                        ? 'Unit is required'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _descriptionController,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      prefixIcon: Icon(Icons.description),
                    ),
                    maxLines: 3,
                    validator: (value) => value == null || value.isEmpty
                        ? 'Description is required'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: _category,
                    decoration: const InputDecoration(
                      labelText: 'Category',
                      prefixIcon: Icon(Icons.category),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'crop', child: Text('Crop')),
                      DropdownMenuItem(
                        value: 'poultry',
                        child: Text('Poultry'),
                      ),
                      DropdownMenuItem(value: 'dairy', child: Text('Dairy')),
                    ],
                    onChanged: (value) => setState(() => _category = value!),
                    validator: (value) => value == null || value.isEmpty
                        ? 'Please select a category'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _image == null
                              ? 'No image selected'
                              : 'Image selected',
                        ),
                      ),
                      ElevatedButton(
                        onPressed: _pickImage,
                        child: const Text('Pick Image'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  productProvider.isLoading
                      ? const CircularProgressIndicator()
                      : ElevatedButton(
                          onPressed: () => _addProduct(context),
                          child: const Text('Add Product'),
                        ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            Text(
              'Your Products',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            StreamBuilder<List<Product>>(
              stream: productProvider.getFarmerProducts(authProvider.userId!),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Text('Error: ${snapshot.error}');
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.data!.isEmpty) {
                  return const Text('No products added yet');
                }
                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: snapshot.data!.length,
                  itemBuilder: (context, index) {
                    final product = snapshot.data![index];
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
                          '\$${product.price.toStringAsFixed(2)} / ${product.unit}',
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () async {
                            await productProvider.deleteProduct(product.id);
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Product deleted successfully!'),
                              ),
                            );
                          },
                        ),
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
          ],
        ),
      ),
    );
  }
}
