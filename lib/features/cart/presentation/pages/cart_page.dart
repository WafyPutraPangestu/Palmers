import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palmers/core/extensions/context_extension.dart';
import 'package:palmers/core/extensions/navigation_extension.dart';
import 'package:palmers/core/theme/app_spacing.dart';
import 'package:palmers/core/theme/app_text_style.dart';
import 'package:palmers/core/utils/currency_util.dart';
import 'package:palmers/core/widgets/app_buttons.dart';
import 'package:palmers/core/widgets/app_sliver_app_bar.dart';
import 'package:palmers/core/widgets/app_loading_widget.dart';
import 'package:palmers/core/widgets/app_dialog.dart';
import 'package:palmers/features/cart/domain/entities/cart_entity.dart';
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
    with SingleTickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  Set<int> selectedCartItemIds = {};
  bool selectAllMode = false;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _scrollController.addListener(_onScroll);

    context.read<CartItemsBloc>().add(const LoadCartItemsEvent());
    context.read<CartSummaryBloc>().add(const LoadCartSummaryEvent());

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _initializeAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: Curves.easeOutBack,
          ),
        );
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

  void _toggleSelectAll(List<CartItemEntity> items) {
    setState(() {
      if (selectAllMode && selectedCartItemIds.length == items.length) {
        selectedCartItemIds.clear();
        selectAllMode = false;
      } else {
        selectedCartItemIds = items.map((item) => item.id).toSet();
        selectAllMode = true;
      }
    });
  }

  void _toggleItemSelection(int itemId) {
    setState(() {
      if (selectedCartItemIds.contains(itemId)) {
        selectedCartItemIds.remove(itemId);
      } else {
        selectedCartItemIds.add(itemId);
      }
      selectAllMode = false;
    });
  }

  Map<String, dynamic> _calculateSelectedSummary(List<CartItemEntity> items) {
    final selectedItems = items
        .where((item) => selectedCartItemIds.contains(item.id))
        .toList();

    final totalPrice = selectedItems.fold<double>(
      0,
      (sum, item) => sum + (item.price * item.quantity),
    );

    final totalQuantity = selectedItems.fold<int>(
      0,
      (sum, item) => sum + item.quantity,
    );

    return {
      'items': selectedItems,
      'totalPrice': totalPrice,
      'totalQuantity': totalQuantity,
      'totalItems': selectedItems.length,
    };
  }

  void _recalculateSelectedTotal() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colorScheme.surface,
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: CustomScrollView(
            controller: _scrollController,
            slivers: [
              AppSliverAppBar(
                automaticallyImplyLeading: false,
                expandedHeight: 50,
                title: 'Keranjang Belanja',
                titleAnimation: _fadeAnimation,
                actions: [
                  BlocBuilder<CartItemsBloc, CartItemsState>(
                    builder: (context, state) {
                      if (state is CartItemsLoadedState &&
                          state.items.isNotEmpty) {
                        return PopupMenuButton<String>(
                          icon: Icon(
                            Icons.more_vert,
                            color: context.colorScheme.onPrimary,
                          ),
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
                  context.defaultSpacing,
                ],
              ),
              _buildCartContent(),
            ],
          ),
        ),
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
          _ => _buildLoadingSkeletons(),
        };
      },
    );
  }

  Widget _buildLoadingSkeletons() {
    return const CartSkeleton();
  }

  Widget _buildErrorContent(CartItemsErrorState state) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: context.defaultPadding,
        child: Column(
          children: [
            context.extraLargeSpacing,
            Icon(
              Icons.error_outline,
              size: 64,
              color: context.colorScheme.error,
            ),
            context.defaultSpacing,
            Text(
              'Terjadi Kesalahan',
              style: AppTextStyles.headlineMedium.copyWith(
                color: context.colorScheme.onSurface,
                fontWeight: FontWeight.bold,
              ),
            ),
            context.smallSpacing,
            Text(
              state.message,
              style: AppTextStyles.bodyLarge.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            context.largeSpacing,
            AppButton(
              text: 'Coba Lagi',
              onPressed: _refreshCart,
              icon: Icon(Icons.refresh, color: context.colorScheme.onPrimary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadedContent(CartItemsLoadedState state) {
    if (state.items.isEmpty) {
      return _buildEmptyCart();
    }

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Checkbox(
                  value:
                      selectAllMode &&
                      selectedCartItemIds.length == state.items.length,
                  onChanged: (_) => _toggleSelectAll(state.items),
                  activeColor: context.colorScheme.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: context.smallBorderRadius,
                  ),
                ),
                context.smallSpacing,
                Text(
                  'Pilih Semua (${state.items.length})',
                  style: AppTextStyles.titleMedium.copyWith(
                    fontWeight: FontWeight.w600,
                    color: context.colorScheme.onSurface,
                  ),
                ),
                const Spacer(),
                if (selectedCartItemIds.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: context.colorScheme.primaryContainer,
                      borderRadius: context.smallBorderRadius,
                    ),
                    child: Text(
                      '${selectedCartItemIds.length} dipilih',
                      style: AppTextStyles.labelMedium.copyWith(
                        color: context.colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),

        SliverToBoxAdapter(
          child: Padding(
            padding: context.defaultPadding,
            child: selectedCartItemIds.isNotEmpty
                ? _buildSelectedSummaryCard(state.items)
                : BlocBuilder<CartSummaryBloc, CartSummaryState>(
                    builder: (context, summaryState) {
                      if (summaryState is CartSummaryLoadedState) {
                        return CartSummaryCard(summary: summaryState.summary);
                      }
                      return const AppLoadingWidget();
                    },
                  ),
          ),
        ),

        SliverList.builder(
          itemCount: state.items.length + (state.isLoadingMore ? 1 : 0),
          itemBuilder: (context, index) {
            if (index < state.items.length) {
              final item = state.items[index];
              return AnimatedContainer(
                duration: Duration(milliseconds: 300 + (index * 50)),
                curve: Curves.easeOutBack,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  child: Row(
                    children: [
                      Checkbox(
                        value: selectedCartItemIds.contains(item.id),
                        onChanged: (_) => _toggleItemSelection(item.id),
                        activeColor: context.colorScheme.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: context.smallBorderRadius,
                        ),
                      ),
                      Expanded(
                        child: CartItemCard(
                          item: item,
                          onQuantityChanged: (quantity) {
                            context.read<CartItemsBloc>().add(
                              UpdateCartItemEvent(
                                productId: item.product.id,
                                quantity: quantity,
                              ),
                            );
                            _recalculateSelectedTotal();
                          },
                          onRemove: () {
                            _showRemoveItemConfirmation(
                              item.product.id,
                              item.product.name,
                            );
                          },
                          onTap: () =>
                              context.goToProductDetail(item.product.slug),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            } else {
              return Padding(
                padding: context.defaultPadding,
                child: const AppLoadingWidget(
                  message: 'Memuat lebih banyak...',
                ),
              );
            }
          },
        ),

        SliverToBoxAdapter(child: SizedBox(height: AppSpacing.huge + 52)),
      ],
    );
  }

  Widget _buildEmptyCart() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: context.defaultPadding,
        child: Column(
          children: [
            context.extraLargeSpacing,
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    context.colorScheme.primary.withOpacity(0.1),
                    context.colorScheme.secondary.withOpacity(0.1),
                  ],
                ),
                borderRadius: context.largeBorderRadius,
              ),
              child: Icon(
                Icons.shopping_cart_outlined,
                size: 64,
                color: context.colorScheme.primary,
              ),
            ),
            context.largeSpacing,
            Text(
              'Keranjang Kosong',
              style: AppTextStyles.headlineMedium.copyWith(
                color: context.colorScheme.onSurface,
                fontWeight: FontWeight.bold,
              ),
            ),
            context.smallSpacing,
            Text(
              'Belum ada produk di keranjang Anda.\nMulai berbelanja sekarang!',
              style: AppTextStyles.bodyLarge.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            context.largeSpacing,
            AppButton(
              text: 'Mulai Belanja',
              onPressed: () => context.goToProducts(),
              icon: Icon(
                Icons.shopping_bag_outlined,
                color: context.colorScheme.onPrimary,
              ),
              size: const Size.fromHeight(AppSpacing.huge + 4),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectedSummaryCard(List<CartItemEntity> items) {
    final selectedSummary = _calculateSelectedSummary(items);
    final totalPrice = selectedSummary['totalPrice'] as double;
    final totalQuantity = selectedSummary['totalQuantity'] as int;
    final totalItems = selectedSummary['totalItems'] as int;

    return Card(
      elevation: 4,
      shadowColor: context.colorScheme.primary.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: context.defaultBorderRadius),
      child: Container(
        padding: context.defaultPadding,
        decoration: BoxDecoration(
          borderRadius: context.defaultBorderRadius,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              context.colorScheme.primaryContainer.withOpacity(0.3),
              context.colorScheme.secondaryContainer.withOpacity(0.2),
            ],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.check_circle,
                  color: context.colorScheme.primary,
                  size: 24,
                ),
                context.smallSpacing,
                Text(
                  'Item Terpilih',
                  style: AppTextStyles.titleLarge.copyWith(
                    fontWeight: FontWeight.bold,
                    color: context.colorScheme.primary,
                  ),
                ),
              ],
            ),
            context.defaultSpacing,
            _buildSummaryRow(
              context,
              'Total Item',
              '$totalItems produk',
              Icons.inventory_2_outlined,
            ),
            context.smallSpacing,
            _buildSummaryRow(
              context,
              'Total Kuantitas',
              '$totalQuantity pcs',
              Icons.add_shopping_cart_outlined,
            ),
            context.defaultSpacing,
            Divider(
              color: context.colorScheme.outline.withOpacity(0.5),
              thickness: 1,
            ),
            context.defaultSpacing,
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.payments_outlined,
                      color: context.colorScheme.primary,
                      size: 20,
                    ),
                    context.smallSpacing,
                    Text(
                      'Total Terpilih',
                      style: AppTextStyles.titleMedium.copyWith(
                        fontWeight: FontWeight.w600,
                        color: context.colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
                Text(
                  CurrencyUtil.formatRupiah(totalPrice),
                  style: AppTextStyles.headlineSmall.copyWith(
                    fontWeight: FontWeight.bold,
                    color: context.colorScheme.primary,
                  ),
                ),
              ],
            ),
            if (totalItems > 0) ...[
              context.smallSpacing,
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: context.colorScheme.surfaceContainer,
                  borderRadius: context.smallBorderRadius,
                  border: Border.all(
                    color: context.colorScheme.outline.withOpacity(0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 16,
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                    context.smallSpacing,
                    Expanded(
                      child: Text(
                        'Total berdasarkan item yang dipilih',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: context.colorScheme.onSurfaceVariant,
                          fontStyle: FontStyle.italic,
                        ),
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

  Widget _buildSummaryRow(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(icon, color: context.colorScheme.onSurfaceVariant, size: 18),
            context.smallSpacing,
            Text(
              label,
              style: AppTextStyles.bodyMedium.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        Text(
          value,
          style: AppTextStyles.bodyMedium.copyWith(
            fontWeight: FontWeight.w600,
            color: context.colorScheme.onSurface,
          ),
        ),
      ],
    );
  }

  Widget _buildBottomCheckout() {
    return BlocBuilder<CartSummaryBloc, CartSummaryState>(
      builder: (context, summaryState) {
        return BlocBuilder<CartItemsBloc, CartItemsState>(
          builder: (context, itemsState) {
            if (summaryState is CartSummaryLoadedState &&
                itemsState is CartItemsLoadedState &&
                itemsState.items.isNotEmpty) {
              final selectedSummary = _calculateSelectedSummary(
                itemsState.items,
              );
              final selectedItems =
                  selectedSummary['items'] as List<CartItemEntity>;
              final selectedTotal = selectedSummary['totalPrice'] as double;

              return AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: context.defaultPadding,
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
                      if (selectedItems.isNotEmpty) ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Total Terpilih',
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    color: context.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                Text(
                                  CurrencyUtil.formatRupiah(selectedTotal),
                                  style: AppTextStyles.headlineSmall.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: context.colorScheme.primary,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: context.colorScheme.primaryContainer,
                                borderRadius: context.smallBorderRadius,
                              ),
                              child: Text(
                                '${selectedItems.length} item(s) dipilih',
                                style: AppTextStyles.labelMedium.copyWith(
                                  color: context.colorScheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        context.defaultSpacing,
                        AppButton(
                          text: 'Checkout (${selectedItems.length} item)',
                          onPressed: _proceedToCheckout,
                          size: const Size.fromHeight(AppSpacing.huge + 4),
                          icon: Icon(
                            Icons.shopping_cart_checkout,
                            color: context.colorScheme.onPrimary,
                          ),
                        ),
                      ] else ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Total Belanja',
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    color: context.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                Text(
                                  CurrencyUtil.formatRupiah(
                                    summaryState.summary.totalPrice,
                                  ),
                                  style: AppTextStyles.headlineSmall.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: context.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: context.colorScheme.surfaceContainer,
                                borderRadius: context.smallBorderRadius,
                              ),
                              child: Text(
                                '${summaryState.summary.totalItems} item(s)',
                                style: AppTextStyles.labelMedium.copyWith(
                                  color: context.colorScheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        context.defaultSpacing,
                        AppButton(
                          text: 'Pilih item untuk checkout',
                          onPressed: null,
                          size: const Size.fromHeight(AppSpacing.huge + 4),
                        ),
                        context.smallSpacing,
                        Text(
                          'Pilih minimal 1 item untuk melanjutkan checkout',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: context.colorScheme.onSurfaceVariant,
                            fontStyle: FontStyle.italic,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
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

  void _proceedToCheckout() {
    if (selectedCartItemIds.isEmpty) {
      context.showErrorSnackBar('Pilih minimal 1 item untuk checkout');
      return;
    }
    context.goToCheckout(selectedCartItemIds: selectedCartItemIds.toList());
  }

  void _showRemoveItemConfirmation(int productId, String productName) {
    AppDialog.showConfirmation(
      context,
      title: 'Hapus Item',
      message:
          'Apakah Anda yakin ingin menghapus "$productName" dari keranjang?',
      confirmText: 'Hapus',
      cancelText: 'Batal',
      isDestructive: true,
    ).then((confirmed) {
      if (confirmed == true) {
        context.read<CartItemsBloc>().add(
          RemoveFromCartEvent(productId: productId),
        );
        setState(() {
          selectedCartItemIds.remove(productId);
        });
      }
    });
  }

  void _showClearCartConfirmation() {
    AppDialog.showConfirmation(
      context,
      title: 'Kosongkan Keranjang',
      message: 'Apakah Anda yakin ingin mengosongkan seluruh keranjang?',
      confirmText: 'Kosongkan',
      cancelText: 'Batal',
      isDestructive: true,
    ).then((confirmed) {
      if (confirmed == true) {
        context.read<CartItemsBloc>().add(const ClearCartEvent());
        setState(() {
          selectedCartItemIds.clear();
          selectAllMode = false;
        });
      }
    });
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
