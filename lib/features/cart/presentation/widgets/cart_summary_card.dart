import 'package:flutter/material.dart';
import 'package:palmers/core/extensions/context_extension.dart';
import 'package:palmers/core/theme/app_spacing.dart';
import 'package:palmers/core/theme/app_text_style.dart';
import 'package:palmers/core/utils/currency_util.dart';
import '../../domain/entities/cart_entity.dart';

class CartSummaryCard extends StatefulWidget {
  final CartSummaryEntity summary;

  const CartSummaryCard({super.key, required this.summary});

  @override
  State<CartSummaryCard> createState() => _CartSummaryCardState();
}

class _CartSummaryCardState extends State<CartSummaryCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _initializeAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: Curves.easeOutBack,
          ),
        );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.elasticOut),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            decoration: BoxDecoration(
              borderRadius: context.defaultBorderRadius,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  context.colorScheme.primaryContainer.withOpacity(0.4),
                  context.colorScheme.secondaryContainer.withOpacity(0.3),
                  context.colorScheme.tertiaryContainer.withOpacity(0.2),
                ],
              ),
              border: Border.all(
                color: context.colorScheme.primary.withOpacity(0.2),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: context.colorScheme.primary.withOpacity(0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
                BoxShadow(
                  color: context.colorScheme.secondary.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Padding(
              padding: context.defaultPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(context),
                  context.defaultSpacing,
                  _buildSummaryRows(context),
                  context.defaultSpacing,
                  _buildDivider(context),
                  context.defaultSpacing,
                  _buildTotalSection(context),
                  // if (widget.summary.totalItems > 0) ...[
                  //   context.smallSpacing,
                  //   _buildInfoNote(context),
                  // ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                context.colorScheme.primary,
                context.colorScheme.secondary,
              ],
            ),
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: context.colorScheme.primary.withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Icon(
            Icons.shopping_cart_outlined,
            color: context.colorScheme.onPrimary,
            size: 18,
          ),
        ),
        context.smallSpacing,
        Text(
          'Ringkasan Belanja',
          style: AppTextStyles.titleLarge.copyWith(
            fontWeight: FontWeight.bold,
            color: context.colorScheme.primary,
          ),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: context.colorScheme.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(AppSpacing.sm),
            border: Border.all(
              color: context.colorScheme.primary.withOpacity(0.3),
            ),
          ),
          child: Text(
            '${widget.summary.totalItems} item',
            style: AppTextStyles.labelMedium.copyWith(
              color: context.colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryRows(BuildContext context) {
    return Column(
      children: [
        _buildSummaryRow(
          context,
          'Total Produk',
          '${widget.summary.totalItems} produk',
          Icons.inventory_2_outlined,
          context.colorScheme.primary,
        ),
        context.smallSpacing,
        _buildSummaryRow(
          context,
          'Total Kuantitas',
          '${widget.summary.totalQuantity} pcs',
          Icons.add_shopping_cart_outlined,
          context.colorScheme.secondary,
        ),
      ],
    );
  }

  Widget _buildSummaryRow(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color iconColor,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: context.colorScheme.surface.withOpacity(0.8),
        borderRadius: BorderRadius.circular(AppSpacing.sm),
        border: Border.all(color: context.colorScheme.outline.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(icon, color: iconColor, size: 16),
          ),
          context.smallSpacing,
          Text(
            label,
            style: AppTextStyles.bodyMedium.copyWith(
              color: context.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: AppTextStyles.bodyMedium.copyWith(
              fontWeight: FontWeight.bold,
              color: context.colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider(BuildContext context) {
    return Container(
      height: 1,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            context.colorScheme.outline.withOpacity(0.1),
            context.colorScheme.outline.withOpacity(0.5),
            context.colorScheme.outline.withOpacity(0.1),
          ],
        ),
      ),
    );
  }

  Widget _buildTotalSection(BuildContext context) {
    return Container(
      padding: context.defaultPadding,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            context.colorScheme.primary.withOpacity(0.1),
            context.colorScheme.secondary.withOpacity(0.05),
          ],
        ),
        borderRadius: context.defaultBorderRadius,
        border: Border.all(
          color: context.colorScheme.primary.withOpacity(0.3),
          width: 2,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  context.colorScheme.primary,
                  context.colorScheme.secondary,
                ],
              ),
              borderRadius: BorderRadius.circular(AppSpacing.sm),
              boxShadow: [
                BoxShadow(
                  color: context.colorScheme.primary.withOpacity(0.4),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(
              Icons.payments_outlined,
              color: context.colorScheme.onPrimary,
              size: 20,
            ),
          ),
          context.defaultSpacing,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Total Harga',
                  style: AppTextStyles.titleSmall.copyWith(
                    fontWeight: FontWeight.w600,
                    color: context.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  CurrencyUtil.formatRupiah(widget.summary.totalPrice),
                  style: AppTextStyles.headlineSmall.copyWith(
                    fontWeight: FontWeight.bold,
                    color: context.colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
          // Container(
          //   padding: const EdgeInsets.symmetric(
          //     horizontal: AppSpacing.sm,
          //     vertical: AppSpacing.xs,
          //   ),
          //   decoration: BoxDecoration(
          //     color: context.colorScheme.tertiary.withOpacity(0.1),
          //     borderRadius: BorderRadius.circular(AppSpacing.sm),
          //     border: Border.all(
          //       color: context.colorScheme.tertiary.withOpacity(0.3),
          //     ),
          //   ),
          //   child: Row(
          //     mainAxisSize: MainAxisSize.min,
          //     children: [
          //       Icon(
          //         Icons.check_circle,
          //         size: 14,
          //         color: context.colorScheme.tertiary,
          //       ),
          //       const SizedBox(width: 4),
          //       Text(
          //         'Siap',
          //         style: AppTextStyles.labelSmall.copyWith(
          //           color: context.colorScheme.tertiary,
          //           fontWeight: FontWeight.bold,
          //         ),
          //       ),
          //     ],
          //   ),
          // ),
        ],
      ),
    );
  }

  Widget _buildInfoNote(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceContainer.withOpacity(0.5),
        borderRadius: BorderRadius.circular(AppSpacing.sm),
        border: Border.all(color: context.colorScheme.outline.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline,
            size: 16,
            color: context.colorScheme.primary.withOpacity(0.7),
          ),
          context.smallSpacing,
          Expanded(
            child: Text(
              'Harga dapat berubah saat checkout berdasarkan promo dan ongkir',
              style: AppTextStyles.bodySmall.copyWith(
                color: context.colorScheme.onSurfaceVariant,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
