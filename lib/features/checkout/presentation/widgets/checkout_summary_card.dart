import 'package:flutter/material.dart';
import 'package:palmers/core/extensions/context_extension.dart';
import 'package:palmers/core/theme/app_spacing.dart';
import 'package:palmers/core/theme/app_text_style.dart';
import 'package:palmers/core/utils/currency_util.dart';
import '../../domain/entities/checkout_entity.dart';

class CheckoutSummaryCard extends StatelessWidget {
  final CheckoutSummaryEntity summary;
  final ShippingEntity? shipping;

  const CheckoutSummaryCard({super.key, required this.summary, this.shipping});

  @override
  Widget build(BuildContext context) {
    final totalWithShipping = summary.totalPrice + (shipping?.cost ?? 0.0);

    return Card(
      elevation: 4,
      shadowColor: context.colorScheme.primary.withOpacity(0.2),
      shape: RoundedRectangleBorder(borderRadius: context.largeBorderRadius),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: context.largeBorderRadius,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              context.colorScheme.primaryContainer.withOpacity(0.3),
              context.colorScheme.secondaryContainer.withOpacity(0.2),
              context.colorScheme.surface,
            ],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Container(
              padding: context.defaultPadding,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(context.largeBorderRadius.topLeft.x),
                  topRight: Radius.circular(
                    context.largeBorderRadius.topRight.x,
                  ),
                ),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    context.colorScheme.primary,
                    context.colorScheme.secondary,
                  ],
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: context.colorScheme.onPrimary.withOpacity(0.2),
                      borderRadius: context.smallBorderRadius,
                    ),
                    child: Icon(
                      Icons.receipt_long,
                      color: context.colorScheme.onPrimary,
                      size: 20,
                    ),
                  ),
                  context.smallSpacing,
                  Text(
                    'Ringkasan',
                    style: AppTextStyles.titleLarge.copyWith(
                      fontWeight: FontWeight.bold,
                      color: context.colorScheme.onPrimary,
                    ),
                  ),
                ],
              ),
            ),

            // Content
            Padding(
              padding: context.defaultPadding,
              child: Column(
                children: [
                  _buildSummaryRow(
                    context,
                    'Subtotal (${summary.totalItems} item)',
                    CurrencyUtil.formatRupiah(summary.subtotal),
                    Icons.shopping_cart_outlined,
                  ),

                  context.defaultSpacing,

                  if (summary.tax > 0) ...[
                    _buildSummaryRow(
                      context,
                      'Pajak',
                      CurrencyUtil.formatRupiah(summary.tax),
                      Icons.calculate_outlined,
                    ),
                    context.defaultSpacing,
                  ],

                  if (shipping != null) ...[
                    _buildSummaryRow(
                      context,
                      'Ongkos Kirim (${shipping!.distanceKm.toStringAsFixed(1)} km)',
                      CurrencyUtil.formatRupiah(shipping!.cost),
                      Icons.local_shipping_outlined,
                    ),
                    context.defaultSpacing,
                  ] else ...[
                    _buildSummaryRow(
                      context,
                      'Ongkos Kirim',
                      'Menghitung...',
                      Icons.local_shipping_outlined,
                      isCalculating: true,
                    ),
                    context.defaultSpacing,
                  ],

                  Container(
                    height: 1,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          context.colorScheme.outline.withOpacity(0.0),
                          context.colorScheme.outline.withOpacity(0.5),
                          context.colorScheme.outline.withOpacity(0.0),
                        ],
                      ),
                    ),
                  ),

                  context.largeSpacing,

                  // Total Section
                  Container(
                    padding: context.defaultPadding,
                    decoration: BoxDecoration(
                      color: context.colorScheme.primaryContainer.withOpacity(
                        0.5,
                      ),
                      borderRadius: context.defaultBorderRadius,
                      border: Border.all(
                        color: context.colorScheme.primary.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: context.colorScheme.primary,
                                borderRadius: context.smallBorderRadius,
                              ),
                              child: Icon(
                                Icons.payments_outlined,
                                color: context.colorScheme.onPrimary,
                                size: 16,
                              ),
                            ),
                            context.smallSpacing,
                            Text(
                              'Total',
                              style: AppTextStyles.titleMedium.copyWith(
                                fontWeight: FontWeight.bold,
                                color: context.colorScheme.onSurface,
                              ),
                            ),
                          ],
                        ),
                        shipping != null
                            ? Text(
                                CurrencyUtil.formatRupiah(totalWithShipping),
                                style: AppTextStyles.priceText.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: context.colorScheme.primary,
                                ),
                              )
                            : Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.sm,
                                  vertical: AppSpacing.xs,
                                ),
                                decoration: BoxDecoration(
                                  color: context.colorScheme.surfaceContainer,
                                  borderRadius: context.smallBorderRadius,
                                ),
                                child: Text(
                                  'Menghitung...',
                                  style: AppTextStyles.bodySmall.copyWith(
                                    color: context.colorScheme.onSurfaceVariant,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ),
                      ],
                    ),
                  ),

                  context.defaultSpacing,

                  // Info Container
                  Container(
                    padding: context.defaultPadding,
                    decoration: BoxDecoration(
                      color: context.colorScheme.surfaceContainer.withOpacity(
                        0.5,
                      ),
                      borderRadius: context.smallBorderRadius,
                      border: Border.all(
                        color: context.colorScheme.outline.withOpacity(0.2),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline,
                          size: 16,
                          color: context.colorScheme.primary,
                        ),
                        context.smallSpacing,
                        Expanded(
                          child: Text(
                            'Total harga sudah termasuk ongkos kirim berdasarkan jarak alamat pengiriman',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: context.colorScheme.onSurfaceVariant,
                              height: 1.3,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(
    BuildContext context,
    String label,
    String value,
    IconData icon, {
    bool isCalculating = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Row(
            children: [
              Icon(
                icon,
                color: context.colorScheme.primary.withOpacity(0.7),
                size: 18,
              ),
              context.smallSpacing,
              Expanded(
                child: Text(
                  label,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        context.smallSpacing,
        isCalculating
            ? Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: context.colorScheme.surfaceContainer,
                  borderRadius: context.smallBorderRadius,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 12,
                      height: 12,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: context.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Menghitung...',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: context.colorScheme.onSurfaceVariant,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              )
            : Text(
                value,
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                  color: context.colorScheme.onSurface,
                ),
              ),
      ],
    );
  }
}
