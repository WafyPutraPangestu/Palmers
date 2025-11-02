import 'package:flutter/material.dart';
import 'package:palmers/core/extensions/context_extension.dart';
import 'package:palmers/features/orders/domain/entities/order_detail_entity.dart';
import 'package:palmers/features/admin/presentation/widgets/order/admin_order_status_badge.dart';
import 'package:intl/intl.dart';

class AdminOrderDetailCard extends StatelessWidget {
  final OrderDetailEntity orderDetail;

  const AdminOrderDetailCard({super.key, required this.orderDetail});

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(locale: 'id', symbol: 'Rp ');
    final dateFormat = DateFormat('dd MMMM yyyy, HH:mm', 'id');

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
            // Header
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        orderDetail.orderNumber,
                        style: context.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: context.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Dibuat: ${dateFormat.format(orderDetail.createdAt)}',
                        style: context.textTheme.bodyMedium?.copyWith(
                          color: context.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                AdminOrderStatusBadge(status: orderDetail.status),
              ],
            ),
            const SizedBox(height: 20),

            // Customer Information
            _buildSection(
              context,
              title: 'Informasi Customer',
              icon: Icons.person,
              child: Column(
                children: [
                  _buildInfoRow(context, 'Nama', orderDetail.user.name),
                  _buildInfoRow(context, 'Email', orderDetail.user.email),
                ],
              ),
            ),

            // Shipping Information
            if (orderDetail.shippingAddress != null) ...[
              const SizedBox(height: 16),
              _buildSection(
                context,
                title: 'Alamat Pengiriman',
                icon: Icons.location_on,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      orderDetail.shippingAddress!,
                      style: context.textTheme.bodyMedium,
                    ),
                    if (orderDetail.distanceKm != null) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.route,
                            size: 16,
                            color: context.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Jarak: ${orderDetail.distanceKm!.toStringAsFixed(1)} km',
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

            // Order Items
            const SizedBox(height: 16),
            _buildSection(
              context,
              title: 'Item Pesanan (${orderDetail.itemsCount})',
              icon: Icons.shopping_cart,
              child: Column(
                children: orderDetail.items
                    .map(
                      (item) => _buildOrderItem(context, item, currencyFormat),
                    )
                    .toList(),
              ),
            ),

            // Payment Summary
            const SizedBox(height: 16),
            _buildSection(
              context,
              title: 'Ringkasan',
              icon: Icons.receipt,
              child: Column(
                children: [
                  _buildPaymentRow(
                    context,
                    'Subtotal',
                    currencyFormat.format(orderDetail.subtotal),
                  ),
                  _buildPaymentRow(
                    context,
                    'Pajak',
                    currencyFormat.format(orderDetail.tax),
                  ),
                  _buildPaymentRow(
                    context,
                    'Ongkir',
                    currencyFormat.format(orderDetail.shippingCost),
                  ),
                  const Divider(),
                  _buildPaymentRow(
                    context,
                    'Total',
                    currencyFormat.format(orderDetail.total),
                    isTotal: true,
                  ),
                ],
              ),
            ),

            // Transaction Info
            if (orderDetail.transaction != null) ...[
              const SizedBox(height: 16),
              _buildTransactionInfo(context, currencyFormat),
            ],

            // Notes
            if (orderDetail.notes != null && orderDetail.notes!.isNotEmpty) ...[
              const SizedBox(height: 16),
              _buildSection(
                context,
                title: 'Catatan',
                icon: Icons.note,
                child: Text(
                  orderDetail.notes!,
                  style: context.textTheme.bodyMedium,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 20, color: context.colorScheme.primary),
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
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: context.colorScheme.surfaceContainer.withOpacity(0.3),
            borderRadius: BorderRadius.circular(12),
          ),
          child: child,
        ),
      ],
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: context.textTheme.bodySmall?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              style: context.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderItem(
    BuildContext context,
    dynamic item,
    NumberFormat currencyFormat,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: context.colorScheme.outline.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.productName,
                  style: context.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      '${item.quantity}x',
                      style: context.textTheme.bodySmall?.copyWith(
                        color: context.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      currencyFormat.format(item.productPrice),
                      style: context.textTheme.bodySmall?.copyWith(
                        color: context.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Text(
            currencyFormat.format(item.total),
            style: context.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: context.colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentRow(
    BuildContext context,
    String label,
    String value, {
    bool isTotal = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: context.textTheme.bodyMedium?.copyWith(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              color: isTotal
                  ? context.colorScheme.onSurface
                  : context.colorScheme.onSurfaceVariant,
            ),
          ),
          Text(
            value,
            style: context.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: isTotal
                  ? context.colorScheme.primary
                  : context.colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionInfo(
    BuildContext context,
    NumberFormat currencyFormat,
  ) {
    final transaction = orderDetail.transaction!;
    final dateFormat = DateFormat('dd MMMM yyyy, HH:mm', 'id');

    return _buildSection(
      context,
      title: 'Informasi Transaksi',
      icon: Icons.payment,
      child: Column(
        children: [
          _buildInfoRow(context, 'ID Transaksi', transaction.transactionId),
          _buildInfoRow(context, 'Metode', transaction.status.label),
          _buildInfoRow(
            context,
            'Amount',
            currencyFormat.format(transaction.grossAmount),
          ),
          if (transaction.transactionTime != null)
            _buildInfoRow(
              context,
              'Waktu',
              dateFormat.format(transaction.transactionTime!),
            ),
          if (transaction.settlementTime != null)
            _buildInfoRow(
              context,
              'Settlement',
              dateFormat.format(transaction.settlementTime!),
            ),
        ],
      ),
    );
  }
}
