import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../domain/entities/product_entity.dart';
import '../../../../core/extensions/context_extension.dart';

class ProductListItem extends StatefulWidget {
  final ProductEntity product;
  final VoidCallback? onTap;
  final VoidCallback? onFavorite;
  final bool isFavorited;
  final bool showCategory;

  const ProductListItem({
    super.key,
    required this.product,
    this.onTap,
    this.onFavorite,
    this.isFavorited = false,
    this.showCategory = true,
  });

  @override
  State<ProductListItem> createState() => _ProductListItemState();
}

class _ProductListItemState extends State<ProductListItem>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.98).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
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
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Card(
                elevation: _isPressed ? 1 : 3,
                shadowColor: context.colorScheme.primary.withOpacity(0.1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: _isPressed
                        ? LinearGradient(
                            colors: [
                              context.colorScheme.surfaceContainer,
                              context.colorScheme.surfaceContainerHighest,
                            ],
                          )
                        : null,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        _buildProductImage(context),
                        const SizedBox(width: 16),
                        Expanded(child: _buildProductInfo(context)),
                        const SizedBox(width: 12),
                        _buildTrailingActions(context),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildProductImage(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                context.colorScheme.primary.withOpacity(0.1),
                context.colorScheme.secondary.withOpacity(0.1),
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
            borderRadius: BorderRadius.circular(12),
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

        // Discount badge
        if (widget.product.hasDiscount)
          Positioned(
            top: -2,
            right: -2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: context.colorScheme.surface,
                  width: 1,
                ),
              ),
              child: Text(
                '-${widget.product.discountPercentage.toStringAsFixed(0)}%',
                style: context.textTheme.labelSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 8,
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
            context.colorScheme.primary.withOpacity(0.2),
            context.colorScheme.secondary.withOpacity(0.2),
          ],
        ),
      ),
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.9),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.shopping_bag_outlined,
            size: 20,
            color: context.colorScheme.primary,
          ),
        ),
      ),
    );
  }

  Widget _buildProductInfo(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Category
        if (widget.showCategory && widget.product.category != null) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: context.colorScheme.primaryContainer.withOpacity(0.3),
              borderRadius: BorderRadius.circular(6),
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
          const SizedBox(height: 4),
        ],

        // Product name
        Text(
          widget.product.name,
          style: context.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: context.colorScheme.onSurface,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),

        const SizedBox(height: 8),

        // Price section
        Row(
          children: [
            if (widget.product.hasDiscount) ...[
              Text(
                _formatPrice(widget.product.price),
                style: context.textTheme.bodySmall?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                  decoration: TextDecoration.lineThrough,
                  fontSize: 11,
                ),
              ),
              const SizedBox(width: 8),
            ],

            Text(
              _formatPrice(widget.product.finalPrice),
              style: context.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: widget.product.hasDiscount
                    ? Colors.red
                    : context.colorScheme.primary,
              ),
            ),
          ],
        ),

        const SizedBox(height: 4),

        // Stock and rating info
        Row(
          children: [
            Icon(
              Icons.inventory_2_outlined,
              size: 14,
              color: widget.product.isInStock
                  ? context.colorScheme.onSurfaceVariant
                  : context.colorScheme.error,
            ),
            const SizedBox(width: 4),
            Text(
              widget.product.isInStock
                  ? 'Stok: ${widget.product.stock}'
                  : 'Habis',
              style: context.textTheme.bodySmall?.copyWith(
                color: widget.product.isInStock
                    ? context.colorScheme.onSurfaceVariant
                    : context.colorScheme.error,
                fontWeight: FontWeight.w500,
              ),
            ),

            if (widget.product.averageRating > 0) ...[
              const SizedBox(width: 12),
              Icon(Icons.star, size: 14, color: Colors.amber),
              const SizedBox(width: 2),
              Text(
                widget.product.averageRating.toStringAsFixed(1),
                style: context.textTheme.bodySmall?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                ' (${widget.product.ratingCount})',
                style: context.textTheme.bodySmall?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                  fontSize: 10,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildTrailingActions(BuildContext context) {
    return Column(
      children: [
        // Favorite button
        GestureDetector(
          onTap: widget.onFavorite,
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: context.colorScheme.primaryContainer.withOpacity(0.3),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              widget.isFavorited ? Icons.favorite : Icons.favorite_border,
              size: 18,
              color: widget.isFavorited
                  ? Colors.red
                  : context.colorScheme.primary,
            ),
          ),
        ),

        const SizedBox(height: 8),

        // Arrow indicator
        AnimatedRotation(
          turns: _isPressed ? 0.25 : 0,
          duration: const Duration(milliseconds: 200),
          child: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: context.colorScheme.primaryContainer.withOpacity(0.5),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(
              Icons.chevron_right,
              color: context.colorScheme.primary,
              size: 16,
            ),
          ),
        ),
      ],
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
}
