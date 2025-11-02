import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:palmers/core/utils/currency_util.dart';
import 'package:palmers/features/cart/presentation/bloc/cart_items_bloc.dart';
import 'package:palmers/features/cart/presentation/bloc/cart_items_event.dart';
import 'package:palmers/features/cart/presentation/bloc/cart_items_state.dart';
import 'package:palmers/core/widgets/app_buttons.dart';
import '../../domain/entities/product_entity.dart';
import '../../../../core/extensions/context_extension.dart';
import '../../../../core/theme/app_spacing.dart';

class ProductCard extends StatefulWidget {
  final ProductEntity product;
  final VoidCallback? onTap;
  final VoidCallback? onFavorite;
  final bool isFavorited;
  final bool showCategory;
  final bool showAddToCart;

  const ProductCard({
    super.key,
    required this.product,
    this.onTap,
    this.onFavorite,
    this.isFavorited = false,
    this.showCategory = true,
    this.showAddToCart = true,
  });

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _elevationAnimation;
  late Animation<Color?> _shadowColorAnimation;

  bool _isPressed = false;
  bool _isAddingToCart = false;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.97).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _elevationAnimation = Tween<double>(begin: 2.0, end: 8.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _shadowColorAnimation =
        ColorTween(
          begin: Colors.black.withOpacity(0.1),
          end: Colors.black.withOpacity(0.2),
        ).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: Curves.easeInOut,
          ),
        );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CartItemsBloc, CartItemsState>(
      listener: (context, state) {
        if (_isAddingToCart) {
          if (state is CartItemsOperationErrorState) {
            setState(() => _isAddingToCart = false);
            context.showErrorSnackBar('Gagal menambahkan ke keranjang');
          } else if (state is CartItemsOperationSuccessState) {
            setState(() => _isAddingToCart = false);
            context.showSuccessSnackBar('Berhasil ditambahkan ke keranjang');
          }
        }
      },
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: GestureDetector(
          onTapDown: (_) {
            setState(() => _isPressed = true);
            _animationController.forward();
          },
          onTapUp: (_) {
            setState(() => _isPressed = false);
            _animationController.reverse();
          },
          onTapCancel: () {
            setState(() => _isPressed = false);
            _animationController.reverse();
          },
          onTap: widget.onTap,
          child: AnimatedBuilder(
            animation: _animationController,
            builder: (context, child) {
              return Transform.scale(
                scale: _scaleAnimation.value,
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  elevation: _isHovered || _isPressed
                      ? _elevationAnimation.value
                      : 2,
                  shadowColor:
                      _shadowColorAnimation.value ??
                      context.colorScheme.primary.withOpacity(0.15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      AppSpacing.borderRadiusLg,
                    ),
                    side: BorderSide(
                      color: _isHovered
                          ? context.colorScheme.primary.withOpacity(0.3)
                          : context.colorScheme.outline.withOpacity(0.1),
                      width: _isHovered ? 1.5 : 0.5,
                    ),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(
                        AppSpacing.borderRadiusLg,
                      ),
                      gradient: _isHovered
                          ? LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                context.colorScheme.surface,
                                context.colorScheme.primaryContainer
                                    .withOpacity(0.05),
                              ],
                            )
                          : null,
                    ),
                    child: Column(
                      children: [
                        _buildProductImage(context),
                        Expanded(child: _buildProductInfo(context)),
                        if (widget.showAddToCart)
                          _buildAddToCartButton(context),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildProductImage(BuildContext context) {
    return Stack(
      children: [
        Container(
          height: 160,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(AppSpacing.borderRadiusLg),
            ),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                context.colorScheme.primary.withOpacity(0.08),
                context.colorScheme.secondary.withOpacity(0.08),
              ],
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(AppSpacing.borderRadiusLg),
            ),
            child: widget.product.primaryImage?.url != null
                ? CachedNetworkImage(
                    imageUrl: widget.product.primaryImage!.url,
                    fit: BoxFit.cover,
                    placeholder: (context, url) =>
                        _buildImagePlaceholder(context),
                    errorWidget: (context, url, error) =>
                        _buildImagePlaceholder(context),
                  )
                : _buildImagePlaceholder(context),
          ),
        ),

        if (widget.product.hasDiscount)
          Positioned(
            top: AppSpacing.sm,
            left: AppSpacing.sm,
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Colors.red, Colors.redAccent],
                ),
                borderRadius: BorderRadius.circular(AppSpacing.borderRadius),
                boxShadow: [
                  BoxShadow(
                    color: Colors.red.withOpacity(0.4),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                '-${widget.product.discountPercentage.toStringAsFixed(0)}%',
                style: context.textTheme.labelSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                ),
              ),
            ),
          ),

        if (!widget.product.isInStock)
          Positioned(
            top: AppSpacing.sm,
            right: AppSpacing.sm,
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: context.colorScheme.error.withOpacity(0.9),
                borderRadius: BorderRadius.circular(AppSpacing.borderRadius),
                boxShadow: [
                  BoxShadow(
                    color: context.colorScheme.error.withOpacity(0.3),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                'Habis',
                style: context.textTheme.labelSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 10,
                ),
              ),
            ),
          ),

        if (widget.product.averageRating > 0)
          Positioned(
            bottom: AppSpacing.sm,
            left: AppSpacing.sm,
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.75),
                borderRadius: BorderRadius.circular(AppSpacing.borderRadius),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.star, size: 12, color: Colors.amber),
                  SizedBox(width: AppSpacing.xs / 2),
                  Text(
                    widget.product.averageRating.toStringAsFixed(1),
                    style: context.textTheme.labelSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
          ),

        if (widget.onFavorite != null)
          Positioned(
            top: AppSpacing.sm,
            right: AppSpacing.sm,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: widget.onFavorite,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    widget.isFavorited ? Icons.favorite : Icons.favorite_border,
                    size: 16,
                    color: widget.isFavorited
                        ? Colors.red
                        : context.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildImagePlaceholder(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            context.colorScheme.surfaceContainerHighest,
            context.colorScheme.surfaceContainer,
          ],
        ),
      ),
      child: Center(
        child: Container(
          padding: EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.9),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.shopping_bag_outlined,
            size: 36,
            color: context.colorScheme.primary.withOpacity(0.7),
          ),
        ),
      ),
    );
  }

  Widget _buildProductInfo(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.showCategory && widget.product.category != null) ...[
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs / 2,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    context.colorScheme.primaryContainer.withOpacity(0.5),
                    context.colorScheme.primaryContainer.withOpacity(0.3),
                  ],
                ),
                borderRadius: BorderRadius.circular(AppSpacing.borderRadiusSm),
              ),
              child: Text(
                widget.product.category!.name,
                style: context.textTheme.labelSmall?.copyWith(
                  color: context.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                  fontSize: 9,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            SizedBox(height: AppSpacing.xs),
          ],

          Flexible(
            child: Text(
              widget.product.name,
              style: context.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: context.colorScheme.onSurface,
                fontSize: 13,
                height: 1.2,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),

          SizedBox(height: AppSpacing.sm),

          if (widget.product.hasDiscount) ...[
            Text(
              CurrencyUtil.formatRupiah(widget.product.price),
              style: context.textTheme.bodySmall?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
                fontSize: 11,
                decoration: TextDecoration.lineThrough,
                decorationColor: context.colorScheme.onSurfaceVariant,
              ),
            ),
            SizedBox(height: AppSpacing.xs / 2),
          ],

          Row(
            children: [
              Expanded(
                child: Text(
                  CurrencyUtil.formatRupiah(widget.product.finalPrice),
                  style: context.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: widget.product.hasDiscount
                        ? Colors.red
                        : context.colorScheme.primary,
                    fontSize: 14,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (widget.product.hasDiscount)
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                    vertical: AppSpacing.xs / 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(
                      AppSpacing.borderRadiusSm,
                    ),
                  ),
                  child: Text(
                    'HEMAT',
                    style: context.textTheme.labelSmall?.copyWith(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                      fontSize: 8,
                    ),
                  ),
                ),
            ],
          ),

          SizedBox(height: AppSpacing.sm),

          Row(
            children: [
              Container(
                padding: EdgeInsets.all(AppSpacing.xs / 2),
                decoration: BoxDecoration(
                  color: widget.product.isInStock
                      ? context.colorScheme.tertiary.withOpacity(0.1)
                      : context.colorScheme.error.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.inventory_2_outlined,
                  size: 10,
                  color: widget.product.isInStock
                      ? context.colorScheme.tertiary
                      : context.colorScheme.error,
                ),
              ),
              SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  widget.product.isInStock
                      ? 'Stok: ${widget.product.stock}'
                      : 'Stok habis',
                  style: context.textTheme.bodySmall?.copyWith(
                    color: widget.product.isInStock
                        ? context.colorScheme.onSurfaceVariant
                        : context.colorScheme.error,
                    fontWeight: FontWeight.w500,
                    fontSize: 10,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAddToCartButton(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(
        left: AppSpacing.md,
        right: AppSpacing.md,
        bottom: AppSpacing.md,
        top: AppSpacing.sm,
      ),
      child: AppButton(
        // text: _isAddingToCart
        //     ? 'Menambah...'
        //     : widget.product.isInStock
        //     ? 'Tambah ke Keranjang'
        //     : 'Stok Habis',
        text: "",
        icon: _isAddingToCart
            ? SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: context.colorScheme.onPrimary,
                ),
              )
            : Icon(
                widget.product.isInStock
                    ? Icons.add_shopping_cart_outlined
                    : Icons.block,
                size: 20,
              ),
        onPressed: widget.product.isInStock && !_isAddingToCart
            ? _addToCart
            : null,
        isLoading: _isAddingToCart,
        backgroundColor: widget.product.isInStock
            ? null
            : context.colorScheme.onSurfaceVariant,
        size: const Size(double.infinity, 32),
      ),
    );
  }

  void _addToCart() {
    if (_isAddingToCart || !widget.product.isInStock) return;

    setState(() => _isAddingToCart = true);

    context.read<CartItemsBloc>().add(
      AddToCartEvent(productId: widget.product.id, quantity: 1),
    );
  }
}
