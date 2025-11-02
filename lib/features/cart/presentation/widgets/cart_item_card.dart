import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:palmers/core/extensions/context_extension.dart';
import 'package:palmers/core/theme/app_spacing.dart';
import 'package:palmers/core/theme/app_text_style.dart';
import 'package:palmers/core/widgets/app_buttons.dart';
import 'package:palmers/core/widgets/app_loading_widget.dart';
import 'package:palmers/core/utils/currency_util.dart';
import '../../domain/entities/cart_entity.dart';

class CartItemCard extends StatefulWidget {
  final CartItemEntity item;
  final Function(int quantity) onQuantityChanged;
  final VoidCallback onRemove;
  final VoidCallback? onTap;

  const CartItemCard({
    super.key,
    required this.item,
    required this.onQuantityChanged,
    required this.onRemove,
    this.onTap,
  });

  @override
  State<CartItemCard> createState() => _CartItemCardState();
}

class _CartItemCardState extends State<CartItemCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.98).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    setState(() => _isPressed = true);
    _animationController.reverse();
  }

  void _handleTapUp(TapUpDetails details) {
    setState(() => _isPressed = false);
    _animationController.forward();
  }

  void _handleTapCancel() {
    setState(() => _isPressed = false);
    _animationController.forward();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: GestureDetector(
        onTapDown: _handleTapDown,
        onTapUp: _handleTapUp,
        onTapCancel: _handleTapCancel,
        onTap: widget.onTap,
        child: AnimatedBuilder(
          animation: _scaleAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: _scaleAnimation.value,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                decoration: BoxDecoration(
                  color: context.colorScheme.surface,
                  borderRadius: context.defaultBorderRadius,
                  border: Border.all(
                    color: _isPressed
                        ? context.colorScheme.primary.withOpacity(0.3)
                        : context.colorScheme.outline.withOpacity(0.2),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: context.colorScheme.primary.withOpacity(
                        _isPressed ? 0.15 : 0.08,
                      ),
                      blurRadius: _isPressed ? 8 : 12,
                      offset: Offset(0, _isPressed ? 2 : 4),
                    ),
                  ],
                ),
                child: Padding(
                  padding: context.defaultPadding,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildProductImage(context),
                      context.defaultSpacing,
                      Expanded(child: _buildProductInfo(context)),
                      context.smallSpacing,
                      _buildQuantityControls(context),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildProductImage(BuildContext context) {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        borderRadius: context.smallBorderRadius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            context.colorScheme.surfaceContainer,
            context.colorScheme.surfaceContainerHigh,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: context.smallBorderRadius,
        child: widget.item.product.primaryImage?.url != null
            ? CachedNetworkImage(
                imageUrl: widget.item.product.primaryImage!.url,
                fit: BoxFit.cover,
                placeholder: (context, url) => _buildImagePlaceholder(),
                errorWidget: (context, url, error) => _buildImagePlaceholder(),
                fadeInDuration: const Duration(milliseconds: 300),
              )
            : _buildImagePlaceholder(),
      ),
    );
  }

  Widget _buildImagePlaceholder() {
    return const AppShimmerWidget(
      child: Center(
        child: Icon(Icons.shopping_bag_outlined, size: 32, color: Colors.white),
      ),
    );
  }

  Widget _buildProductInfo(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Text(
          widget.item.product.name,
          style: AppTextStyles.titleMedium.copyWith(
            fontWeight: FontWeight.bold,
            color: context.colorScheme.onSurface,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),

        context.smallSpacing,

        if (widget.item.product.category != null) ...[
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: context.colorScheme.primaryContainer.withOpacity(0.8),
              borderRadius: BorderRadius.circular(AppSpacing.sm),
              border: Border.all(
                color: context.colorScheme.primary.withOpacity(0.3),
              ),
            ),
            child: Text(
              widget.item.product.category!.name,
              style: AppTextStyles.labelSmall.copyWith(
                color: context.colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          context.smallSpacing,
        ],

        if (widget.item.product.hasDiscount) ...[
          Text(
            CurrencyUtil.formatRupiah(widget.item.product.price),
            style: AppTextStyles.discountText.copyWith(
              color: context.colorScheme.onSurfaceVariant,
              fontSize: 12,
            ),
          ),
        ],

        Text(
          CurrencyUtil.formatRupiah(widget.item.price),
          style: AppTextStyles.priceText.copyWith(
            fontWeight: FontWeight.bold,
            color: widget.item.product.hasDiscount
                ? context.colorScheme.error
                : context.colorScheme.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildQuantityControls(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppIconButton(
          icon: Icons.delete_outline,
          onPressed: widget.onRemove,
          backgroundColor: context.colorScheme.errorContainer.withOpacity(0.5),
          foregroundColor: context.colorScheme.error,
          size: 18,
          tooltip: 'Hapus dari keranjang',
        ),

        context.smallSpacing,

        Container(
          decoration: BoxDecoration(
            border: Border.all(
              color: context.colorScheme.outline.withOpacity(0.3),
            ),
            borderRadius: context.smallBorderRadius,
            color: context.colorScheme.surfaceContainer,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildQuantityButton(
                context,
                Icons.add,
                () => widget.onQuantityChanged(widget.item.quantity + 1),
                isTop: true,
              ),

              Container(
                width: 40,
                height: 32,
                decoration: BoxDecoration(
                  border: Border.symmetric(
                    horizontal: BorderSide(
                      color: context.colorScheme.outline.withOpacity(0.3),
                    ),
                  ),
                  color: context.colorScheme.surface,
                ),
                child: Center(
                  child: Text(
                    widget.item.quantity.toString(),
                    style: AppTextStyles.titleSmall.copyWith(
                      fontWeight: FontWeight.bold,
                      color: context.colorScheme.onSurface,
                    ),
                  ),
                ),
              ),

              _buildQuantityButton(
                context,
                Icons.remove,
                widget.item.quantity > 1
                    ? () => widget.onQuantityChanged(widget.item.quantity - 1)
                    : null,
                isBottom: true,
                isEnabled: widget.item.quantity > 1,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildQuantityButton(
    BuildContext context,
    IconData icon,
    VoidCallback? onPressed, {
    bool isTop = false,
    bool isBottom = false,
    bool isEnabled = true,
  }) {
    return SizedBox(
      width: 40,
      height: 32,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.vertical(
            top: isTop ? const Radius.circular(AppSpacing.sm) : Radius.zero,
            bottom: isBottom
                ? const Radius.circular(AppSpacing.sm)
                : Radius.zero,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: isEnabled
                  ? context.colorScheme.primaryContainer.withOpacity(0.5)
                  : context.colorScheme.surfaceContainer,
            ),
            child: Center(
              child: Icon(
                icon,
                size: 16,
                color: isEnabled
                    ? context.colorScheme.primary
                    : context.colorScheme.onSurfaceVariant.withOpacity(0.5),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
