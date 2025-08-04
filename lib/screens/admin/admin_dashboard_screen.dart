import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../widgets/app_header.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    if (!authService.isAdmin) {
      return const Scaffold(
        body: Center(child: Text('Access Denied')),
      );
    }

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: Column(
        children: [
          const AppHeader(title: 'Admin Dashboard'),
          Expanded(
            child: GridView.count(
              padding: const EdgeInsets.all(16),
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              children: [
                _buildDashboardCard(
                  context,
                  'User Management',
                  Icons.people,
                  () => Navigator.pushNamed(context, '/admin/users'),
                ),
                _buildDashboardCard(
                  context,
                  'Picker Management',
                  Icons.delivery_dining,
                  () => Navigator.pushNamed(context, '/admin/pickers'),
                ),
                _buildDashboardCard(
                  context,
                  'Recycling Stats',
                  Icons.bar_chart,
                  () => Navigator.pushNamed(context, '/admin/stats'),
                ),
                _buildDashboardCard(
                  context,
                  'System Settings',
                  Icons.settings,
                  () => Navigator.pushNamed(context, '/admin/settings'),
                ),
                _buildDashboardCard(
                  context,
                  'Reports',
                  Icons.assessment,
                  () => Navigator.pushNamed(context, '/admin/reports'),
                ),
                _buildDashboardCard(
                  context,
                  'Item Types',
                  Icons.category,
                  () => Navigator.pushNamed(context, '/admin/item-types'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDashboardCard(
    BuildContext context,
    String title,
    IconData icon,
    VoidCallback onTap,
  ) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 48,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
} 