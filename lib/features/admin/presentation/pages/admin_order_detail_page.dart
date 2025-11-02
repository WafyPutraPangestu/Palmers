import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import 'package:palmers/core/extensions/context_extension.dart';
import 'package:palmers/core/mixins/error_handler_mixin.dart';
import 'package:palmers/core/widgets/app_filter_chips.dart';
import 'package:palmers/features/admin/presentation/bloc/order/admin_order_bloc.dart';
import 'package:palmers/features/admin/presentation/bloc/order/admin_order_detail_bloc.dart';
import 'package:palmers/features/admin/presentation/bloc/order/admin_order_detail_event.dart';
import 'package:palmers/features/admin/presentation/bloc/order/admin_order_detail_state.dart';
import 'package:palmers/features/admin/presentation/bloc/order/admin_order_event.dart';
import 'package:palmers/features/admin/presentation/bloc/order/admin_order_state.dart';

class AdminOrderDetailPage extends StatefulWidget {
  final String orderId;

  const AdminOrderDetailPage({super.key, required this.orderId});

  @override
  State<AdminOrderDetailPage> createState() => _AdminOrderDetailPageState();
}

class _AdminOrderDetailPageState extends State<AdminOrderDetailPage>
    with TickerProviderStateMixin, ErrorHandlerMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  static final List<FilterOption<String>> _statusOptions = [
    FilterOption(
      label: 'Menunggu Pembayaran',
      value: 'pending',
      icon: Icons.pending,
    ),
    FilterOption(label: 'Sudah Dibayar', value: 'paid', icon: Icons.payment),
    FilterOption(
      label: 'Sedang Diproses',
      value: 'processing',
      icon: Icons.settings,
    ),
    FilterOption(
      label: 'Sedang Dikirim',
      value: 'shipped',
      icon: Icons.local_shipping,
    ),
    FilterOption(
      label: 'Sudah Diterima',
      value: 'delivered',
      icon: Icons.check_circle,
    ),
    FilterOption(label: 'Dibatalkan', value: 'cancelled', icon: Icons.cancel),
    FilterOption(label: 'Gagal', value: 'failed', icon: Icons.error),
  ];

  @override
  void initState() {
    super.initState();
    _initializeAnimations();

    context.read<AdminOrderDetailBloc>().add(
      LoadOrderDetailEvent(widget.orderId),
    );

    _fadeController.forward();
    _slideController.forward();
  }

  void _initializeAnimations() {
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );
    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
          CurvedAnimation(parent: _slideController, curve: Curves.easeOutBack),
        );
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colorScheme.surface,
      body: BlocListener<AdminOrderDetailBloc, AdminOrderDetailState>(
        listener: (context, state) {
          if (state is AdminOrderDetailErrorState) {
            context.showErrorSnackBar(state.message);
          } else if (state is AdminOrderDetailActionSuccessState) {
            context.showSuccessSnackBar(state.message);
            context.read<AdminOrderBloc>().add(const RefreshAdminOrdersEvent());
          }
        },
        child: BlocBuilder<AdminOrderDetailBloc, AdminOrderDetailState>(
          builder: (context, state) {
            if (state is AdminOrderDetailLoadingState) {
              return _buildLoadingState();
            }

            if (state is AdminOrderDetailLoadedState) {
              return _buildLoadedState(state);
            }

            if (state is AdminOrderDetailErrorState) {
              return _buildErrorScaffold(state);
            }

            return _buildLoadingState();
          },
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return CustomScrollView(
      slivers: [_buildSliverAppBarSkeleton(), _buildContentSkeleton()],
    );
  }

  Widget _buildLoadedState(AdminOrderDetailLoadedState state) {
    final order = state.orderDetail;

    return CustomScrollView(
      slivers: [_buildSliverAppBar(order), _buildOrderContent(order)],
    );
  }

  Widget _buildErrorScaffold(AdminOrderDetailErrorState state) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Error'),
        backgroundColor: context.colorScheme.surface,
        elevation: 0,
      ),
      body: getErrorWidgetFromMessage(
        state.message,
        onRetry: () {
          context.read<AdminOrderDetailBloc>().add(
            LoadOrderDetailEvent(widget.orderId),
          );
        },
        onBack: () => Navigator.of(context).pop(),
        showBackButton: true,
      ),
    );
  }

  Widget _buildSliverAppBar(order) {
    return SliverAppBar(
      expandedHeight: 200,
      floating: false,
      pinned: true,
      backgroundColor: context.colorScheme.surface,
      foregroundColor: context.colorScheme.onSurface,
      flexibleSpace: FlexibleSpaceBar(
        title: FadeTransition(
          opacity: _fadeAnimation,
          child: Text(
            order.orderNumber,
            style: TextStyle(
              color: context.colorScheme.onSurface,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ),
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                context.colorScheme.primary.withOpacity(0.1),
                context.colorScheme.secondary.withOpacity(0.1),
              ],
            ),
          ),
          child: Center(
            child: SlideTransition(
              position: _slideAnimation,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 40),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: context.colorScheme.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.receipt_long,
                      size: 48,
                      color: context.colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh),
          onPressed: () {
            context.read<AdminOrderDetailBloc>().add(
              LoadOrderDetailEvent(widget.orderId),
            );
          },
          tooltip: 'Refresh',
        ),
        PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert),
          tooltip: 'Opsi Lainnya',
          onSelected: (value) => _handleMenuAction(value, order),
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'export',
              child: Row(
                children: [
                  Icon(Icons.download),
                  SizedBox(width: 8),
                  Text('Export Detail'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'print',
              child: Row(
                children: [
                  Icon(Icons.print),
                  SizedBox(width: 8),
                  Text('Print Invoice'),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSliverAppBarSkeleton() {
    return SliverAppBar(
      expandedHeight: 200,
      floating: false,
      pinned: true,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                context.colorScheme.surfaceContainerHighest,
                context.colorScheme.surfaceContainer,
              ],
            ),
          ),
          child: const Center(child: CircularProgressIndicator()),
        ),
      ),
    );
  }

  Widget _buildOrderContent(order) {
    return SliverToBoxAdapter(
      child: SlideTransition(
        position: _slideAnimation,
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Column(
            children: [
              _buildOrderInfoCard(order),
              _buildCustomerInfoCard(order),
              _buildStatusCard(order),
              _buildOrderItemsCard(order),
              if (order.transaction != null) _buildTransactionCard(order),
              _buildOrderSummaryCard(order),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOrderInfoCard(order) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline, color: context.colorScheme.primary),
              const SizedBox(width: 8),
              Text(
                'Informasi Pesanan',
                style: context.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildInfoRow('Nomor Pesanan', order.orderNumber, Icons.receipt),
          _buildInfoRow(
            'Tanggal Pesanan',
            DateFormat('dd MMMM yyyy, HH:mm', 'id_ID').format(order.createdAt),
            Icons.calendar_today,
          ),
          if (order.notes != null && order.notes!.isNotEmpty)
            _buildInfoRow('Catatan', order.notes!, Icons.note),
        ],
      ),
    );
  }

  Widget _buildCustomerInfoCard(order) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.person, color: context.colorScheme.primary),
              const SizedBox(width: 8),
              Text(
                'Informasi Customer',
                style: context.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildInfoRow('Nama', order.user.name, Icons.person_outline),
          _buildInfoRow('Email', order.user.email, Icons.email_outlined),
          if (order.shippingAddress != null)
            _buildInfoRow(
              'Alamat Pengiriman',
              order.shippingAddress!,
              Icons.location_on_outlined,
            ),
          if (order.distanceKm != null)
            _buildInfoRow(
              'Jarak',
              '${order.distanceKm!.toStringAsFixed(1)} km',
              Icons.straighten,
            ),
        ],
      ),
    );
  }

  Widget _buildStatusCard(order) {
    final currentStatus = _statusOptions.firstWhere(
      (option) => option.value == order.status.value,
      orElse: () => FilterOption(
        label: order.status.label,
        value: order.status.value,
        icon: Icons.help,
      ),
    );

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.track_changes, color: context.colorScheme.primary),
              const SizedBox(width: 8),
              Text(
                'Status Pesanan',
                style: context.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: _getStatusColor(order.status.value).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _getStatusColor(order.status.value).withOpacity(0.3),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  currentStatus.icon ?? Icons.circle,
                  color: _getStatusColor(order.status.value),
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    currentStatus.label,
                    style: context.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: _getStatusColor(order.status.value),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _showUpdateStatusDialog(order),
                  icon: const Icon(Icons.edit),
                  label: const Text('Update Status'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOrderItemsCard(order) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.shopping_bag, color: context.colorScheme.primary),
              const SizedBox(width: 8),
              Text(
                'Item Pesanan (${order.itemsCount})',
                style: context.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...order.items.map((item) => _buildOrderItem(item)),
        ],
      ),
    );
  }

  Widget _buildOrderItem(item) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: context.colorScheme.outline.withOpacity(0.2),
          ),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              gradient: LinearGradient(
                colors: [
                  context.colorScheme.primary.withOpacity(0.1),
                  context.colorScheme.secondary.withOpacity(0.1),
                ],
              ),
            ),
            child: item.product?.primaryImage?.url != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: CachedNetworkImage(
                      imageUrl: item.product!.primaryImage!.url,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => _buildImagePlaceholder(),
                      errorWidget: (context, url, error) =>
                          _buildImagePlaceholder(),
                    ),
                  )
                : _buildImagePlaceholder(),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.productName,
                  style: context.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  '${item.quantity}x ${_formatPrice(item.productPrice)}',
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            _formatPrice(item.total),
            style: context.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: context.colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImagePlaceholder() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            context.colorScheme.surfaceContainerHighest,
            context.colorScheme.surfaceContainer,
          ],
        ),
      ),
      child: Icon(
        Icons.image,
        color: context.colorScheme.onSurfaceVariant,
        size: 24,
      ),
    );
  }

  Widget _buildTransactionCard(order) {
    final transaction = order.transaction!;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.payment, color: context.colorScheme.primary),
              const SizedBox(width: 8),
              Text(
                'Informasi Pembayaran',
                style: context.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildInfoRow(
            'ID Transaksi',
            transaction.transactionId,
            Icons.receipt_long,
          ),
          _buildInfoRow(
            'Status Pembayaran',
            transaction.status.label,
            Icons.payment,
          ),
          if (transaction.transactionTime != null)
            _buildInfoRow(
              'Waktu Pembayaran',
              DateFormat(
                'dd MMMM yyyy, HH:mm',
                'id_ID',
              ).format(transaction.transactionTime!),
              Icons.access_time,
            ),
          _buildInfoRow(
            'Jumlah Bayar',
            _formatPrice(transaction.grossAmount),
            Icons.monetization_on,
          ),
        ],
      ),
    );
  }

  Widget _buildOrderSummaryCard(order) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.calculate, color: context.colorScheme.primary),
              const SizedBox(width: 8),
              Text(
                'Ringkasan Pesanan',
                style: context.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildSummaryRow('Subtotal', _formatPrice(order.subtotal)),

          _buildSummaryRow('Ongkos Kirim', _formatPrice(order.shippingCost)),
          const Divider(),
          _buildSummaryRow('Total', _formatPrice(order.total), isTotal: true),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: context.colorScheme.onSurfaceVariant),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: context.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: isTotal
                ? context.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  )
                : context.textTheme.bodyMedium?.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
          ),
          Text(
            value,
            style: isTotal
                ? context.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: context.colorScheme.primary,
                  )
                : context.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildContentSkeleton() {
    return SliverToBoxAdapter(
      child: Column(
        children: List.generate(4, (index) {
          return Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: context.colorScheme.surfaceContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Container(
                  height: 20,
                  width: double.infinity,
                  color: context.colorScheme.surfaceContainerHighest,
                ),
                const SizedBox(height: 16),
                ...List.generate(3, (i) {
                  return Column(
                    children: [
                      Container(
                        height: 16,
                        width: double.infinity,
                        color: context.colorScheme.surfaceContainerHighest,
                      ),
                      const SizedBox(height: 8),
                    ],
                  );
                }),
              ],
            ),
          );
        }),
      ),
    );
  }

  void _showUpdateStatusDialog(order) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: context.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.update, color: context.colorScheme.primary),
            ),
            const SizedBox(width: 12),
            const Text('Update Status'),
          ],
        ),

        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pilih status baru untuk pesanan ini:',
                  style: TextStyle(color: context.colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: 16),
                ...(_statusOptions.map((option) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: ListTile(
                      leading: Icon(
                        option.icon,
                        color: _getStatusColor(option.value ?? ''),
                      ),
                      title: Text(option.label),
                      selected: order.status.value == option.value,
                      selectedColor: context.colorScheme.primary,
                      onTap: () async {
                        Navigator.pop(context);
                        if (option.value != null) {
                          _updateOrderStatus(
                            order.id.toString(),
                            option.value!,
                          );
                        }
                        final bloc = context.read<AdminOrderBloc>();
                        await for (final state in bloc.stream) {
                          if (state is AdminOrderLoadedState) {
                            ScaffoldMessenger.of(context).hideCurrentSnackBar();
                            context.showSuccessSnackBar(
                              'Status pesanan berhasil diperbarui',
                            );
                            break;
                          } else if (state is AdminOrderErrorState) {
                            ScaffoldMessenger.of(context).hideCurrentSnackBar();
                            break;
                          }
                        }
                      },
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  );
                }).toList()),
              ],
            ),
          ),
        ),

        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Batal',
              style: TextStyle(color: context.colorScheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }

  void _updateOrderStatus(String orderId, String newStatus) {
    context.read<AdminOrderDetailBloc>().add(
      UpdateOrderStatusEvent(orderId: orderId, status: newStatus),
    );
  }

  void _handleMenuAction(String action, order) {
    switch (action) {
      case 'export':
        context.showSuccessSnackBar('Fitur export akan segera tersedia');
        break;
      case 'print':
        context.showSuccessSnackBar('Fitur print akan segera tersedia');
        break;
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'paid':
        return Colors.blue;
      case 'processing':
        return Colors.purple;
      case 'shipped':
        return Colors.teal;
      case 'delivered':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      case 'failed':
        return Colors.red.shade800;
      default:
        return context.colorScheme.primary;
    }
  }

  String _formatPrice(double price) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(price);
  }
}
