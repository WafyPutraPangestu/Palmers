// rating_detail_content.dart
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:palmers/core/extensions/context_extension.dart';
import 'package:palmers/core/utils/date_util.dart';
import 'package:palmers/features/rating/domain/entities/rating_detail_entity.dart';

class RatingDetailContent extends StatelessWidget {
  final RatingDetailEntity rating;
  final bool showProductInfo;
  final bool showUserInfo;
  final bool isHighlighted;

  const RatingDetailContent({
    super.key,
    required this.rating,
    this.showProductInfo = true,
    this.showUserInfo = true,
    this.isHighlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: isHighlighted
          ? BoxDecoration(
              color: context.colorScheme.primaryContainer.withOpacity(0.3),
              borderRadius: BorderRadius.circular(12),
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showProductInfo) _buildProductInfo(context),
          if (showProductInfo) const SizedBox(height: 16),
          if (showUserInfo) _buildUserInfo(context),
          if (showUserInfo) const SizedBox(height: 12),
          _buildRating(context),
          const SizedBox(height: 16),
          if (rating.review?.isNotEmpty == true) ...[
            _buildReview(context),
            const SizedBox(height: 20),
          ],
          if (rating.images.isNotEmpty) ...[
            _buildImages(context),
            const SizedBox(height: 16),
          ],
          _buildMetadata(context),
        ],
      ),
    );
  }

  // WIDGET BARU: Menampilkan informasi pengguna
  Widget _buildUserInfo(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: 20,
          backgroundColor: context.colorScheme.surfaceContainerHighest,
          backgroundImage: rating.user.avatar != null
              ? CachedNetworkImageProvider(rating.user.avatar!)
              : null,
          child: rating.user.avatar == null
              ? Icon(Icons.person, color: context.colorScheme.onSurfaceVariant)
              : null,
        ),
        const SizedBox(width: 12),
        Text(
          rating.user.name,
          style: context.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  // WIDGET DIPERBAIKI: Menampilkan informasi produk dengan benar
  Widget _buildProductInfo(BuildContext context) {
    return Card(
      elevation: 2,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // Gambar Produk
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: CachedNetworkImage(
                imageUrl: rating.product.primaryImageUrl ?? '',
                width: 60,
                height: 60,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  color: context.colorScheme.surfaceContainer,
                  width: 60,
                  height: 60,
                ),
                errorWidget: (context, url, error) => Container(
                  width: 60,
                  height: 60,
                  color: context.colorScheme.surfaceContainer,
                  child: const Icon(Icons.shopping_bag_outlined),
                ),
              ),
            ),
            const SizedBox(width: 16),
            // Nama Produk
            Expanded(
              child: Text(
                rating.product.name,
                style: context.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // WIDGET BARU: Menampilkan rating bintang
  Widget _buildRating(BuildContext context) {
    return Row(
      children: [
        ...List.generate(5, (index) {
          return Icon(
            index < rating.rating
                ? Icons.star_rounded
                : Icons.star_outline_rounded,
            color: Colors.amber,
            size: 24,
          );
        }),
        // const SizedBox(width: 8),
        // Text(
        //   rating.formattedRating,
        //   style: context.textTheme.labelLarge?.copyWith(
        //     fontWeight: FontWeight.bold,
        //     color: context.colorScheme.onSurface,
        //   ),
        // ),
      ],
    );
  }

  Widget _buildReview(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.comment_outlined,
                color: context.colorScheme.primary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Ulasan',
                style: context.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            rating.review!,
            style: context.textTheme.bodyMedium?.copyWith(height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildImages(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.photo_library_outlined,
              color: context.colorScheme.primary,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              'Foto (${rating.images.length})',
              style: context.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: context.isSmallScreen ? 3 : 4,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 1,
          ),
          itemCount: rating.images.length,
          itemBuilder: (context, index) {
            final image = rating.images[index];
            return GestureDetector(
              onTap: () => _showImageDialog(context, image.url),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: CachedNetworkImage(
                    imageUrl: image.url,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      color: context.colorScheme.surfaceContainer,
                      child: const Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                    errorWidget: (context, url, error) => Container(
                      color: context.colorScheme.surfaceContainer,
                      child: const Icon(Icons.broken_image),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildMetadata(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceContainer.withOpacity(0.5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min, // Membuat Row hanya selebar kontennya
        children: [
          Icon(
            Icons.schedule,
            size: 16,
            color: context.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 6),
          Flexible(
            // Mencegah overflow jika teks tanggal panjang
            child: Text(
              'Dibuat ${DateUtil.formatDate(rating.createdAt)}',
              style: context.textTheme.bodySmall?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (rating.updatedAt != rating.createdAt)
            Flexible(
              child: Text(
                ' • Diperbarui ${DateUtil.formatDate(rating.updatedAt)}',
                style: context.textTheme.bodySmall?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
      ),
    );
  }

  void _showImageDialog(BuildContext context, String imageUrl) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Stack(
          alignment: Alignment.center,
          children: [
            InteractiveViewer(
              child: CachedNetworkImage(
                imageUrl: imageUrl,
                fit: BoxFit.contain,
                placeholder: (context, url) => const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
                errorWidget: (context, url, error) => const Center(
                  child: Icon(
                    Icons.broken_image,
                    size: 50,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            Positioned(
              top: 40,
              right: 20,
              child: IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close, color: Colors.white, size: 30),
                style: IconButton.styleFrom(backgroundColor: Colors.black54),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
