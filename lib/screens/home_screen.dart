import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../routes/routes.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  // Check if current user is admin (main user)
  bool _isAdminUser(AuthProvider authProvider) {
    final userEmail = (authProvider.userProfile?.email ?? '').toLowerCase();
    final userId = authProvider.userId ?? '';
    return userEmail == 'kurogatare@gmail.com' ||
        userId == 'sYS5dNT3ISWYob8G1PMnzhRNHmm2';
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    if (authProvider.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final username = authProvider.userProfile?.username ?? 'Guest';
    final isAuthenticated = authProvider.isAuthenticated;
    final accountType = (authProvider.accountType ?? '').toLowerCase();
    final isAdmin = _isAdminUser(authProvider);

    debugPrint('Current user role: $accountType');
    debugPrint('Is admin user: $isAdmin');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Agro Market & Advisory'),
        actions: isAuthenticated
            ? [
                IconButton(
                  icon: const Icon(Icons.logout),
                  onPressed: () async {
                    try {
                      await authProvider.signOut();
                      if (!context.mounted) return;
                      Navigator.pushReplacementNamed(context, AppRoutes.login);
                    } catch (e) {
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Sign out failed: $e')),
                      );
                    }
                  },
                ),
              ]
            : null,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome, $username!',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Enhancing agriculture business marketing and providing expert advice to farmers in need.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 24),
            if (!isAuthenticated)
              Center(
                child: Column(
                  children: [
                    ElevatedButton(
                      onPressed: () =>
                          Navigator.pushNamed(context, AppRoutes.login),
                      child: const Text('Login'),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () =>
                          Navigator.pushNamed(context, AppRoutes.register),
                      child: const Text('Register'),
                    ),
                  ],
                ),
              )
            else
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  _buildFeatureCard(
                    context,
                    icon: Icons.store,
                    title: 'Market',
                    onTap: () => Navigator.pushNamed(context, AppRoutes.market),
                  ),
                  _buildFeatureCard(
                    context,
                    icon: Icons.question_answer,
                    title: 'Advisory',
                    onTap: () =>
                        Navigator.pushNamed(context, AppRoutes.advisory),
                  ),
                  _buildFeatureCard(
                    context,
                    icon: Icons.notifications,
                    title: 'Notifications',
                    onTap: () =>
                        Navigator.pushNamed(context, AppRoutes.notifications),
                  ),

                  // REPORTS CARD - Only for admin users
                  if (isAdmin)
                    _buildFeatureCard(
                      context,
                      icon: Icons.analytics,
                      title: 'Generate Reports',
                      onTap: () =>
                          Navigator.pushNamed(context, AppRoutes.reports),
                    ),

                  if (accountType == 'farmer')
                    _buildFeatureCard(
                      context,
                      icon: Icons.agriculture,
                      title: 'Farmer Dashboard',
                      onTap: () => Navigator.pushNamed(
                        context,
                        AppRoutes.farmerDashboard,
                      ),
                    ),

                  if (accountType == 'buyer')
                    _buildFeatureCard(
                      context,
                      icon: Icons.shopping_cart,
                      title: 'Buyer Dashboard',
                      onTap: () => Navigator.pushNamed(
                        context,
                        AppRoutes.buyerDashboard,
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          width: 150,
          height: 150,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 48, color: Colors.green),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.brown,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
