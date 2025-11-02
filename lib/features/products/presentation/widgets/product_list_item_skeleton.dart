import 'package:flutter/material.dart';
import '../../../../core/widgets/shimmer_widget.dart';
import '../../../../core/widgets/skeleton_container.dart';

class ProductListItemSkeleton extends StatelessWidget {
  const ProductListItemSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerWidget(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Card(
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Image skeleton
                const SkeletonContainer.circular(size: 80),

                const SizedBox(width: 16),

                // Content skeleton
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Category skeleton
                      SkeletonContainer.rounded(
                        width: 60,
                        height: 16,
                        radius: 6,
                      ),
                      const SizedBox(height: 6),

                      // Title skeleton
                      const SkeletonContainer(
                        width: double.infinity,
                        height: 16,
                      ),
                      const SizedBox(height: 4),
                      const SkeletonContainer(width: 120, height: 16),

                      const SizedBox(height: 8),

                      // Price skeleton
                      const SkeletonContainer(width: 80, height: 18),

                      const SizedBox(height: 4),

                      // Stock info skeleton
                      SkeletonContainer.rounded(
                        width: 100,
                        height: 12,
                        radius: 4,
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 12),

                // Trailing actions skeleton
                Column(
                  children: [
                    SkeletonContainer.rounded(width: 34, height: 34, radius: 8),
                    const SizedBox(height: 8),
                    SkeletonContainer.rounded(width: 28, height: 28, radius: 6),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
