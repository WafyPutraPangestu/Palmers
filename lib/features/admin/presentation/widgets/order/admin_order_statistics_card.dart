import 'package:flutter/material.dart';
import 'package:palmers/core/extensions/context_extension.dart';
import 'package:intl/intl.dart';

class AdminOrderStatisticsCard extends StatelessWidget {
  final Map<String, dynamic> statistics;

  const AdminOrderStatisticsCard({super.key, required this.statistics});

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(locale: 'id', symbol: 'Rp ');

    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.colorScheme.outline.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: context.colorScheme.shadow.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.analytics, color: context.colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  'Statistik Pesanan',
                  style: context.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Revenue statistics
            if (statistics['revenue'] != null) ...[
              _buildStatisticSection(
                context,
                title: 'Pendapatan',
                icon: Icons.attach_money,
                color: Colors.green,
                items: [
                  _buildStatItem(
                    'Total Pendapatan',
                    currencyFormat.format(statistics['revenue']['total'] ?? 0),
                    Icons.monetization_on,
                  ),
                  _buildStatItem(
                    'Bulan Ini',
                    currencyFormat.format(
                      statistics['revenue']['this_month'] ?? 0,
                    ),
                    Icons.calendar_month,
                  ),
                  _buildStatItem(
                    'Hari Ini',
                    currencyFormat.format(statistics['revenue']['today'] ?? 0),
                    Icons.today,
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],

            // Order counts
            if (statistics['orders'] != null) ...[
              _buildStatisticSection(
                context,
                title: 'Jumlah Pesanan',
                icon: Icons.shopping_cart,
                color: Colors.blue,
                items: [
                  _buildStatItem(
                    'Total Pesanan',
                    '${statistics['orders']['total'] ?? 0}',
                    Icons.inventory,
                  ),
                  _buildStatItem(
                    'Pending',
                    '${statistics['orders']['pending'] ?? 0}',
                    Icons.pending,
                  ),
                  _buildStatItem(
                    'Selesai',
                    '${statistics['orders']['delivered'] ?? 0}',
                    Icons.check_circle,
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatisticSection(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    required List<Widget> items,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 8),
            Text(
              title,
              style: context.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...items,
      ],
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey.shade600),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
            ),
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
