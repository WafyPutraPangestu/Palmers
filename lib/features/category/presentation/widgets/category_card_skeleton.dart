import 'package:flutter/material.dart';
import '../../../../core/widgets/shimmer_widget.dart';
import '../../../../core/widgets/skeleton_container.dart';

class CategoryCardSkeleton extends StatelessWidget {
  const CategoryCardSkeleton({super.key});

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
            const SkeletonContainer(width: double.infinity, height: 120),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SkeletonContainer(
                          width: double.infinity,
                          height: 4,
                        ),
                        const SizedBox(height: 8),
                        const SkeletonContainer(width: 80, height: 12),
                      ],
                    ),

                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: const SkeletonContainer(
                        width: double.infinity,
                        height: 4,
                      ),
                    ),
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
