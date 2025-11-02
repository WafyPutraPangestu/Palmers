// lib/features/orders/presentation/widgets/order_tracking_content.dart
import 'package:flutter/material.dart';
import 'package:palmers/core/utils/app_logger.dart';
import 'package:palmers/features/orders/domain/entities/order_tracking_entity.dart';
import 'package:palmers/features/orders/presentation/widgets/order_tracking_map.dart';
import '../../../../core/extensions/context_extension.dart';

class OrderTrackingContent extends StatefulWidget {
  final OrderTrackingEntity order;
  final LocationEntity storeLocation;
  final AddressTrackingEntity? userAddress;

  const OrderTrackingContent({
    super.key,
    required this.order,
    required this.storeLocation,
    this.userAddress,
  });

  @override
  State<OrderTrackingContent> createState() => _OrderTrackingContentState();
}

class _OrderTrackingContentState extends State<OrderTrackingContent> {
  String _currentMapStatus = '';

  @override
  void initState() {
    super.initState();
    _currentMapStatus = widget.order.status.label;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildOrderHeader(context),
          const SizedBox(height: 16),
          _buildTrackingMap(context),
          const SizedBox(height: 16),
          _buildCurrentStatus(context),
          const SizedBox(height: 16),
          _buildTrackingProgress(context),
          const SizedBox(height: 16),
          if (widget.order.estimatedDelivery != null)
            _buildEstimatedDelivery(context),
          const SizedBox(height: 16),
          _buildOrderSummary(context),
          if (widget.userAddress != null) ...[
            const SizedBox(height: 16),
            _buildDeliveryAddress(context),
          ],
        ],
      ),
    );
  }

  Widget _buildOrderHeader(BuildContext context) {
    Color statusColor;
    try {
      statusColor = Color(
        int.parse(widget.order.status.color.replaceFirst('#', '0xFF')),
      );
    } catch (e) {
      statusColor = context.colorScheme.primary;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    widget.order.orderNumber,
                    style: context.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    widget.order.status.label,
                    style: context.textTheme.labelMedium?.copyWith(
                      color: statusColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Total: ${_formatPrice(widget.order.total)}',
              style: context.textTheme.titleMedium?.copyWith(
                color: context.colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrackingMap(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.map_outlined,
                  color: context.colorScheme.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Peta Tracking',
                  style: context.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            OrderTrackingMap(
              storeLocation: widget.storeLocation,
              userAddress: widget.userAddress,
              orderStatus: widget.order.status.label,
              onStatusChanged: (newStatus) {
                setState(() {
                  _currentMapStatus = newStatus;
                });
              },
            ),
            if (_shouldShowLiveTracking()) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: context.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: context.colorScheme.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Live Tracking Aktif',
                      style: context.textTheme.bodySmall?.copyWith(
                        color: context.colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentStatus(BuildContext context) {
    if (_currentMapStatus.isEmpty) return const SizedBox.shrink();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: context.colorScheme.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _getStatusIcon(_currentMapStatus),
                color: context.colorScheme.primary,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Status Terkini',
                    style: context.textTheme.bodySmall?.copyWith(
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _currentMapStatus,
                    style: context.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            if (_currentMapStatus.contains('🎉'))
              const Icon(Icons.celebration, color: Colors.amber, size: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildTrackingProgress(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.timeline,
                  color: context.colorScheme.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Riwayat Status Pesanan',
                  style: context.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...widget.order.trackingInfo.asMap().entries.map((entry) {
              final index = entry.key;
              final step = entry.value;
              final isLast = index == widget.order.trackingInfo.length - 1;

              return _buildTrackingStep(context, step, isLast);
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildTrackingStep(
    BuildContext context,
    TrackingStepEntity step,
    bool isLast,
  ) {
    Color stepColor;
    if (step.completed) {
      stepColor = Colors.green;
    } else if (step.active) {
      stepColor = context.colorScheme.primary;
    } else {
      stepColor = context.colorScheme.outline;
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: step.completed ? Colors.green : Colors.transparent,
                border: Border.all(color: stepColor, width: 2),
                shape: BoxShape.circle,
              ),
              child: step.completed
                  ? const Icon(Icons.check, size: 16, color: Colors.white)
                  : step.active
                  ? Container(
                      margin: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: stepColor,
                        shape: BoxShape.circle,
                      ),
                    )
                  : Container(),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 40,
                color: step.completed
                    ? Colors.green
                    : context.colorScheme.outline,
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        step.label,
                        style: context.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: step.active ? stepColor : null,
                        ),
                      ),
                    ),
                    if (step.active && !step.completed)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: stepColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Sedang Berlangsung',
                          style: context.textTheme.bodySmall?.copyWith(
                            color: stepColor,
                            fontWeight: FontWeight.w500,
                            fontSize: 10,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  step.description,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
                if (step.timestamp != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    _formatDateTime(step.timestamp!),
                    style: context.textTheme.bodySmall?.copyWith(
                      color: context.colorScheme.onSurfaceVariant,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEstimatedDelivery(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: context.colorScheme.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.schedule,
                color: context.colorScheme.primary,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Estimasi Tiba',
                    style: context.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatEstimatedDelivery(widget.order.estimatedDelivery!),
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: context.colorScheme.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderSummary(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.receipt_outlined,
                  color: context.colorScheme.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Ringkasan Pesanan',
                  style: context.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${widget.order.totalQuantity} Item',
                  style: context.textTheme.bodyMedium,
                ),
                Text(
                  _formatPrice(widget.order.subtotal),
                  style: context.textTheme.bodyMedium,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Ongkos Kirim', style: context.textTheme.bodyMedium),
                Text(
                  _formatPrice(widget.order.shippingCost),
                  style: context.textTheme.bodyMedium,
                ),
              ],
            ),
            if (widget.order.tax > 0) ...[
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Pajak', style: context.textTheme.bodyMedium),
                  Text(
                    _formatPrice(widget.order.tax),
                    style: context.textTheme.bodyMedium,
                  ),
                ],
              ),
            ],
            const Divider(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total',
                  style: context.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  _formatPrice(widget.order.total),
                  style: context.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: context.colorScheme.primary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeliveryAddress(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.location_on_outlined,
                  color: context.colorScheme.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Alamat Pengiriman',
                  style: context.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: context.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: context.colorScheme.outline.withOpacity(0.2),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.userAddress!.label,
                    style: context.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${widget.userAddress!.city} ${widget.userAddress!.postalCode}',
                    style: context.textTheme.bodyMedium,
                  ),
                  if (widget.order.distanceKm != null) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.straighten_outlined,
                          size: 16,
                          color: context.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Jarak: ${widget.order.distanceKm!.toStringAsFixed(1)} km',
                          style: context.textTheme.bodySmall?.copyWith(
                            color: context.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper methods
  bool _shouldShowLiveTracking() {
    final status = widget.order.status.label.toLowerCase();
    return status.contains('processing') ||
        status.contains('shipped') ||
        status.contains('delivery') ||
        status.contains('menuju') ||
        _currentMapStatus.contains('menuju');
  }

  IconData _getStatusIcon(String status) {
    final statusLower = status.toLowerCase();
    if (statusLower.contains('pending')) return Icons.pending;
    if (statusLower.contains('processing')) return Icons.hourglass_bottom;
    if (statusLower.contains('shipped') || statusLower.contains('menuju'))
      return Icons.local_shipping;
    if (statusLower.contains('delivered') || statusLower.contains('tiba'))
      return Icons.check_circle;
    if (statusLower.contains('cancelled')) return Icons.cancel;
    return Icons.info;
  }

  String _formatPrice(double price) {
    return 'Rp ${price.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}';
  }

  String _formatDateTime(String dateTimeStr) {
    try {
      final dateTime = DateTime.parse(dateTimeStr);
      return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateTimeStr;
    }
  }

  String _formatEstimatedDelivery(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      final now = DateTime.now();
      final difference = date.difference(now).inDays;

      if (difference == 0) {
        return 'Hari ini';
      } else if (difference == 1) {
        return 'Besok';
      } else {
        return '${date.day}/${date.month}/${date.year}';
      }
    } catch (e) {
      return dateStr;
    }
  }
}
