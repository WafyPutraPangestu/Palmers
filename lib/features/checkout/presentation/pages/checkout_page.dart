import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palmers/core/utils/currency_util.dart';
import 'package:palmers/core/extensions/context_extension.dart';
import 'package:palmers/core/extensions/navigation_extension.dart';
import 'package:palmers/core/theme/app_spacing.dart';
import 'package:palmers/core/theme/app_text_style.dart';
import 'package:palmers/core/widgets/app_buttons.dart';
import 'package:palmers/core/widgets/app_loading_widget.dart';
import 'package:palmers/core/mixins/error_handler_mixin.dart';
import 'package:palmers/features/address/presentation/bloc/address_list_bloc.dart';
import 'package:palmers/features/checkout/domain/entities/checkout_entity.dart';
import 'package:palmers/features/products/presentation/bloc/featured_products_bloc.dart';
import 'package:palmers/features/products/presentation/bloc/featured_products_event.dart';
import '../../../address/presentation/pages/address_selection_page.dart';
import '../../../cart/presentation/bloc/cart_items_bloc.dart';
import '../../../cart/presentation/bloc/cart_items_event.dart';
import '../../../cart/presentation/bloc/cart_summary_bloc.dart';
import '../../../cart/presentation/bloc/cart_summary_event.dart';
import '../bloc/checkout_bloc.dart';
import '../bloc/checkout_event.dart';
import '../bloc/checkout_state.dart';
import '../widgets/checkout_address_card.dart';
import '../widgets/checkout_items_section.dart';
import '../widgets/checkout_summary_card.dart';
import '../widgets/checkout_skeleton.dart';

class CheckoutPage extends StatefulWidget {
  final List<int> selectedCartItemIds;

  const CheckoutPage({super.key, required this.selectedCartItemIds});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage>
    with TickerProviderStateMixin, ErrorHandlerMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();

    context.read<CheckoutBloc>().add(
      LoadCheckoutInitialDataEvent(
        selectedCartItemIds: widget.selectedCartItemIds,
      ),
    );

    _fadeController.forward();
  }

  void _initializeAnimations() {
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(
          CurvedAnimation(parent: _slideController, curve: Curves.easeOutBack),
        );

    _slideController.forward();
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
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: CustomScrollView(
            slivers: [_buildAppBar(), _buildCheckoutContent()],
          ),
        ),
      ),
      bottomNavigationBar: _buildCheckoutButton(),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      automaticallyImplyLeading: true,
      expandedHeight: 120,
      floating: true,
      pinned: true,
      elevation: 0,
      backgroundColor: context.colorScheme.primary,
      foregroundColor: context.colorScheme.onPrimary,
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          'Checkout',
          style: AppTextStyles.titleLarge.copyWith(
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
            color: context.colorScheme.onPrimary,
          ),
        ),
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                context.colorScheme.primary,
                context.colorScheme.primary.withOpacity(0.8),
                context.colorScheme.secondary.withOpacity(0.6),
              ],
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                right: -20,
                top: -20,
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.1),
                  ),
                ),
              ),
              Positioned(
                left: -30,
                bottom: -30,
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.05),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCheckoutContent() {
    return BlocConsumer<CheckoutBloc, CheckoutState>(
      listener: (context, state) {
        if (state is CheckoutErrorState) {
          context.showErrorSnackBar(state.message);
        } else if (state is CheckoutFailedState) {
          context.showErrorSnackBar(state.message);
        } else if (state is CheckoutSuccessState) {
          context.showSuccessSnackBar('Checkout berhasil!');

          Future.delayed(const Duration(milliseconds: 500), () {
            if (mounted) {
              _refreshCartData();
              context.read<FeaturedProductsBloc>().add(
                const LoadFeaturedProductsEvent(),
              );
              Future.delayed(const Duration(milliseconds: 1000), () {
                if (mounted) {
                  _navigateToPayment(state.result);
                }
              });
            }
          });
        }
      },
      builder: (context, state) {
        return switch (state) {
          CheckoutInitialState() => _buildLoadingSkeletons(),
          CheckoutLoadingState() => _buildLoadingSkeletons(),
          CheckoutLoadedState() => _buildLoadedContent(state),
          CheckoutProcessingState() => _buildProcessingContent(),
          CheckoutErrorState() => _buildErrorContent(state),
          CheckoutFailedState() =>
            state.existingData != null
                ? _buildLoadedContent(state.existingData!)
                : _buildErrorContent(CheckoutErrorState(state.message)),
          CheckoutSuccessState() => _buildSuccessContent(),
          _ => _buildLoadingSkeletons(),
        };
      },
    );
  }

  Widget _buildLoadedContent(CheckoutLoadedState state) {
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: context.defaultPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      color: context.colorScheme.primary,
                      size: 24,
                    ),
                    context.smallSpacing,
                    Text(
                      'Alamat Pengiriman',
                      style: AppTextStyles.titleLarge.copyWith(
                        fontWeight: FontWeight.bold,
                        color: context.colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
                context.defaultSpacing,
                CheckoutAddressCard(
                  selectedAddress: state.selectedAddress,
                  onTap: () => _navigateToAddressSelection(state),
                ),
              ],
            ),
          ),
        ),

        SliverToBoxAdapter(
          child: Padding(
            padding: context.horizontalPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.shopping_cart_outlined,
                      color: context.colorScheme.primary,
                      size: 24,
                    ),
                    context.smallSpacing,
                    Text(
                      'Item Pesanan',
                      style: AppTextStyles.titleLarge.copyWith(
                        fontWeight: FontWeight.bold,
                        color: context.colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
                context.defaultSpacing,
              ],
            ),
          ),
        ),

        CheckoutItemsSection(items: state.items),

        SliverToBoxAdapter(
          child: Padding(
            padding: context.defaultPadding,
            child: CheckoutSummaryCard(
              summary: state.summary,
              shipping: state.shipping,
            ),
          ),
        ),

        const SliverToBoxAdapter(
          child: SizedBox(height: AppSpacing.huge + AppSpacing.xxl),
        ),
      ],
    );
  }

  Widget _buildLoadingSkeletons() {
    return const CheckoutSkeleton();
  }

  Widget _buildProcessingContent() {
    return SliverFillRemaining(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AppLoadingWidget(message: 'Sedang memproses checkout...', size: 60),
          ],
        ),
      ),
    );
  }

  Widget _buildSuccessContent() {
    return SliverFillRemaining(
      child: Center(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 500),
          padding: context.defaultPadding,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: context.colorScheme.tertiary,
                  boxShadow: [
                    BoxShadow(
                      color: context.colorScheme.tertiary.withOpacity(0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.check,
                  color: context.colorScheme.onTertiary,
                  size: 40,
                ),
              ),
              context.largeSpacing,
              Text(
                'Checkout Berhasil!',
                style: AppTextStyles.headlineSmall.copyWith(
                  fontWeight: FontWeight.bold,
                  color: context.colorScheme.tertiary,
                ),
                textAlign: TextAlign.center,
              ),
              context.defaultSpacing,
              Text(
                'Mengarahkan ke halaman pembayaran...',
                style: AppTextStyles.bodyLarge.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorContent(CheckoutErrorState state) {
    return getErrorSliverFromMessage(state.message, onRetry: _refreshCheckout);
  }

  Widget _buildCheckoutButton() {
    return BlocBuilder<CheckoutBloc, CheckoutState>(
      builder: (context, state) {
        if (state is CheckoutLoadedState) {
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
                  Container(
                    padding: context.defaultPadding,
                    decoration: BoxDecoration(
                      color: context.colorScheme.surfaceContainer,
                      borderRadius: context.defaultBorderRadius,
                      border: Border.all(
                        color: context.colorScheme.outline.withOpacity(0.2),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Total Pembayaran',
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: context.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            Text(
                              CurrencyUtil.formatRupiah(
                                state.totalAmountWithShipping,
                              ),
                              style: AppTextStyles.priceText.copyWith(
                                fontWeight: FontWeight.bold,
                                color: context.colorScheme.primary,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.xs,
                          ),
                          decoration: BoxDecoration(
                            color: context.colorScheme.primaryContainer,
                            borderRadius: context.smallBorderRadius,
                          ),
                          child: Text(
                            '${state.summary.totalItems} item',
                            style: AppTextStyles.labelSmall.copyWith(
                              color: context.colorScheme.onPrimaryContainer,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  context.defaultSpacing,
                  AppButton(
                    text: 'Bayar Sekarang',
                    onPressed:
                        state.canProceedToCheckout &&
                            state is! CheckoutProcessingState
                        ? () => _processCheckout(state)
                        : null,
                    isLoading: state is CheckoutProcessingState,
                    size: const Size.fromHeight(AppSpacing.huge + 4),
                    icon: state is! CheckoutProcessingState
                        ? Icon(
                            Icons.payment,
                            color: context.colorScheme.onPrimary,
                            size: 20,
                          )
                        : null,
                  ),
                  if (!state.canProceedToCheckout) ...[
                    context.smallSpacing,
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.sm,
                      ),
                      decoration: BoxDecoration(
                        color: context.colorScheme.errorContainer,
                        borderRadius: context.smallBorderRadius,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.warning_outlined,
                            size: 16,
                            color: context.colorScheme.onErrorContainer,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              state.selectedAddress == null
                                  ? 'Pilih alamat pengiriman terlebih dahulu'
                                  : 'Menghitung ongkos kirim...',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: context.colorScheme.onErrorContainer,
                              ),
                              textAlign: TextAlign.center,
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
        return const SizedBox.shrink();
      },
    );
  }

  void _navigateToAddressSelection(CheckoutLoadedState state) async {
    context.hideKeyboard();
    context.read<CheckoutBloc>().add(const RefreshAddressesEvent());

    await Future.delayed(const Duration(milliseconds: 300));

    final selectedAddressId = await Navigator.of(context).push<int>(
      MaterialPageRoute(
        builder: (context) => BlocProvider.value(
          value: context.read<AddressListBloc>(),
          child: AddressSelectionPage(
            selectedAddressId: state.selectedAddress?.id,
          ),
        ),
      ),
    );

    if (selectedAddressId != null && mounted) {
      context.read<CheckoutBloc>().add(
        SelectAddressEvent(addressId: selectedAddressId),
      );
    }
  }

  void _processCheckout(CheckoutLoadedState state) {
    if (state.selectedAddress == null) {
      context.showErrorSnackBar('Pilih alamat pengiriman terlebih dahulu');
      return;
    }

    context.hideKeyboard();
    context.read<CheckoutBloc>().add(
      ProcessCheckoutEvent(
        selectedCartItemIds: widget.selectedCartItemIds,
        addressId: state.selectedAddress!.id,
      ),
    );
  }

  void _refreshCartData() {
    Future.microtask(() {
          context.read<CartItemsBloc>().add(const RefreshCartItemsEvent());
        })
        .then((_) {
          return Future.delayed(const Duration(milliseconds: 500));
        })
        .then((_) {
          if (mounted) {
            context.read<CartSummaryBloc>().add(
              const RefreshCartSummaryEvent(),
            );
          }
        });
  }

  void _navigateToPayment(CheckoutResultEntity result) {
    context.goToPayment(
      orderId: result.orderId,
      snapToken: result.snapToken,
      redirectUrl: result.redirectUrl,
    );
  }

  void _refreshCheckout() {
    context.read<CheckoutBloc>().add(const RefreshCheckoutEvent());
  }
}
