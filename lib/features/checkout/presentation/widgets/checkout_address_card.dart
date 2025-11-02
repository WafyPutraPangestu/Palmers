import 'package:flutter/material.dart';
import 'package:palmers/core/extensions/context_extension.dart';
import 'package:palmers/core/theme/app_spacing.dart';
import 'package:palmers/core/theme/app_text_style.dart';
import '../../../address/domain/entities/address_entity.dart';

class CheckoutAddressCard extends StatelessWidget {
  final AddressEntity? selectedAddress;
  final VoidCallback onTap;

  const CheckoutAddressCard({
    super.key,
    required this.selectedAddress,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (selectedAddress == null) {
      return _buildEmptyAddressCard(context);
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      child: Card(
        elevation: 2,
        shadowColor: context.colorScheme.primary.withOpacity(0.1),
        shape: RoundedRectangleBorder(borderRadius: context.largeBorderRadius),
        child: InkWell(
          onTap: onTap,
          borderRadius: context.largeBorderRadius,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: context.largeBorderRadius,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  context.colorScheme.primaryContainer.withOpacity(0.3),
                  context.colorScheme.secondaryContainer.withOpacity(0.2),
                ],
              ),
            ),
            padding: context.defaultPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: context.colorScheme.primary,
                              borderRadius: context.smallBorderRadius,
                            ),
                            child: Icon(
                              Icons.location_on,
                              color: context.colorScheme.onPrimary,
                              size: 16,
                            ),
                          ),
                          context.smallSpacing,
                          Expanded(
                            child: Text(
                              selectedAddress!.label ?? 'Alamat Utama',
                              style: AppTextStyles.titleMedium.copyWith(
                                fontWeight: FontWeight.bold,
                                color: context.colorScheme.primary,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (selectedAddress!.isDefault) ...[
                            context.smallSpacing,
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm,
                                vertical: AppSpacing.xs,
                              ),
                              decoration: BoxDecoration(
                                color: context.colorScheme.tertiaryContainer,
                                borderRadius: context.smallBorderRadius,
                              ),
                              child: Text(
                                'Default',
                                style: AppTextStyles.labelSmall.copyWith(
                                  color:
                                      context.colorScheme.onTertiaryContainer,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.xs),
                      decoration: BoxDecoration(
                        color: context.colorScheme.surface,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.keyboard_arrow_right,
                        color: context.colorScheme.onSurfaceVariant,
                        size: 20,
                      ),
                    ),
                  ],
                ),
                context.defaultSpacing,
                Container(
                  padding: context.defaultPadding,
                  decoration: BoxDecoration(
                    color: context.colorScheme.surface.withOpacity(0.8),
                    borderRadius: context.smallBorderRadius,
                    border: Border.all(
                      color: context.colorScheme.outline.withOpacity(0.2),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        selectedAddress!.fullAddress,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: context.colorScheme.onSurface,
                          height: 1.4,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      context.smallSpacing,
                      Row(
                        children: [
                          Icon(
                            Icons.edit_outlined,
                            size: 14,
                            color: context.colorScheme.primary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Tap untuk mengganti alamat',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: context.colorScheme.primary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyAddressCard(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      child: Card(
        elevation: 2,
        shadowColor: context.colorScheme.error.withOpacity(0.2),
        shape: RoundedRectangleBorder(
          borderRadius: context.largeBorderRadius,
          side: BorderSide(
            color: context.colorScheme.error.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: context.largeBorderRadius,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: context.largeBorderRadius,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  context.colorScheme.errorContainer.withOpacity(0.1),
                  context.colorScheme.surface,
                ],
              ),
            ),
            padding: context.defaultPadding,
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: context.colorScheme.errorContainer,
                    borderRadius: context.defaultBorderRadius,
                  ),
                  child: Icon(
                    Icons.add_location_alt,
                    color: context.colorScheme.onErrorContainer,
                    size: 24,
                  ),
                ),
                context.defaultSpacing,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pilih Alamat Pengiriman',
                        style: AppTextStyles.titleMedium.copyWith(
                          fontWeight: FontWeight.bold,
                          color: context.colorScheme.error,
                        ),
                      ),
                      context.smallSpacing,
                      Text(
                        'Tap untuk memilih alamat pengiriman Anda',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: context.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: context.colorScheme.error,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.keyboard_arrow_right,
                    color: context.colorScheme.onError,
                    size: 20,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
