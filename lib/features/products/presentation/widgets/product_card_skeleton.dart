import 'package:flutter/material.dart';
import '../../../../core/widgets/shimmer_widget.dart';
import '../../../../core/widgets/skeleton_container.dart';

class ProductCardSkeleton extends StatelessWidget {
  const ProductCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerWidget(
      child: Card(
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 2,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SkeletonContainer(width: double.infinity, height: 140),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SkeletonContainer(width: 60, height: 12),
                    const SizedBox(height: 4),
                    const SkeletonContainer(width: double.infinity, height: 14),
                    const SizedBox(height: 2),
                    const SkeletonContainer(width: 100, height: 14),
                    const SizedBox(height: 6),
                    const SkeletonContainer(width: 80, height: 16),
                    const SizedBox(height: 4),
                    const SkeletonContainer(width: 70, height: 12),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
