import 'package:flutter/material.dart';
import 'package:palmers/core/extensions/context_extension.dart';
import 'package:palmers/features/orders/domain/entities/order_entity.dart';

class AdminOrderStatusBadge extends StatelessWidget {
  final OrderStatusEntity status;
  final bool isCompact;

  const AdminOrderStatusBadge({
    super.key,
    required this.status,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    final (color, icon) = _getStatusColorAndIcon();

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isCompact ? 8 : 12,
        vertical: isCompact ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(isCompact ? 12 : 20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: isCompact ? 12 : 14, color: color),
          SizedBox(width: isCompact ? 4 : 6),
          Text(
            status.label,
            style:
                (isCompact
                        ? context.textTheme.labelSmall
                        : context.textTheme.labelMedium)
                    ?.copyWith(color: color, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  (Color, IconData) _getStatusColorAndIcon() {
    switch (status.color) {
      case 'warning':
        return (Colors.orange, Icons.pending);
      case 'info':
        return (Colors.blue, Icons.payment);
      case 'primary':
        return (Colors.indigo, Icons.settings);
      case 'secondary':
        return (Colors.purple, Icons.local_shipping);
      case 'success':
        return (Colors.green, Icons.check_circle);
      case 'danger':
        return (
          Colors.red,
          status.value == 'cancelled' ? Icons.cancel : Icons.error,
        );
      default:
        return (Colors.grey, Icons.help_outline);
    }
  }
}
