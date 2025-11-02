import 'package:flutter/material.dart';
import 'package:palmers/core/extensions/navigation_extension.dart';
import '../../../../core/extensions/context_extension.dart';

class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Admin Dashboard'),
        centerTitle: false,
        actions: [
          // IconButton(
          //   icon: const Icon(Icons.notifications_outlined),
          //   onPressed: () {
          //     context.showWarningSnackBar('Fitur notifikasi segera hadir');
          //   },
          // ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              margin: const EdgeInsets.all(16),
              height: 160,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  colors: [
                    context.colorScheme.secondary,
                    context.colorScheme.secondaryContainer,
                  ],
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.admin_panel_settings,
                      size: 48,
                      color: context.colorScheme.onSecondary,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Admin Panel',
                      style: context.textTheme.headlineSmall?.copyWith(
                        color: context.colorScheme.onSecondary,
                      ),
                    ),
                    Text(
                      'Selamat datang, Administrator',
                      style: context.textTheme.bodyMedium?.copyWith(
                        color: context.colorScheme.onSecondary.withOpacity(0.8),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text('Menu Admin', style: context.textTheme.titleLarge),
            ),
            const SizedBox(height: 12),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _buildAdminMenuCard(
                          context: context,
                          icon: Icons.inventory,
                          title: 'Produk',
                          subtitle: 'Kelola semua produk',
                          onTap: () {
                            context.goToAdminProducts();
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildAdminMenuCard(
                          context: context,
                          icon: Icons.category,
                          title: 'Kategori',
                          subtitle: 'Kelola semua kategori',
                          onTap: () {
                            context.goToAdminCategories();
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: _buildAdminMenuCard(
                          context: context,
                          icon: Icons.shopping_cart,
                          title: 'Pesanan',
                          subtitle: 'Kelola pesanan customer',
                          onTap: () {
                            context.goToAdminOrders();
                          },
                        ),
                      ),
                      // const SizedBox(width: 12),
                      // Expanded(
                      //   child: _buildAdminMenuCard(
                      //     context: context,
                      //     icon: Icons.receipt_long,
                      //     title: 'Transaksi',
                      //     subtitle: 'Laporan transaksi',
                      //     onTap: () {
                      //       context.goToAdminTransactions();
                      //     },
                      //   ),
                      // ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdminMenuCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 32, color: context.colorScheme.primary),
              const SizedBox(height: 12),
              Text(
                title,
                style: context.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: context.textTheme.bodySmall?.copyWith(
                  color: context.colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required BuildContext context,
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, size: 24, color: color),
            const SizedBox(height: 8),
            Text(
              value,
              style: context.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: context.textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
