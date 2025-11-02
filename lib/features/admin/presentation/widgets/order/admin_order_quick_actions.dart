import 'package:flutter/material.dart';
import 'package:palmers/core/extensions/context_extension.dart';
import 'package:palmers/features/orders/domain/entities/order_entity.dart';

class AdminOrderQuickActions extends StatelessWidget {
  final OrderEntity order;
  final Function(String) onStatusUpdate;
  final VoidCallback onViewDetail;

  const AdminOrderQuickActions({
    super.key,
    required this.order,
    required this.onStatusUpdate,
    required this.onViewDetail,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.colorScheme.outline.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          // View detail button
          Expanded(
            child: OutlinedButton.icon(
              onPressed: onViewDetail,
              icon: const Icon(Icons.visibility_outlined, size: 18),
              label: const Text('Lihat Detail'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Quick status actions
          ..._buildQuickStatusActions(context),
        ],
      ),
    );
  }

  List<Widget> _buildQuickStatusActions(BuildContext context) {
    final actions = <Widget>[];

    switch (order.status.value) {
      case 'pending':
        actions.addAll([
          _buildQuickActionButton(
            context,
            label: 'Konfirmasi',
            icon: Icons.check,
            color: Colors.green,
            onPressed: () => onStatusUpdate('paid'),
          ),
          const SizedBox(width: 8),
          _buildQuickActionButton(
            context,
            label: 'Batalkan',
            icon: Icons.close,
            color: Colors.red,
            onPressed: () => onStatusUpdate('cancelled'),
          ),
        ]);
        break;

      case 'paid':
        actions.add(
          _buildQuickActionButton(
            context,
            label: 'Proses',
            icon: Icons.play_arrow,
            color: Colors.blue,
            onPressed: () => onStatusUpdate('processing'),
          ),
        );
        break;

      case 'processing':
      case 'processing':
        actions.add(
          _buildQuickActionButton(
            context,
            label: 'Kirim',
            icon: Icons.local_shipping,
            color: Colors.purple,
            onPressed: () => onStatusUpdate('shipped'),
          ),
        );
        break;

      case 'shipped':
        actions.add(
          _buildQuickActionButton(
            context,
            label: 'Selesai',
            icon: Icons.check_circle,
            color: Colors.green,
            onPressed: () => onStatusUpdate('delivered'),
          ),
        );
        break;
    }

    return actions;
  }

  Widget _buildQuickActionButton(
    BuildContext context, {
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return FilledButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 16),
      label: Text(label),
      style: FilledButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        minimumSize: const Size(0, 36),
      ),
    );
  }
}
