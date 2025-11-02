import 'package:flutter/material.dart';
import '../../../../core/widgets/shimmer_widget.dart';
import '../../../../core/widgets/skeleton_container.dart';

class AddressListSkeleton extends StatelessWidget {
  const AddressListSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) => const AddressListItemSkeleton(),
        childCount: 5,
      ),
    );
  }
}

class AddressListItemSkeleton extends StatelessWidget {
  const AddressListItemSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerWidget(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.withOpacity(0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const SkeletonContainer.circular(size: 20),
                const SizedBox(width: 8),
                const Expanded(
                  child: SkeletonContainer(width: double.infinity, height: 20),
                ),
                const SizedBox(width: 8),
                SkeletonContainer.rounded(width: 60, height: 24, radius: 12),
              ],
            ),
            const SizedBox(height: 12),
            const SkeletonContainer(width: double.infinity, height: 16),
            const SizedBox(height: 8),
            const SkeletonContainer(width: 250, height: 16),
            const SizedBox(height: 8),
            const SkeletonContainer(width: 180, height: 16),
            const SizedBox(height: 12),
            Row(
              children: [
                const SkeletonContainer.circular(size: 16),
                const SizedBox(width: 4),
                const SkeletonContainer(width: 150, height: 14),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
