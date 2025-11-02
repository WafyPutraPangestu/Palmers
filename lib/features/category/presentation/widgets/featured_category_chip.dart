import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../domain/entities/category_entity.dart';
import '../../../../core/extensions/context_extension.dart';
import '../../../../core/theme/app_spacing.dart';

class FeaturedCategoryChip extends StatefulWidget {
  final CategoryEntity category;
  final VoidCallback? onTap;
  final bool isSelected;
  final EdgeInsets? margin;

  const FeaturedCategoryChip({
    super.key,
    required this.category,
    this.onTap,
    this.isSelected = false,
    this.margin,
  });

  @override
  State<FeaturedCategoryChip> createState() => _FeaturedCategoryChipState();
}

class _FeaturedCategoryChipState extends State<FeaturedCategoryChip>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _elevationAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _elevationAnimation = Tween<double>(begin: 2.0, end: 6.0).animate(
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
    return Container(
      margin: widget.margin ?? EdgeInsets.only(right: AppSpacing.sm),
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
              child: Material(
                elevation: widget.isSelected ? 4 : _elevationAnimation.value,
                shadowColor: context.colorScheme.primary.withOpacity(0.3),
                borderRadius: BorderRadius.circular(25),
                color: Colors.transparent,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.md,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(25),
                    gradient: widget.isSelected
                        ? LinearGradient(
                            colors: [
                              context.colorScheme.primary,
                              context.colorScheme.primary.withOpacity(0.8),
                            ],
                          )
                        : _isPressed
                        ? LinearGradient(
                            colors: [
                              context.colorScheme.primaryContainer,
                              context.colorScheme.primaryContainer.withOpacity(
                                0.8,
                              ),
                            ],
                          )
                        : LinearGradient(
                            colors: [
                              context.colorScheme.surface,
                              context.colorScheme.surfaceContainer,
                            ],
                          ),
                    border: Border.all(
                      color: widget.isSelected
                          ? context.colorScheme.primary
                          : context.colorScheme.outline.withOpacity(0.3),
                      width: widget.isSelected ? 2 : 1,
                    ),
                    boxShadow: [
                      if (_isPressed || widget.isSelected)
                        BoxShadow(
                          color: context.colorScheme.primary.withOpacity(0.2),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildCategoryIcon(context),
                      SizedBox(width: AppSpacing.sm),
                      _buildCategoryName(context),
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

  Widget _buildCategoryIcon(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: widget.isSelected
            ? context.colorScheme.onPrimary.withOpacity(0.2)
            : context.colorScheme.primary.withOpacity(0.1),
      ),
      child: widget.category.imageUrl != null
          ? ClipOval(
              child: CachedNetworkImage(
                imageUrl: widget.category.imageUrl!,
                fit: BoxFit.cover,
                width: 24,
                height: 24,
                placeholder: (context, url) => _buildIconPlaceholder(context),
                errorWidget: (context, url, error) =>
                    _buildIconPlaceholder(context),
              ),
            )
          : _buildIconPlaceholder(context),
    );
  }

  Widget _buildIconPlaceholder(BuildContext context) {
    return Center(
      child: Icon(
        Icons.category_outlined,
        size: 14,
        color: widget.isSelected
            ? context.colorScheme.onPrimary
            : context.colorScheme.primary,
      ),
    );
  }

  Widget _buildCategoryName(BuildContext context) {
    return Flexible(
      child: Text(
        widget.category.name,
        style: context.textTheme.labelMedium?.copyWith(
          color: widget.isSelected
              ? context.colorScheme.onPrimary
              : context.colorScheme.onSurface,
          fontWeight: widget.isSelected ? FontWeight.w600 : FontWeight.w500,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
