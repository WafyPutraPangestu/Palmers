import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:palmers/core/extensions/context_extension.dart';
import 'package:palmers/core/theme/app_spacing.dart';
import 'package:palmers/core/theme/app_text_style.dart';
import 'package:palmers/core/utils/currency_util.dart';
import 'package:palmers/core/widgets/app_loading_widget.dart';
import '../../domain/entities/checkout_entity.dart';

class CheckoutItemCard extends StatelessWidget {
  final CheckoutItemEntity item;

  const CheckoutItemCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shadowColor: context.colorScheme.primary.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: context.defaultBorderRadius),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: context.defaultBorderRadius,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              context.colorScheme.surface,
              context.colorScheme.surfaceContainer.withOpacity(0.5),
            ],
          ),
        ),
        padding: context.defaultPadding,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProductImage(context),
            context.defaultSpacing,
            Expanded(child: _buildProductInfo(context)),
            _buildQuantityInfo(context),
          ],
        ),
      ),
    );
  }

  Widget _buildProductImage(BuildContext context) {
    return Container(
      width: 70,
      height: 70,
      decoration: BoxDecoration(
        borderRadius: context.smallBorderRadius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            context.colorScheme.primaryContainer.withOpacity(0.3),
            context.colorScheme.secondaryContainer.withOpacity(0.2),
          ],
        ),
        border: Border.all(color: context.colorScheme.outline.withOpacity(0.2)),
      ),
      child: ClipRRect(
        borderRadius: context.smallBorderRadius,
        child: item.product.primaryImage?.url != null
            ? CachedNetworkImage(
                imageUrl: item.product.primaryImage!.url,
                fit: BoxFit.cover,
                placeholder: (context, url) => _buildImagePlaceholder(context),
                errorWidget: (context, url, error) =>
                    _buildImagePlaceholder(context),
              )
            : _buildImagePlaceholder(context),
      ),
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
        child: Icon(
          Icons.shopping_bag_outlined,
          size: 24,
          color: context.colorScheme.primary.withOpacity(0.6),
        ),
      ),
    );
  }

  Widget _buildProductInfo(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          item.product.name,
          style: AppTextStyles.titleSmall.copyWith(
            fontWeight: FontWeight.bold,
            color: context.colorScheme.onSurface,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        context.smallSpacing,
        if (item.product.category != null) ...[
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: context.colorScheme.secondaryContainer.withOpacity(0.5),
              borderRadius: context.smallBorderRadius,
            ),
            child: Text(
              item.product.category!.name,
              style: AppTextStyles.labelSmall.copyWith(
                color: context.colorScheme.onSecondaryContainer,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          context.smallSpacing,
        ],
        if (item.product.hasDiscount) ...[
          Text(
            CurrencyUtil.formatRupiah(item.product.price),
            style: AppTextStyles.discountText.copyWith(
              color: context.colorScheme.onSurfaceVariant,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 2),
        ],
        Row(
          children: [
            Text(
              CurrencyUtil.formatRupiah(item.price),
              style: AppTextStyles.titleSmall.copyWith(
                fontWeight: FontWeight.bold,
                color: item.product.hasDiscount
                    ? context.colorScheme.error
                    : context.colorScheme.primary,
              ),
            ),
            // if (item.product.hasDiscount) ...[
            //   const SizedBox(width: 6),
            //   Container(
            //     padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            //     decoration: BoxDecoration(
            //       color: context.colorScheme.error,
            //       borderRadius: BorderRadius.circular(4),
            //     ),
            //     child: Text(
            //       'HEMAT',
            //       style: AppTextStyles.labelSmall.copyWith(
            //         color: context.colorScheme.onError,
            //         fontSize: 8,
            //         fontWeight: FontWeight.bold,
            //       ),
            //     ),
            //   ),
            // ],
          ],
        ),
      ],
    );
  }

  Widget _buildQuantityInfo(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                context.colorScheme.primary,
                context.colorScheme.secondary,
              ],
            ),
            borderRadius: context.smallBorderRadius,
            boxShadow: [
              BoxShadow(
                color: context.colorScheme.primary.withOpacity(0.2),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Text(
            '${item.quantity}x',
            style: AppTextStyles.labelSmall.copyWith(
              fontWeight: FontWeight.bold,
              color: context.colorScheme.onPrimary,
            ),
          ),
        ),
        context.smallSpacing,
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: context.colorScheme.primaryContainer,
            borderRadius: context.smallBorderRadius,
          ),
          child: Text(
            CurrencyUtil.formatRupiah(item.totalPrice),
            style: AppTextStyles.titleSmall.copyWith(
              fontWeight: FontWeight.bold,
              color: context.colorScheme.onPrimaryContainer,
            ),
          ),
        ),
      ],
    );
  }
}
