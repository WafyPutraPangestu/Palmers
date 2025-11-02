import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palmers/core/extensions/context_extension.dart';
import 'package:palmers/core/extensions/navigation_extension.dart';
import 'package:palmers/core/mixins/error_handler_mixin.dart';
import 'package:palmers/core/widgets/app_empty_state_widget.dart';
import 'package:palmers/core/widgets/app_sliver_app_bar.dart';
import 'package:palmers/features/cart/presentation/bloc/cart_items_bloc.dart';
import 'package:palmers/features/cart/presentation/bloc/cart_items_event.dart';
import 'package:palmers/features/cart/presentation/bloc/cart_items_state.dart';
import 'package:palmers/features/cart/presentation/bloc/cart_summary_bloc.dart';
import 'package:palmers/features/cart/presentation/bloc/cart_summary_event.dart';
import 'package:palmers/features/cart/presentation/bloc/cart_summary_state.dart';
import '../widgets/cart_item_card.dart';
import '../widgets/cart_summary_card.dart';
import '../widgets/cart_skeleton.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage>
    with TickerProviderStateMixin, ErrorHandlerMixin {
  final ScrollController _scrollController = ScrollController();
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _scrollController.addListener(_onScroll);

    context.read<CartItemsBloc>().add(const LoadCartItemsEvent());
    context.read<CartSummaryBloc>().add(const LoadCartSummaryEvent());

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
      context.read<CartItemsBloc>().add(const LoadMoreCartItemsEvent());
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
            automaticallyImplyLeading: false,

            title: 'Keranjang Belanja',
            titleAnimation: _fadeAnimation,
            actions: [
              BlocBuilder<CartItemsBloc, CartItemsState>(
                builder: (context, state) {
                  if (state is CartItemsLoadedState && state.items.isNotEmpty) {
                    return PopupMenuButton<String>(
                      icon: const Icon(Icons.more_vert),
                      onSelected: (value) {
                        if (value == 'clear') {
                          _showClearCartConfirmation();
                        }
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem<String>(
                          value: 'clear',
                          child: Row(
                            children: [
                              Icon(Icons.clear_all, size: 20),
                              SizedBox(width: 8),
                              Text('Kosongkan Keranjang'),
                            ],
                          ),
                        ),
                      ],
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
              const SizedBox(width: 8),
            ],
          ),
          _buildCartContent(),
        ],
      ),
      bottomNavigationBar: _buildBottomCheckout(),
    );
  }

  Widget _buildCartContent() {
    return BlocConsumer<CartItemsBloc, CartItemsState>(
      listener: (context, state) {
        if (state is CartItemsOperationErrorState) {
          context.showErrorSnackBar(state.message);
        } else if (state is CartItemsOperationSuccessState) {
          context.showSuccessSnackBar(state.message);
        }
      },
      builder: (context, state) {
        return switch (state) {
          CartItemsInitialState() => _buildLoadingSkeletons(),
          CartItemsLoadingState() => _buildLoadingSkeletons(),
          CartItemsLoadedState() => _buildLoadedContent(state),
          CartItemsErrorState() => _buildErrorContent(state),
          CartItemsOperationErrorState() => _buildOperationErrorContent(state),
          CartItemsOperationSuccessState() => _buildOperationSuccessContent(
            state,
          ),
          _ => _buildLoadingSkeletons(),
        };
      },
    );
  }

  Widget _buildLoadedContent(CartItemsLoadedState state) {
    if (state.items.isEmpty) {
      return _buildEmptyCart().toSliver();
    }

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: BlocBuilder<CartSummaryBloc, CartSummaryState>(
              builder: (context, summaryState) {
                if (summaryState is CartSummaryLoadedState) {
                  return CartSummaryCard(summary: summaryState.summary);
                } else if (summaryState is CartSummaryLoadingState) {
                  return const Center(child: CircularProgressIndicator());
                } else if (summaryState is CartSummaryErrorState) {
                  if (summaryState.existingSummary != null) {
                    return CartSummaryCard(
                      summary: summaryState.existingSummary!,
                    );
                  }
                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: context.colorScheme.errorContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Error: ${summaryState.message}',
                      style: TextStyle(
                        color: context.colorScheme.onErrorContainer,
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ),

        SliverList.builder(
          itemCount: state.items.length + (state.isLoadingMore ? 1 : 0),
          itemBuilder: (context, index) {
            if (index < state.items.length) {
              final item = state.items[index];
              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                child: CartItemCard(
                  item: item,
                  onQuantityChanged: (quantity) {
                    context.read<CartItemsBloc>().add(
                      UpdateCartItemEvent(
                        productId: item.product.id,
                        quantity: quantity,
                      ),
                    );
                  },
                  onRemove: () {
                    _showRemoveItemConfirmation(
                      item.product.id,
                      item.product.name,
                    );
                  },
                  onTap: () => context.goToProductDetail(item.product.slug),
                ),
              );
            } else {
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              );
            }
          },
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 100)),
      ],
    );
  }

  AppEmptyStateWidget _buildEmptyCart() {
    return AppEmptyStateWidget.cart(
      onBrowseProducts: () => context.goToProducts(),
    );
  }

  Widget _buildErrorContent(CartItemsErrorState state) {
    if (state.existingItems?.isNotEmpty == true) {
      return _buildContentWithError(state);
    }

    return getErrorSliverFromMessage(
      state.message,
      onRetry: _refreshCart,
      showBackButton: false,
    );
  }

  Widget _buildContentWithError(CartItemsErrorState state) {
    final items = state.existingItems!;

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: BlocBuilder<CartSummaryBloc, CartSummaryState>(
              builder: (context, summaryState) {
                if (summaryState is CartSummaryLoadedState) {
                  return CartSummaryCard(summary: summaryState.summary);
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ),

        SliverList.builder(
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: CartItemCard(
                item: item,
                onQuantityChanged: (quantity) {
                  context.read<CartItemsBloc>().add(
                    UpdateCartItemEvent(
                      productId: item.product.id,
                      quantity: quantity,
                    ),
                  );
                },
                onRemove: () {
                  _showRemoveItemConfirmation(
                    item.product.id,
                    item.product.name,
                  );
                },
                onTap: () => context.goToProductDetail(item.product.slug),
              ),
            );
          },
        ),

        SliverToBoxAdapter(
          child: buildLoadMoreErrorFooter(
            context,
            state.message,
            onRetry: _refreshCart,
          ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 100)),
      ],
    );
  }

  Widget _buildOperationErrorContent(CartItemsOperationErrorState state) {
    return const SliverToBoxAdapter(child: SizedBox.shrink());
  }

  Widget _buildOperationSuccessContent(CartItemsOperationSuccessState state) {
    return const SliverToBoxAdapter(child: SizedBox.shrink());
  }

  Widget _buildLoadingSkeletons() {
    return const CartSkeleton();
  }

  Widget _buildBottomCheckout() {
    return BlocBuilder<CartSummaryBloc, CartSummaryState>(
      builder: (context, summaryState) {
        return BlocBuilder<CartItemsBloc, CartItemsState>(
          builder: (context, itemsState) {
            if (summaryState is CartSummaryLoadedState &&
                itemsState is CartItemsLoadedState &&
                itemsState.items.isNotEmpty) {
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: context.colorScheme.surface,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Total Belanja',
                                style: context.textTheme.bodyMedium?.copyWith(
                                  color: context.colorScheme.onSurfaceVariant,
                                ),
                              ),
                              Text(
                                _formatPrice(summaryState.summary.totalPrice),
                                style: context.textTheme.headlineSmall
                                    ?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: context.colorScheme.primary,
                                    ),
                              ),
                            ],
                          ),
                          Text(
                            '${summaryState.summary.totalItems} item(s)',
                            style: context.textTheme.bodyMedium?.copyWith(
                              color: context.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () =>
                              context.goToCheckout(selectedCartItemIds: [1]),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            'Checkout (${summaryState.summary.totalItems} item)',
                            style: context.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: context.colorScheme.onPrimary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }
            return const SizedBox.shrink();
          },
        );
      },
    );
  }

  void _showRemoveItemConfirmation(int productId, String productName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Item'),
        content: Text(
          'Apakah Anda yakin ingin menghapus "$productName" dari keranjang?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              context.read<CartItemsBloc>().add(
                RemoveFromCartEvent(productId: productId),
              );
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  void _showClearCartConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Kosongkan Keranjang'),
        content: const Text(
          'Apakah Anda yakin ingin mengosongkan seluruh keranjang?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              context.read<CartItemsBloc>().add(const ClearCartEvent());
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Kosongkan'),
          ),
        ],
      ),
    );
  }

  String _formatPrice(double price) {
    if (price >= 1000000) {
      return 'Rp ${(price / 1000000).toStringAsFixed(price % 1000000 == 0 ? 0 : 1)}jt';
    } else if (price >= 1000) {
      return 'Rp ${(price / 1000).toStringAsFixed(price % 1000 == 0 ? 0 : 0)}rb';
    } else {
      return 'Rp ${price.toStringAsFixed(0)}';
    }
  }

  void _refreshCart() {
    context.read<CartItemsBloc>().add(const RefreshCartItemsEvent());
    context.read<CartSummaryBloc>().add(const RefreshCartSummaryEvent());
  }
}
