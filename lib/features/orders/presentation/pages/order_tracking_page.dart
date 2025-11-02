// lib/features/orders/presentation/pages/order_tracking_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palmers/core/mixins/error_handler_mixin.dart';
import 'package:palmers/core/widgets/app_sliver_app_bar.dart';
import '../../../../core/extensions/context_extension.dart';
import '../../../../core/di/injection_container.dart';
import '../bloc/order_tracking_bloc.dart';
import '../bloc/order_tracking_event.dart';
import '../bloc/order_tracking_state.dart';
import '../widgets/order_tracking_content.dart';
import '../widgets/order_tracking_skeleton.dart';

class OrderTrackingPage extends StatefulWidget {
  final String orderId;

  const OrderTrackingPage({super.key, required this.orderId});

  @override
  State<OrderTrackingPage> createState() => _OrderTrackingPageState();
}

class _OrderTrackingPageState extends State<OrderTrackingPage>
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
    return BlocProvider(
      create: (context) =>
          getIt<OrderTrackingBloc>()
            ..add(LoadOrderTrackingEvent(orderId: _orderId)),
      child: Scaffold(
        backgroundColor: context.colorScheme.surface,
        body: CustomScrollView(
          controller: _scrollController,
          slivers: [
            AppSliverAppBar(
              title: 'Lacak Pesanan',
              titleAnimation: _fadeAnimation,
              actions: [
                BlocBuilder<OrderTrackingBloc, OrderTrackingState>(
                  builder: (context, state) {
                    return IconButton(
                      icon: const Icon(Icons.refresh),
                      onPressed: () => _refreshOrderTracking(context),
                      tooltip: 'Refresh',
                    );
                  },
                ),
                const SizedBox(width: 8),
              ],
            ),
            _buildOrderTrackingContent(),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderTrackingContent() {
    return BlocConsumer<OrderTrackingBloc, OrderTrackingState>(
      listener: (context, state) {
        if (state is OrderTrackingErrorState) {
          context.showErrorSnackBar(state.message);
        }
      },
      builder: (context, state) {
        return switch (state) {
          OrderTrackingInitialState() => _buildLoadingSkeleton(),
          OrderTrackingLoadingState() => _buildLoadingSkeleton(),
          OrderTrackingLoadedState() => _buildLoadedContent(state),
          OrderTrackingErrorState() => _buildErrorContent(state),
          _ => _buildLoadingSkeleton(),
        };
      },
    );
  }

  Widget _buildLoadedContent(OrderTrackingLoadedState state) {
    return SliverToBoxAdapter(
      child: OrderTrackingContent(
        order: state.order,
        storeLocation: state.storeLocation,
        userAddress: state.userAddress,
      ),
    );
  }

  Widget _buildErrorContent(OrderTrackingErrorState state) {
    return getErrorSliverFromMessage(
      state.message,
      onRetry: () => _refreshOrderTracking(context),
      showBackButton: true,
    );
  }

  Widget _buildLoadingSkeleton() {
    return const OrderTrackingSkeleton();
  }

  void _refreshOrderTracking(BuildContext context) {
    context.read<OrderTrackingBloc>().add(
      RefreshOrderTrackingEvent(orderId: _orderId),
    );
  }
}
