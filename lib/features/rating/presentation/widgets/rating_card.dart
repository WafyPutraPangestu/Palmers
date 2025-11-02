import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:palmers/core/extensions/context_extension.dart';
import 'package:palmers/core/utils/app_logger.dart';
import 'package:palmers/core/utils/date_util.dart';
import 'package:palmers/features/rating/domain/entities/rating_entity.dart';

class RatingCard extends StatefulWidget {
  final RatingEntity rating;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final bool showProductInfo;
  final bool isHighlighted;

  const RatingCard({
    super.key,
    required this.rating,
    this.onTap,
    this.onEdit,
    this.showProductInfo = false,
    this.isHighlighted = false,
  });

  @override
  State<RatingCard> createState() => _RatingCardState();
}

class _RatingCardState extends State<RatingCard>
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
      onTapDown: widget.onTap != null
          ? (_) {
              setState(() => _isPressed = true);
              _animationController.forward();
            }
          : null,
      onTapUp: widget.onTap != null
          ? (_) {
              setState(() => _isPressed = false);
              _animationController.reverse();
            }
          : null,
      onTapCancel: widget.onTap != null
          ? () {
              setState(() => _isPressed = false);
              _animationController.reverse();
            }
          : null,
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Card(
                elevation: widget.isHighlighted ? 6 : (_isPressed ? 1 : 3),
                shadowColor: widget.isHighlighted
                    ? context.colorScheme.primary.withOpacity(0.3)
                    : context.colorScheme.shadow.withOpacity(0.1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: widget.isHighlighted
                      ? BorderSide(
                          color: context.colorScheme.primary.withOpacity(0.5),
                          width: 1,
                        )
                      : BorderSide.none,
                ),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: widget.isHighlighted
                        ? LinearGradient(
                            colors: [
                              context.colorScheme.primaryContainer.withOpacity(
                                0.3,
                              ),
                              context.colorScheme.surfaceContainer,
                            ],
                          )
                        : (_isPressed
                              ? LinearGradient(
                                  colors: [
                                    context.colorScheme.surfaceContainer,
                                    context.colorScheme.surfaceContainerHighest,
                                  ],
                                )
                              : null),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeader(context),
                        const SizedBox(height: 12),
                        _buildRatingStars(context),
                        if (widget.rating.review?.isNotEmpty == true) ...[
                          const SizedBox(height: 12),
                          _buildReviewText(context),
                        ],
                        if (widget.rating.images.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          _buildImages(context),
                        ],
                        if (widget.showProductInfo) ...[
                          const SizedBox(height: 12),
                          _buildProductInfo(context),
                        ],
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

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                DateUtil.getRelativeTime(widget.rating.createdAt),
                style: context.textTheme.bodySmall?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        if (widget.onEdit != null)
          IconButton(
            onPressed: widget.onEdit,
            icon: const Icon(Icons.edit),
            iconSize: 20,
            tooltip: 'Edit Rating',
          ),
      ],
    );
  }

  Widget _buildRatingStars(BuildContext context) {
    return Row(
      children: [
        ...List.generate(5, (index) {
          return Icon(
            index < widget.rating.rating ? Icons.star : Icons.star_border,
            color: Colors.amber,
            size: 20,
          );
        }),
        // const SizedBox(width: 8),
        // Container(
        //   padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        //   decoration: BoxDecoration(
        //     color: context.colorScheme.primaryContainer,
        //     borderRadius: BorderRadius.circular(12),
        //   ),
        //   child: Text(
        //     widget.rating.formattedRating,
        //     style: context.textTheme.labelSmall?.copyWith(
        //       fontWeight: FontWeight.bold,
        //       color: context.colorScheme.onPrimaryContainer,
        //     ),
        //   ),
        // ),
      ],
    );
  }

  Widget _buildReviewText(BuildContext context) {
    return Text(
      widget.rating.review!,
      style: context.textTheme.bodyMedium,
      maxLines: 4,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildImages(BuildContext context) {
    return SizedBox(
      height: 80,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: widget.rating.images.length.clamp(0, 5),
        itemBuilder: (context, index) {
          final image = widget.rating.images[index];
          return Container(
            width: 80,
            height: 80,
            margin: EdgeInsets.only(right: index < 4 ? 8 : 0),
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: CachedNetworkImage(
                    imageUrl: image.url,
                    fit: BoxFit.cover,
                    width: 80,
                    height: 80,
                    placeholder: (context, url) => Container(
                      decoration: BoxDecoration(
                        color: context.colorScheme.surfaceContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                    errorWidget: (context, url, error) => Container(
                      decoration: BoxDecoration(
                        color: context.colorScheme.surfaceContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.broken_image),
                    ),
                  ),
                ),
                if (index == 4 && widget.rating.images.length > 5)
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          '+${widget.rating.images.length - 4}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildProductInfo(BuildContext context) {
    final product = widget.rating.product!;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.colorScheme.outline.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (product.primaryImage != null)
                Container(
                  width: 60,
                  height: 60,
                  margin: const EdgeInsets.only(right: 12),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: CachedNetworkImage(
                      imageUrl: product.primaryImage!.url,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        decoration: BoxDecoration(
                          color: context.colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Center(
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                      errorWidget: (context, url, error) => Container(
                        decoration: BoxDecoration(
                          color: context.colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.shopping_bag_outlined,
                          color: context.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                )
              else
                Container(
                  width: 60,
                  height: 60,
                  margin: const EdgeInsets.only(right: 12),
                  decoration: BoxDecoration(
                    color: context.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.shopping_bag_outlined,
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: context.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: context.colorScheme.onSurface,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    const SizedBox(height: 8),
                    Row(
                      children: [
                        if (product.discountPrice != product.price) ...[
                          Text(
                            'Rp ${_formatPrice(product.discountPrice!)}',
                            style: context.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: context.colorScheme.primary,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Rp ${_formatPrice(product.price)}',
                            style: context.textTheme.bodySmall?.copyWith(
                              decoration: TextDecoration.lineThrough,
                              color: context.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ] else
                          Text(
                            'Rp ${_formatPrice(product.price)}',
                            style: context.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: context.colorScheme.primary,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: context.colorScheme.surface,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                if (product.averageRating > 0) ...[
                  Icon(Icons.star, color: Colors.amber, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    product.averageRating.toStringAsFixed(1),
                    style: context.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatPrice(double price) {
    if (price >= 1000000) {
      return '${(price / 1000000).toStringAsFixed(price % 1000000 == 0 ? 0 : 1)}jt';
    } else if (price >= 1000) {
      return '${(price / 1000).toStringAsFixed(price % 1000 == 0 ? 0 : 1)}rb';
    }
    return price.toStringAsFixed(0);
  }
}
