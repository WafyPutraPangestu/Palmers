import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:palmers/core/utils/app_logger.dart';
import 'package:palmers/core/di/injection_container.dart';
import 'package:palmers/features/rating/presentation/bloc/rating_eligibility_bloc.dart';
import 'package:palmers/features/rating/presentation/bloc/rating_eligibility_event.dart';
import 'package:palmers/features/rating/presentation/bloc/rating_eligibility_state.dart';
import '../../../../core/extensions/context_extension.dart';
import '../../../../core/extensions/navigation_extension.dart';
import '../../domain/entities/order_detail_entity.dart';
import '../../domain/entities/order_item_entity.dart';

class OrderDetailContent extends StatelessWidget {
  final OrderDetailEntity order;
  final bool isResumingPayment;
  final VoidCallback? onResumePayment;
  final VoidCallback? onTrackOrder;
  final VoidCallback? onCancelOrder;
  final VoidCallback? onContactSupport;
  final Function(int productId)? onRateProduct;

  const OrderDetailContent({
    super.key,
    required this.order,
    this.isResumingPayment = false,
    this.onResumePayment,
    this.onTrackOrder,
    this.onCancelOrder,
    this.onContactSupport,
    this.onRateProduct,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildOrderHeader(context),
          const SizedBox(height: 16),
          _buildOrderStatus(context),
          const SizedBox(height: 16),
          _buildOrderItems(context),
          const SizedBox(height: 16),
          _buildShippingInfo(context),
          const SizedBox(height: 16),
          if (order.notes != null) ...[
            _buildOrderNotes(context),
            const SizedBox(height: 16),
          ],
          if (order.transaction != null) ...[
            _buildTransactionInfo(context),
            const SizedBox(height: 16),
          ],
          _buildPriceSummary(context),
          const SizedBox(height: 16),
          _buildActionButtons(context),
        ],
      ),
    );
  }

  Widget _buildOrderHeader(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Nomor Pesanan',
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  _formatDate(order.createdAt),
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: Text(
                    order.orderNumber,
                    style: context.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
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
                  'Dibuat: ${_formatDate(order.createdAt)}',
                  style: context.textTheme.bodySmall?.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderStatus(BuildContext context) {
    Color statusColor;
    try {
      statusColor = Color(
        int.parse(order.status.color.replaceFirst('#', '0xFF')),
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
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _getStatusIcon(order.status.value),
                    color: statusColor,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.status.label,
                        style: context.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: statusColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _getPaymentStatusColor(
                            context,
                          ).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          order.paymentStatus,
                          style: context.textTheme.bodySmall?.copyWith(
                            color: _getPaymentStatusColor(context),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (_canTrackOrder())
                  IconButton(
                    onPressed: onTrackOrder,
                    icon: const Icon(Icons.track_changes),
                    tooltip: 'Lacak Pesanan',
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Icon(
                        Icons.shopping_cart,
                        size: 16,
                        color: context.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${order.itemsCount} item (${order.totalQuantity} qty)',
                        style: context.textTheme.bodySmall?.copyWith(
                          color: context.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderItems(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Item Pesanan (${order.items.length})',
              style: context.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ...order.items.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              return Column(
                children: [
                  _buildOrderItem(context, item),
                  if (index < order.items.length - 1) const Divider(height: 16),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderItem(BuildContext context, OrderItemEntity item) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: InkWell(
        onTap: () {
          if (item.product?.id == null) return;
          context.goToProductDetail(item.product!.slug);
        },
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: context.colorScheme.surfaceContainerHighest,
                ),
                child: item.product?.primaryImage?.url != null
                    ? CachedNetworkImage(
                        imageUrl: item.product!.primaryImage!.url,
                        fit: BoxFit.cover,
                        placeholder: (context, url) =>
                            _buildImagePlaceholder(context),
                        errorWidget: (context, url, error) =>
                            _buildImagePlaceholder(context),
                      )
                    : _buildImagePlaceholder(context),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.productName,
                    style: context.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        '${item.quantity}x',
                        style: context.textTheme.bodySmall?.copyWith(
                          color: context.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _formatPrice(item.productPrice),
                        style: context.textTheme.bodySmall?.copyWith(
                          color: context.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  if (item.product?.hasDiscount == true) ...[
                    const SizedBox(height: 2),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${item.product!.discountPercentage.toStringAsFixed(0)}% OFF',
                        style: context.textTheme.bodySmall?.copyWith(
                          color: Colors.red,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  _formatPrice(item.total),
                  style: context.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: context.colorScheme.primary,
                  ),
                ),

                if (order.status.value.toLowerCase() == 'delivered' &&
                    item.product?.id != null) ...[
                  const SizedBox(height: 8),
                  _buildRatingButton(context, item.product!.id),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRatingButton(BuildContext context, int productId) {
    return BlocProvider(
      create: (context) =>
          getIt<RatingEligibilityBloc>()
            ..add(CheckRatingEligibilityEvent(productId: productId)),
      child: BlocBuilder<RatingEligibilityBloc, RatingEligibilityState>(
        builder: (context, state) {
          if (state is RatingEligibilityLoadingState) {
            return SizedBox(
              height: 32,
              child: OutlinedButton(
                onPressed: null,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  textStyle: context.textTheme.labelSmall,
                ),
                child: SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: context.colorScheme.primary,
                  ),
                ),
              ),
            );
          }

          if (state is RatingEligibilityLoadedState) {
            final eligibility = state.eligibility;

            if (eligibility.hasRated) {
            } else if (eligibility.canRate) {
              return SizedBox(
                height: 32,
                child: OutlinedButton(
                  onPressed: () {
                    if (onRateProduct != null) {
                      onRateProduct!(productId);
                    }
                  },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    textStyle: context.textTheme.labelSmall,
                    side: BorderSide(color: context.colorScheme.primary),
                  ),
                  child: const Text("Beri Ulasan"),
                ),
              );
            } else {
              return const SizedBox.shrink();
            }
          }

          if (state is RatingEligibilityErrorState) {
            return const SizedBox.shrink();
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  void _showUserRating(BuildContext context, int productId) {
    context.goToRatings();
  }

  Widget _buildOrderNotes(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Catatan Pesanan',
              style: context.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: context.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.note_outlined,
                    size: 20,
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      order.notes!,
                      style: context.textTheme.bodyMedium,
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

  Widget _buildTransactionInfo(BuildContext context) {
    final transaction = order.transaction!;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Informasi Transaksi',
              style: context.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            _buildTransactionRow(
              context,
              'ID Transaksi',
              transaction.transactionId,
            ),
            _buildTransactionRow(
              context,
              'Order ID Midtrans',
              transaction.orderIdMidtrans,
            ),
            _buildTransactionRow(context, 'Status', transaction.status.label),
            _buildTransactionRow(
              context,
              'Jumlah',
              _formatPrice(transaction.grossAmount),
            ),
            if (transaction.currency != null)
              _buildTransactionRow(context, 'Mata Uang', transaction.currency!),
            if (transaction.transactionTime != null)
              _buildTransactionRow(
                context,
                'Waktu Transaksi',
                _formatDate(transaction.transactionTime!),
              ),
            // if (transaction.settlementTime != null)
            //   _buildTransactionRow(
            //     context,
            //     'Waktu Settlement',
            //     _formatDate(transaction.settlementTime!),
            //   ),
            if (transaction.fraudStatus != null)
              _buildTransactionRow(
                context,
                'Status Fraud',
                transaction.fraudStatus!,
              ),
            if (transaction.statusMessage != null)
              _buildTransactionRow(
                context,
                'Pesan Status',
                transaction.statusMessage!,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionRow(
    BuildContext context,
    String label,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: context.textTheme.bodySmall?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            ': ',
            style: context.textTheme.bodySmall?.copyWith(
              color: context.colorScheme.onSurfaceVariant,
            ),
          ),
          Expanded(child: Text(value, style: context.textTheme.bodySmall)),
        ],
      ),
    );
  }

  Widget _buildImagePlaceholder(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceContainerHighest,
      ),
      child: Icon(
        Icons.shopping_bag_outlined,
        size: 24,
        color: context.colorScheme.onSurfaceVariant,
      ),
    );
  }

  Widget _buildShippingInfo(BuildContext context) {
    if (order.shippingAddress == null) return const SizedBox.shrink();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Alamat Pengiriman',
              style: context.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: context.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 20,
                        color: context.colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          order.shippingAddress!,
                          style: context.textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                  if (order.distanceKm != null) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.straighten_outlined,
                          size: 20,
                          color: context.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Jarak: ${order.distanceKm!.toStringAsFixed(1)} km',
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

  Widget _buildPriceSummary(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ringkasan Pembayaran',
              style: context.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            _buildPriceRow(
              context,
              'Subtotal (${order.totalQuantity} item)',
              order.subtotal,
            ),
            if (order.tax > 0) _buildPriceRow(context, 'Pajak', order.tax),
            if (order.shippingCost > 0)
              _buildPriceRow(context, 'Ongkos Kirim', order.shippingCost),
            const Divider(height: 16),
            _buildPriceRow(context, 'Total', order.total, isTotal: true),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceRow(
    BuildContext context,
    String label,
    double amount, {
    bool isTotal = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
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
            _formatPrice(amount),
            style: context.textTheme.bodyMedium?.copyWith(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              color: isTotal
                  ? context.colorScheme.primary
                  : context.colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    final canResumePayment = _canResumePayment();

    return Column(
      children: [
        if (canResumePayment && onResumePayment != null)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 8),
            child: ElevatedButton.icon(
              onPressed: isResumingPayment ? null : onResumePayment,
              icon: isResumingPayment
                  ? SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: context.colorScheme.onPrimary,
                      ),
                    )
                  : const Icon(Icons.payment),
              label: Text(
                isResumingPayment ? 'Memproses...' : 'Lanjutkan Pembayaran',
              ),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),

        Row(
          children: [
            if (order.canBeCancelled && onCancelOrder != null)
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onCancelOrder,
                  icon: const Icon(Icons.cancel_outlined),
                  label: const Text('Batalkan'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red),
                  ),
                ),
              ),

            if (order.canBeCancelled &&
                onCancelOrder != null &&
                onContactSupport != null)
              const SizedBox(width: 8),

            if (onContactSupport != null)
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onContactSupport,
                  icon: const Icon(Icons.support_agent),
                  label: const Text('Bantuan'),
                ),
              ),
          ],
        ),

        if (!canResumePayment && !order.isPaid)
          Container(
            margin: const EdgeInsets.only(top: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: context.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  size: 20,
                  color: context.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _getPaymentStatusMessage(),
                    style: context.textTheme.bodySmall?.copyWith(
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  bool _canResumePayment() {
    return order.status.value.toLowerCase() == 'pending' &&
        !order.isPaid &&
        (order.snapToken != null || order.snapUrl != null);
  }

  bool _canTrackOrder() {
    final orderStatus = order.status.value;
    return orderStatus.toLowerCase() == 'shipped';
  }

  Color _getPaymentStatusColor(BuildContext context) {
    if (order.isPaid) return Colors.green;

    final status = order.status.value.toLowerCase();
    return switch (status) {
      'pending' => Colors.orange,
      'cancelled' => Colors.red,
      _ => context.colorScheme.primary,
    };
  }

  String _getPaymentStatusMessage() {
    final status = order.status.value.toLowerCase();

    if (order.isPaid) {
      return 'Pembayaran telah berhasil diproses';
    }

    return switch (status) {
      'cancelled' =>
        'Pesanan telah dibatalkan, pembayaran tidak dapat dilanjutkan',
      'processing' =>
        'Pesanan sedang diproses, pembayaran tidak dapat dilanjutkan',
      'shipped' => 'Pesanan sedang dikirim, pembayaran tidak dapat dilanjutkan',
      'delivered' => 'Pesanan telah sampai, pembayaran tidak dapat dilanjutkan',
      _ =>
        'Pembayaran hanya dapat dilanjutkan jika status pesanan masih pending',
    };
  }

  IconData _getStatusIcon(String status) {
    return switch (status.toLowerCase()) {
      'pending' => Icons.pending,
      'processing' => Icons.hourglass_bottom,
      'shipped' => Icons.local_shipping,
      'delivered' => Icons.check_circle,
      'cancelled' => Icons.cancel,
      _ => Icons.info,
    };
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Ags',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year} '
        '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }

  String _formatPrice(double price) {
    return 'Rp ${price.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}';
  }
}
