import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palmers/core/extensions/navigation_extension.dart';
import 'package:palmers/core/mixins/error_handler_mixin.dart';
import 'package:palmers/core/widgets/app_empty_state_widget.dart';
import 'package:palmers/core/widgets/app_scroll_to_top_button.dart';
import 'package:palmers/core/widgets/app_sliver_app_bar.dart';
import '../../../../core/extensions/context_extension.dart';
import '../bloc/order_bloc.dart';
import '../bloc/order_event.dart';
import '../bloc/order_state.dart';
import '../widgets/order_card.dart';
import '../widgets/order_list_skeleton.dart';

class OrderListPage extends StatefulWidget {
  const OrderListPage({super.key});

  @override
  State<OrderListPage> createState() => _OrderListPageState();
}

class _OrderListPageState extends State<OrderListPage>
    with TickerProviderStateMixin, ErrorHandlerMixin {
  final ScrollController _scrollController = ScrollController();
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _initializeAnimations();
    context.read<OrderBloc>().add(const LoadOrdersEvent(refresh: true));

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

  void _onScroll() {
    if (_isBottom) {
      context.read<OrderBloc>().add(LoadMoreOrdersEvent());
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.9);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colorScheme.surface,
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          AppSliverAppBar(
            title: 'Pesanan Saya',
            titleAnimation: _fadeAnimation,
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: _refreshOrders,
                tooltip: 'Refresh',
              ),
              const SizedBox(width: 8),
            ],
          ),
          _buildOrderContent(),
        ],
      ),
      floatingActionButton: _buildFloatingActionButton(),
    );
  }

  Widget _buildOrderContent() {
    return BlocConsumer<OrderBloc, OrderState>(
      listener: (context, state) {
        if (state is OrderErrorState) {
          if (state.existingOrders?.isNotEmpty != true) {
            context.showErrorSnackBar(state.message);
          }
        }
      },
      builder: (context, state) {
        return switch (state) {
          OrderInitialState() => _buildLoadingSkeletons(),
          OrderLoadingState() => _buildLoadingSkeletons(),
          OrderLoadedState() => _buildLoadedContent(state),
          OrderErrorState() => _buildErrorContent(state),
          _ => _buildLoadingSkeletons(),
        };
      },
    );
  }

  Widget _buildLoadedContent(OrderLoadedState state) {
    if (state.orders.isEmpty) {
      return _buildEmptyState().toSliver();
    }

    return SliverList(
      delegate: SliverChildBuilderDelegate((context, index) {
        if (index < state.orders.length) {
          final order = state.orders[index];
          return Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              index == 0 ? 8 : 4,
              16,
              index == state.orders.length - 1 ? 16 : 4,
            ),
            child: OrderCard(
              order: order,
              onTap: () => context.goToOrderDetail(order.id.toString()),
            ),
          );
        } else if (state.isLoadingMore) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        return null;
      }, childCount: state.orders.length + (state.isLoadingMore ? 1 : 0)),
    );
  }

  AppEmptyStateWidget _buildEmptyState() {
    return AppEmptyStateWidget(
      title: 'Belum Ada Pesanan',
      message: 'Anda belum memiliki pesanan apapun.\nAyo mulai berbelanja!',
      type: EmptyStateType.order,
    );
  }

  Widget _buildErrorContent(OrderErrorState state) {
    if (state.existingOrders?.isNotEmpty == true) {
      return _buildContentWithError(state);
    }

    return getErrorSliverFromMessage(
      state.message,
      onRetry: _refreshOrders,
      showBackButton: false,
    );
  }

  Widget _buildContentWithError(OrderErrorState state) {
    final orders = state.existingOrders!;

    return SliverMainAxisGroup(
      slivers: [
        SliverList(
          delegate: SliverChildBuilderDelegate((context, index) {
            final order = orders[index];
            return Padding(
              padding: EdgeInsets.fromLTRB(16, index == 0 ? 8 : 4, 16, 4),
              child: OrderCard(
                order: order,
                onTap: () => context.goToOrderDetail(order.id.toString()),
              ),
            );
          }, childCount: orders.length),
        ),
        SliverToBoxAdapter(
          child: buildLoadMoreErrorFooter(
            context,
            state.message,
            onRetry: _refreshOrders,
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingSkeletons() {
    return const OrderListSkeleton();
  }

  Widget _buildFloatingActionButton() {
    return BlocBuilder<OrderBloc, OrderState>(
      builder: (context, state) {
        if (state is OrderLoadedState && state.orders.isNotEmpty) {
          return AppScrollToTopButton(
            scrollController: _scrollController,
            shouldShow: () => state.orders.isNotEmpty,
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  void _refreshOrders() {
    context.read<OrderBloc>().add(const RefreshOrdersEvent());
  }
}
