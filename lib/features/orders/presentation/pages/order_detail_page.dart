import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palmers/core/extensions/navigation_extension.dart';
import 'package:palmers/core/mixins/error_handler_mixin.dart';
import 'package:palmers/core/widgets/app_sliver_app_bar.dart';
import '../../../../core/extensions/context_extension.dart';
import '../../../../core/di/injection_container.dart';
import '../bloc/order_detail_bloc.dart';
import '../bloc/order_detail_event.dart';
import '../bloc/order_detail_state.dart';
import '../widgets/order_detail_content.dart';
import '../widgets/order_detail_skeleton.dart';

class OrderDetailPage extends StatelessWidget {
  final String orderId;
  const OrderDetailPage({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          getIt<OrderDetailBloc>()
            ..add(LoadOrderDetailEvent(orderId: int.tryParse(orderId) ?? 0)),
      child: _OrderDetailView(orderId: orderId),
    );
  }
}

class _OrderDetailView extends StatefulWidget {
  final String orderId;
  const _OrderDetailView({required this.orderId});

  @override
  State<_OrderDetailView> createState() => _OrderDetailViewState();
}

class _OrderDetailViewState extends State<_OrderDetailView>
    with TickerProviderStateMixin, ErrorHandlerMixin {
  final ScrollController _scrollController = ScrollController();
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  late int _orderId;

  @override
  void initState() {
    super.initState();
    _orderId = int.tryParse(widget.orderId) ?? 0;
    _initializeAnimations();
    _fadeController.forward();
  }

  void _initializeAnimations() {
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colorScheme.surface,
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          AppSliverAppBar(
            title: 'Detail Pesanan',
            titleAnimation: _fadeAnimation,
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () => _refreshOrderDetail(context),
                tooltip: 'Refresh',
              ),
              const SizedBox(width: 8),
            ],
          ),
          _buildOrderDetailContent(),
        ],
      ),
    );
  }

  Widget _buildOrderDetailContent() {
    return BlocConsumer<OrderDetailBloc, OrderDetailState>(
      listener: (context, state) {
        if (state is OrderDetailErrorState) {
          context.showErrorSnackBar(state.message);
        } else if (state is PaymentResumedState) {
          final paymentData = state.paymentData;
          context.goToPayment(
            orderId: paymentData.orderId,
            snapToken: paymentData.snapToken,
            redirectUrl: paymentData.redirectUrl,
          );
        }
      },
      builder: (context, state) {
        return switch (state) {
          OrderDetailInitialState() => _buildLoadingSkeleton(),
          OrderDetailLoadingState() => _buildLoadingSkeleton(),
          OrderDetailLoadedState() => _buildLoadedContent(state),
          OrderDetailErrorState() => _buildErrorContent(state),
          PaymentResumedState() => _buildLoadingSkeleton(),
          _ => _buildLoadingSkeleton(),
        };
      },
    );
  }

  Widget _buildLoadedContent(OrderDetailLoadedState state) {
    return SliverToBoxAdapter(
      child: OrderDetailContent(
        order: state.order,
        isResumingPayment: state.isResumingPayment,
        onResumePayment: () => _resumePayment(context),
        onTrackOrder: () => _trackOrder(context, state.order.id),
        onRateProduct: (productId) => _rateProduct(context, productId),
      ),
    );
  }

  Widget _buildErrorContent(OrderDetailErrorState state) {
    return getErrorSliverFromMessage(
      state.message,
      onRetry: () => _refreshOrderDetail(context),
      showBackButton: true,
    );
  }

  Widget _buildLoadingSkeleton() {
    return const SliverToBoxAdapter(child: OrderDetailSkeleton());
  }

  void _refreshOrderDetail(BuildContext context) {
    context.read<OrderDetailBloc>().add(
      RefreshOrderDetailEvent(orderId: _orderId),
    );
  }

  void _resumePayment(BuildContext context) {
    context.read<OrderDetailBloc>().add(ResumePaymentEvent(orderId: _orderId));
  }

  void _trackOrder(BuildContext context, int orderId) {
    context.goToOrderTracking(orderId.toString());
  }

  void _rateProduct(BuildContext context, int productId) {
    context.goToRatingUpsert(productId: productId);
  }
}
