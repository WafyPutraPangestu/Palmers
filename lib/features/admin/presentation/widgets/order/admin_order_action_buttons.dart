import 'package:flutter/material.dart';
import 'package:palmers/core/extensions/context_extension.dart';
import 'package:palmers/features/orders/domain/entities/order_entity.dart';

class AdminOrderActionButtons extends StatelessWidget {
  final OrderEntity order;
  final Function(String) onStatusUpdate;
  final VoidCallback onViewDetail;

  const AdminOrderActionButtons({
    super.key,
    required this.order,
    required this.onStatusUpdate,
    required this.onViewDetail,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // View detail button
        OutlinedButton.icon(
          onPressed: onViewDetail,
          icon: const Icon(Icons.visibility_outlined, size: 16),
          label: const Text('Detail'),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 32),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          ),
        ),
        const SizedBox(width: 8),

        // Quick status update
        _buildQuickStatusButton(context),
      ],
    );
  }

  Widget _buildQuickStatusButton(BuildContext context) {
    final (nextStatus, statusLabel, statusColor, statusIcon) =
        _getNextStatusInfo();

    if (nextStatus == null) {
      return const SizedBox.shrink();
    }

    return FilledButton.icon(
      onPressed: () => onStatusUpdate(nextStatus),
      icon: Icon(statusIcon, size: 16),
      label: Text(statusLabel),
      style: FilledButton.styleFrom(
        backgroundColor: statusColor,
        foregroundColor: Colors.white,
        minimumSize: const Size(0, 32),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      ),
    );
  }

  (String?, String, Color, IconData) _getNextStatusInfo() {
    switch (order.status.value) {
      case 'pending':
        return ('paid', 'Konfirmasi', Colors.green, Icons.check);
      case 'paid':
        return ('processing', 'Proses', Colors.blue, Icons.play_arrow);
      case 'processing':
        return ('shipped', 'Kirim', Colors.purple, Icons.local_shipping);
      case 'shipped':
        return ('delivered', 'Selesai', Colors.green, Icons.check_circle);
      default:
        return (null, '', Colors.grey, Icons.help_outline);
    }
  }
}
