import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:palmers/core/extensions/context_extension.dart';
import 'package:palmers/features/category/domain/entities/category_entity.dart';

class AdminCategoryListItem extends StatefulWidget {
  final CategoryEntity category;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const AdminCategoryListItem({
    super.key,
    required this.category,
    this.onEdit,
    this.onDelete,
  });

  @override
  State<AdminCategoryListItem> createState() => _AdminCategoryListItemState();
}

class _AdminCategoryListItemState extends State<AdminCategoryListItem>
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
    return AnimatedBuilder(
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
                      _buildCategoryImage(context),
                      const SizedBox(width: 16),
                      Expanded(child: _buildCategoryInfo(context)),
                      const SizedBox(width: 16),
                      _buildActionButtons(context),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCategoryImage(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: 64,
          height: 64,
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
            child: widget.category.imageUrl != null
                ? CachedNetworkImage(
                    imageUrl: widget.category.imageUrl!,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            context.colorScheme.surfaceContainerHighest,
                            context.colorScheme.surfaceContainer,
                          ],
                        ),
                      ),
                      child: Center(
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            context.colorScheme.primary,
                          ),
                        ),
                      ),
                    ),
                    errorWidget: (context, url, error) =>
                        _buildFallbackIcon(context),
                  )
                : _buildFallbackIcon(context),
          ),
        ),

        // Product count badge
        Positioned(
          bottom: -2,
          right: -2,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: widget.category.productsCount > 0
                  ? context.colorScheme.primary
                  : context.colorScheme.outline,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: context.colorScheme.surface, width: 2),
            ),
            child: Text(
              '${widget.category.productsCount}',
              style: context.textTheme.labelSmall?.copyWith(
                color: widget.category.productsCount > 0
                    ? context.colorScheme.onPrimary
                    : context.colorScheme.surface,
                fontWeight: FontWeight.bold,
                fontSize: 10,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFallbackIcon(BuildContext context) {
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
            Icons.category_outlined,
            size: 24,
            color: context.colorScheme.primary,
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryInfo(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.category.name,
          style: context.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: context.colorScheme.onSurface,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Icon(
              Icons.inventory_2_outlined,
              size: 14,
              color: context.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 4),
            Text(
              '${widget.category.productsCount} Produk',
              style: context.textTheme.bodySmall?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Progress indicator untuk jumlah produk
        if (widget.category.productsCount > 0)
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: widget.category.productsCount > 0
                  ? (widget.category.productsCount / 100).clamp(0.1, 1.0)
                  : 0.0,
              backgroundColor: context.colorScheme.surfaceContainerHighest,
              valueColor: AlwaysStoppedAnimation<Color>(
                widget.category.productsCount > 50
                    ? Colors.green
                    : widget.category.productsCount > 20
                    ? Colors.orange
                    : context.colorScheme.primary,
              ),
              minHeight: 3,
            ),
          ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Column(
      children: [
        // Edit Button
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onEdit,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: context.colorScheme.primaryContainer.withOpacity(0.7),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.edit_outlined,
                size: 18,
                color: context.colorScheme.primary,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),

        // Delete Button
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onDelete,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.delete_outline,
                size: 18,
                color: Colors.red.shade600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
