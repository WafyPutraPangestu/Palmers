// lib/features/admin/presentation/widgets/product/admin_product_list_item.dart
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:palmers/core/extensions/context_extension.dart';
import 'package:palmers/features/products/domain/entities/product_entity.dart';
import 'package:intl/intl.dart';

class AdminProductListItem extends StatelessWidget {
  final ProductEntity product;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const AdminProductListItem({
    super.key,
    required this.product,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.colorScheme.outline.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: context.colorScheme.shadow.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onEdit,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildProductImage(context),
                const SizedBox(width: 16),
                Expanded(child: _buildProductInfo(context)),
                const SizedBox(width: 12),
                _buildActionButtons(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProductImage(BuildContext context) {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.colorScheme.outline.withOpacity(0.2)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: product.primaryImage?.url != null
            ? CachedNetworkImage(
                imageUrl: product.primaryImage!.url,
                fit: BoxFit.cover,
                placeholder: (context, url) => _buildImagePlaceholder(context),
                errorWidget: (context, url, error) => _buildImageError(context),
              )
            : _buildImagePlaceholder(context),
      ),
    );
  }

  Widget _buildImagePlaceholder(BuildContext context) {
    return Container(
      color: context.colorScheme.surfaceContainer,
      child: Icon(
        Icons.image_outlined,
        color: context.colorScheme.onSurfaceVariant,
        size: 32,
      ),
    );
  }

  Widget _buildImageError(BuildContext context) {
    return Container(
      color: context.colorScheme.errorContainer.withOpacity(0.3),
      child: Icon(
        Icons.broken_image_outlined,
        color: context.colorScheme.error,
        size: 32,
      ),
    );
  }

  Widget _buildProductInfo(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Product name
        Text(
          product.name,
          style: context.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 6),

        // Category
        if (product.category != null) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: context.colorScheme.primaryContainer.withOpacity(0.5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              product.category!.name,
              style: context.textTheme.labelSmall?.copyWith(
                color: context.colorScheme.primary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 6),
        ],

        // Price and discount
        _buildPriceSection(context),
        const SizedBox(height: 6),

        // Stock and status
        Row(
          children: [
            _buildStockIndicator(context),
            const SizedBox(width: 12),
            _buildStatusIndicator(context),
          ],
        ),
      ],
    );
  }

  Widget _buildPriceSection(BuildContext context) {
    final currencyFormat = NumberFormat.currency(locale: 'id', symbol: 'Rp ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          currencyFormat.format(product.finalPrice),
          style: context.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: context.colorScheme.primary,
          ),
        ),
        if (product.hasDiscount) ...[
          const SizedBox(height: 2),
          Row(
            children: [
              Text(
                currencyFormat.format(product.price),
                style: context.textTheme.bodySmall?.copyWith(
                  decoration: TextDecoration.lineThrough,
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: Colors.red.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '-${product.discountPercentage.toInt()}%',
                  style: context.textTheme.labelSmall?.copyWith(
                    color: Colors.red.shade700,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildStockIndicator(BuildContext context) {
    final stockColor = product.stock > 10
        ? Colors.green
        : product.stock > 0
        ? Colors.orange
        : Colors.red;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.inventory_2_outlined, size: 16, color: stockColor),
        const SizedBox(width: 4),
        Text(
          '${product.stock}',
          style: context.textTheme.labelMedium?.copyWith(
            color: stockColor,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildStatusIndicator(BuildContext context) {
    final isActive = product.isActive;
    final statusColor = isActive ? Colors.green : Colors.grey;
    final statusText = isActive ? 'Aktif' : 'Nonaktif';

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          statusText,
          style: context.textTheme.labelMedium?.copyWith(
            color: statusColor,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Edit button
        Material(
          color: context.colorScheme.primaryContainer.withOpacity(0.3),
          borderRadius: BorderRadius.circular(8),
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: onEdit,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Icon(
                Icons.edit_outlined,
                size: 20,
                color: context.colorScheme.primary,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),

        // Delete button
        Material(
          color: Colors.red.shade50,
          borderRadius: BorderRadius.circular(8),
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: onDelete,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Icon(
                Icons.delete_outline,
                size: 20,
                color: Colors.red.shade600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
