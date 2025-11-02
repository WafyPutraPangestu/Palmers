import 'package:flutter/material.dart';
import 'package:palmers/core/extensions/context_extension.dart';
import 'package:palmers/core/utils/app_logger.dart';
import 'package:palmers/features/orders/domain/entities/order_entity.dart';
import 'package:intl/intl.dart';

class AdminOrderListItem extends StatelessWidget {
  final OrderEntity order;
  final VoidCallback onTap;
  final Function(String) onStatusUpdate;

  const AdminOrderListItem({
    super.key,
    required this.order,
    required this.onTap,
    required this.onStatusUpdate,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.colorScheme.outline.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: context.colorScheme.shadow.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildOrderHeader(context),
                const SizedBox(height: 12),
                _buildOrderInfo(context),
                const SizedBox(height: 12),
                _buildOrderFooter(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOrderHeader(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                order.orderNumber,
                style: context.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: context.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(
                    Icons.person_outline,
                    size: 16,
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      order.user.name,
                      style: context.textTheme.bodyMedium?.copyWith(
                        color: context.colorScheme.onSurfaceVariant,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        _buildStatusChip(context),
      ],
    );
  }

  Widget _buildStatusChip(BuildContext context) {
    Color statusColor;

    try {
      final String hexColorString = order.status.color;

      final String bufferString = 'FF${hexColorString.replaceFirst('#', '')}';

      statusColor = Color(int.parse(bufferString, radix: 16));
    } catch (e) {
      statusColor = context.colorScheme.primary;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: statusColor.withOpacity(0.3)),
      ),
      child: Text(
        order.status.label,
        style: context.textTheme.labelSmall?.copyWith(
          color: statusColor,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildOrderInfo(BuildContext context) {
    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
    );
    final dateFormat = DateFormat('dd MMM yyyy, HH:mm', 'id_ID');

    return Column(
      children: [
        Row(
          children: [
            _buildInfoItem(
              context,
              icon: Icons.shopping_bag_outlined,
              label: 'Items',
              value: '${order.itemsCount} item (${order.totalQuantity})',
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildInfoItem(
                context,
                icon: Icons.payments_outlined,
                label: 'Total',
                value: currencyFormat.format(order.total),
                isHighlighted: true,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Icon(
              Icons.schedule,
              size: 16,
              color: context.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 4),
            Text(
              dateFormat.format(order.createdAt),
              style: context.textTheme.bodySmall?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
            const Spacer(),

            // if (order.isPaid)
            //   Container(
            //     padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            //     decoration: BoxDecoration(
            //       color: Colors.green.withOpacity(0.1),
            //       borderRadius: BorderRadius.circular(12),
            //     ),
            //     child: Row(
            //       mainAxisSize: MainAxisSize.min,
            //       children: [
            //         Icon(
            //           Icons.check_circle,
            //           size: 12,
            //           color: Colors.green.shade700,
            //         ),
            //         const SizedBox(width: 4),
            //         Text(
            //           'Paid',
            //           style: context.textTheme.labelSmall?.copyWith(
            //             color: Colors.green.shade700,
            //             fontWeight: FontWeight.w500,
            //           ),
            //         ),
            //       ],
            //     ),
            //   ),
          ],
        ),
      ],
    );
  }

  Widget _buildInfoItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    bool isHighlighted = false,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 16,
          color: isHighlighted
              ? context.colorScheme.primary
              : context.colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 4),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: context.textTheme.labelSmall?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
            Text(
              value,
              style: context.textTheme.bodySmall?.copyWith(
                fontWeight: isHighlighted ? FontWeight.bold : FontWeight.w500,
                color: isHighlighted
                    ? context.colorScheme.primary
                    : context.colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildOrderFooter(BuildContext context) {
    return Row(
      children: [
        OutlinedButton.icon(
          onPressed: onTap,
          icon: const Icon(Icons.visibility_outlined, size: 16),
          label: const Text('Detail'),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 36),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
        ),
        // const Spacer(),

        // if (order.canBeCancelled || order.status.value == 'paid')
        //   _buildQuickStatusUpdate(context),
      ],
    );
  }

  Widget _buildQuickStatusUpdate(BuildContext context) {
    final List<String> availableStatuses = [];

    switch (order.status.value) {
      case 'pending':
        availableStatuses.addAll(['paid', 'cancelled', 'failed']);
        break;
      case 'paid':
        availableStatuses.addAll(['processing', 'cancelled']);
        break;
      case 'processing':
        availableStatuses.addAll(['shipped', 'cancelled']);
        break;
      case 'shipped':
        availableStatuses.add('delivered');
        break;
    }

    if (availableStatuses.isEmpty) return const SizedBox.shrink();

    return PopupMenuButton<String>(
      onSelected: (String newStatus) => onStatusUpdate(newStatus),
      icon: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: context.colorScheme.primaryContainer.withOpacity(0.3),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.edit, size: 14, color: context.colorScheme.primary),
            const SizedBox(width: 4),
            Text(
              'Update',
              style: context.textTheme.labelSmall?.copyWith(
                color: context.colorScheme.primary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
      itemBuilder: (BuildContext context) {
        return availableStatuses.map((String status) {
          String statusLabel;
          IconData statusIcon;

          switch (status) {
            case 'paid':
              statusLabel = 'Sudah Dibayar';
              statusIcon = Icons.payment;
              break;
            case 'processing':
              statusLabel = 'Sedang Diproses';
              statusIcon = Icons.settings;
              break;
            case 'shipped':
              statusLabel = 'Sedang Dikirim';
              statusIcon = Icons.local_shipping;
              break;
            case 'delivered':
              statusLabel = 'Sudah Diterima';
              statusIcon = Icons.check_circle;
              break;
            case 'cancelled':
              statusLabel = 'Dibatalkan';
              statusIcon = Icons.cancel;
              break;
            case 'failed':
              statusLabel = 'Gagal';
              statusIcon = Icons.error;
              break;
            default:
              statusLabel = status;
              statusIcon = Icons.help_outline;
          }

          return PopupMenuItem<String>(
            value: status,
            child: Row(
              children: [
                Icon(statusIcon, size: 16),
                const SizedBox(width: 8),
                Text(statusLabel),
              ],
            ),
          );
        }).toList();
      },
    );
  }
}
